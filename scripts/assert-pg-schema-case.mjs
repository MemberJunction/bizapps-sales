#!/usr/bin/env node
/**
 * PostgreSQL schema-case gate — prevents mixed-case quoted schema identifiers and mixed-case
 * catalog schema string comparisons in PostgreSQL SQL files (bizapps-sales#647).
 *
 * WHY THIS EXISTS:
 *   Every BizApps PostgreSQL migration creates schemas unquoted (`CREATE SCHEMA IF NOT EXISTS
 *   __mj_BizAppsSales;`), which PostgreSQL folds to lowercase (`__mj_bizappssales`,
 *   `__mj_bizappstasks`, `__mj_bizappscommon`, etc.). Two failure modes follow whenever SQL
 *   preserves mixed case instead of writing the schema unquoted or in lowercase:
 *
 *   1. Double-quoted mixed-case schema identifiers (`"__mj_BizAppsSales"."Pipeline"`,
 *      `EXECUTE 'UPDATE "__mj_BizAppsTasks"."TaskType" ...'`, `CREATE SCHEMA "__mj_BizAppsSales"`,
 *      `SET search_path TO "__mj_BizAppsSales"`) preserve case and fail at runtime with
 *      `ERROR: relation "__mj_BizAppsSales.<Table>" does not exist`.
 *   2. Mixed-case string literals in PostgreSQL catalog/view-regen guards
 *      (`table_schema = '__mj_BizAppsTasks'`, `v_target_schema := '__mj_BizAppsSales'`,
 *      `n.nspname = '__mj_BizAppsSales'`) never match PostgreSQL's lowercase catalog names,
 *      so guarded statements silently skip.
 *
 *   Both V202610131845 and V202611062300 (#647) hit these exact failures, and
 *   `scripts/seed-sales-deals.pg.sql` subsequently shipped with 105 quoted `"__mj_BizAppsSales"`
 *   references because no automated check inspected `.pg.sql` files.
 *
 * Usage:
 *   node scripts/assert-pg-schema-case.mjs
 *
 * Read-only. Exits 0 when clean, 1 on violations, 2 on misconfigured/empty scan roots.
 */

import { existsSync, readdirSync, readFileSync, statSync } from 'node:fs';
import { dirname, join, relative, sep } from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const REPO_ROOT = join(__dirname, '..');

/**
 * MJ audit columns use double-quoted mixed case (`"__mj_CreatedAt"` etc.) and are NOT schemas.
 */
const SYSTEM_COLUMN_NAMES = new Set([
    '__mj_CreatedAt',
    '__mj_UpdatedAt',
    '__mj_DeletedAt',
    '__mj_Sync',
]);

/**
 * Already-released (`origin/main`) Metadata_Sync migrations carrying legacy `n.nspname =
 * '__mj_BizAppsSales'` signature checks tracked separately by bizapps-sales#434. Because those
 * files are Flyway-checksummed on `main`, they cannot be edited without an explicit immutability
 * exemption. Only the exact frozen `mixed-case-nspname` count is exempted — any quoted schema,
 * `table_schema`, `v_target_schema`, or any new `nspname` mismatch still fails.
 */
export const RELEASED_NSPNAME_ALLOWLIST = new Map([
    ['migrations-pg/V202610161328__v6.16.x__Metadata_Sync.pg.sql', 1],
    ['migrations-pg/V202610201332__v6.19.x__Metadata_Sync.pg.sql', 40],
]);

const QUOTED_SCHEMA_QUALIFIER_RE = /"(__mj_[A-Za-z0-9_]*)"\s*\./g;
const QUOTED_CREATE_SCHEMA_RE = /\bCREATE\s+SCHEMA(?:\s+IF\s+NOT\s+EXISTS)?\s+"([^"]+)"/gi;
const SET_SEARCH_PATH_RE =
    /\bSET(?:\s+LOCAL)?\s+search_path\s*(?:TO|=)\s*((?:"[^"]+"|\$\{[^}]+\}|\$user|[A-Za-z_][A-Za-z0-9_$]*)(?:\s*,\s*(?:"[^"]+"|\$\{[^}]+\}|\$user|[A-Za-z_][A-Za-z0-9_$]*))*)/gi;
const DOUBLE_QUOTED_ITEM_RE = /"([^"]+)"/g;
const CATALOG_SCHEMA_LITERAL_RE =
    /\b(table_schema|schemaname|routine_schema|specific_schema|trigger_schema|constraint_schema|v_target_schema)\b(?:\s+CONSTANT\s+TEXT)?\s*(?::=|=)\s*'([^']*)'/gi;
const CATALOG_SCHEMA_IN_RE =
    /\b(table_schema|schemaname|routine_schema|specific_schema|trigger_schema|constraint_schema)\s+IN\s*\(([^)]*)\)/gi;
const NSPNAME_LITERAL_RE = /\bnspname\s*=\s*'([^']*)'/gi;
const NSPNAME_IN_RE = /\bnspname\s+IN\s*\(([^)]*)\)/gi;
const SINGLE_QUOTED_ITEM_RE = /'([^']*)'/g;
const HAS_UPPERCASE_RE = /[A-Z]/;

/**
 * Strip PostgreSQL `--` line comments and nested `/* ... *\/` block comments while preserving
 * line numbers and leaving single-quoted string literals intact (so dynamic SQL inside
 * `EXECUTE '...'` and catalog string comparisons remain visible to scanners).
 */
export function stripPgComments(source) {
    const chunks = [];
    let i = 0;
    const n = source.length;
    const openerRe = /[-/']/g;

    const blankPreservingNewlines = (start, end) => {
        const nl = source.indexOf('\n', start);
        if (nl === -1 || nl >= end) return ' '.repeat(end - start);
        return source.slice(start, end).replace(/[^\n]/g, ' ');
    };

    while (i < n) {
        openerRe.lastIndex = i;
        const opener = openerRe.exec(source);
        if (opener === null) {
            chunks.push(source.slice(i));
            break;
        }
        if (opener.index > i) {
            chunks.push(source.slice(i, opener.index));
        }
        i = opener.index;

        const two = source.slice(i, i + 2);
        if (two === '--') {
            const nl = source.indexOf('\n', i);
            const stop = nl === -1 ? n : nl;
            chunks.push(blankPreservingNewlines(i, stop));
            i = stop;
            continue;
        }

        if (two === '/*') {
            let depth = 1;
            let j = i + 2;
            while (j < n && depth > 0) {
                const open = source.indexOf('/*', j);
                const close = source.indexOf('*/', j);
                if (close === -1) {
                    j = n;
                    break;
                }
                if (open !== -1 && open < close) {
                    depth++;
                    j = open + 2;
                } else {
                    depth--;
                    j = close + 2;
                }
            }
            chunks.push(blankPreservingNewlines(i, j));
            i = j;
            continue;
        }

        if (source[i] === "'") {
            const isEscapeString =
                i > 0 &&
                (source[i - 1] === 'E' || source[i - 1] === 'e') &&
                (i === 1 || !/[A-Za-z0-9_$]/.test(source[i - 2]));
            let j = i + 1;
            while (j < n) {
                const ch = source[j];
                if (isEscapeString && ch === '\\') {
                    j += 2;
                    continue;
                }
                if (ch === "'") {
                    if (source[j + 1] === "'") {
                        j += 2;
                        continue;
                    }
                    j += 1;
                    break;
                }
                j += 1;
            }
            chunks.push(source.slice(i, j));
            i = j;
            continue;
        }

        chunks.push(source[i]);
        i++;
    }

    return chunks.join('');
}

function lineNumberAt(text, offset) {
    let line = 1;
    for (let i = 0; i < offset; i++) {
        if (text.charCodeAt(i) === 10) line++;
    }
    return line;
}

function isMixedCaseSchemaLiteral(value) {
    if (!value || value.includes('${')) return false;
    return HAS_UPPERCASE_RE.test(value);
}

/**
 * Scan one PostgreSQL SQL document for schema-case violations.
 *
 * Returns an array of `{ line, rule, snippet, message }` entries sorted by line number.
 */
export function scanPgSql(rawSql) {
    const cleaned = stripPgComments(rawSql);
    const violations = [];

    for (const match of cleaned.matchAll(QUOTED_SCHEMA_QUALIFIER_RE)) {
        const schema = match[1];
        if (SYSTEM_COLUMN_NAMES.has(schema)) continue;
        if (!HAS_UPPERCASE_RE.test(schema)) continue;
        violations.push({
            line: lineNumberAt(cleaned, match.index),
            rule: 'quoted-schema-identifier',
            snippet: match[0],
            message: `quoted mixed-case schema "${schema}" will not match PostgreSQL's lowercase folded schema "${schema.toLowerCase()}"; write it unquoted or lowercase`,
        });
    }

    for (const match of cleaned.matchAll(QUOTED_CREATE_SCHEMA_RE)) {
        const schema = match[1];
        if (!HAS_UPPERCASE_RE.test(schema)) continue;
        violations.push({
            line: lineNumberAt(cleaned, match.index),
            rule: 'quoted-schema-ddl',
            snippet: match[0],
            message: `quoted mixed-case schema "${schema}" in DDL diverges from PostgreSQL's folded schema "${schema.toLowerCase()}"; write it unquoted or lowercase`,
        });
    }

    for (const match of cleaned.matchAll(SET_SEARCH_PATH_RE)) {
        const listBody = match[1];
        for (const item of listBody.matchAll(DOUBLE_QUOTED_ITEM_RE)) {
            const schema = item[1];
            if (!HAS_UPPERCASE_RE.test(schema)) continue;
            violations.push({
                line: lineNumberAt(cleaned, match.index),
                rule: 'quoted-schema-ddl',
                snippet: `search_path "${schema}"`,
                message: `quoted mixed-case schema "${schema}" in search_path diverges from PostgreSQL's folded schema "${schema.toLowerCase()}"; write it unquoted or lowercase`,
            });
        }
    }

    for (const match of cleaned.matchAll(CATALOG_SCHEMA_LITERAL_RE)) {
        const col = match[1];
        const value = match[2];
        if (!isMixedCaseSchemaLiteral(value)) continue;
        violations.push({
            line: lineNumberAt(cleaned, match.index),
            rule: 'mixed-case-catalog-schema',
            snippet: match[0],
            message: `${col} compares against mixed-case '${value}', which never matches PostgreSQL's lowercase catalog name '${value.toLowerCase()}'`,
        });
    }

    for (const match of cleaned.matchAll(CATALOG_SCHEMA_IN_RE)) {
        const col = match[1];
        const listBody = match[2];
        for (const item of listBody.matchAll(SINGLE_QUOTED_ITEM_RE)) {
            const value = item[1];
            if (!isMixedCaseSchemaLiteral(value)) continue;
            violations.push({
                line: lineNumberAt(cleaned, match.index),
                rule: 'mixed-case-catalog-schema',
                snippet: `${col} IN (... '${value}' ...)`,
                message: `${col} compares against mixed-case '${value}', which never matches PostgreSQL's lowercase catalog name '${value.toLowerCase()}'`,
            });
        }
    }

    for (const match of cleaned.matchAll(NSPNAME_LITERAL_RE)) {
        const value = match[1];
        if (!isMixedCaseSchemaLiteral(value)) continue;
        violations.push({
            line: lineNumberAt(cleaned, match.index),
            rule: 'mixed-case-nspname',
            snippet: match[0],
            message: `nspname compares against mixed-case '${value}', which never matches PostgreSQL's lowercase catalog name '${value.toLowerCase()}'`,
        });
    }

    for (const match of cleaned.matchAll(NSPNAME_IN_RE)) {
        const listBody = match[1];
        for (const item of listBody.matchAll(SINGLE_QUOTED_ITEM_RE)) {
            const value = item[1];
            if (!isMixedCaseSchemaLiteral(value)) continue;
            violations.push({
                line: lineNumberAt(cleaned, match.index),
                rule: 'mixed-case-nspname',
                snippet: `nspname IN (... '${value}' ...)`,
                message: `nspname compares against mixed-case '${value}', which never matches PostgreSQL's lowercase catalog name '${value.toLowerCase()}'`,
            });
        }
    }

    violations.sort((a, b) => a.line - b.line);
    return violations;
}

function collectPgSqlFiles(repoRoot) {
    const files = [];
    const emptyRoots = [];

    const migDir = join(repoRoot, 'migrations-pg');
    if (existsSync(migDir)) {
        const migFiles = readdirSync(migDir)
            .filter((name) => name.endsWith('.sql'))
            .sort()
            .map((name) => join(migDir, name));
        if (migFiles.length === 0) emptyRoots.push('migrations-pg');
        files.push(...migFiles);
    } else {
        emptyRoots.push('migrations-pg');
    }

    const scriptsDir = join(repoRoot, 'scripts');
    if (existsSync(scriptsDir)) {
        const scriptFiles = readdirSync(scriptsDir)
            .filter((name) => /\.pg(?:-?only)?\.sql$/i.test(name))
            .sort()
            .map((name) => join(scriptsDir, name));
        for (const f of scriptFiles) {
            if (statSync(f).isFile()) files.push(f);
        }
    }

    return { files, emptyRoots };
}

/**
 * Scan all PostgreSQL SQL files under `migrations-pg/` and `scripts/*.pg*.sql`.
 *
 * Returns `{ scanned, emptyRoots, violations }`.
 */
export function scanRepo(repoRoot = REPO_ROOT, nspnameAllowlist = RELEASED_NSPNAME_ALLOWLIST) {
    const { files, emptyRoots } = collectPgSqlFiles(repoRoot);
    const violations = [];

    for (const absPath of files) {
        const relPath = relative(repoRoot, absPath).split(sep).join('/');
        const found = scanPgSql(readFileSync(absPath, 'utf8'));
        const allowedNspname = nspnameAllowlist.get(relPath) ?? 0;
        const nspnameHits = found.filter((v) => v.rule === 'mixed-case-nspname');
        const otherHits = found.filter((v) => v.rule !== 'mixed-case-nspname');

        for (const v of otherHits) {
            violations.push({ file: relPath, ...v });
        }

        if (nspnameHits.length > allowedNspname) {
            for (const v of nspnameHits) {
                violations.push({ file: relPath, ...v });
            }
        }
    }

    return { scanned: files.length, emptyRoots, violations };
}

function isDirectInvocation() {
    if (!process.argv[1]) return false;
    return fileURLToPath(import.meta.url) === process.argv[1] || process.argv[1].endsWith('assert-pg-schema-case.mjs');
}

if (isDirectInvocation()) {
    const { scanned, emptyRoots, violations } = scanRepo(REPO_ROOT);

    if (emptyRoots.length > 0) {
        console.error(`\npg-schema-case: ERROR — declared root(s) matched no files: ${emptyRoots.join(', ')}.`);
        console.error('A gate that scans nothing must not report success.\n');
        process.exit(2);
    }

    if (violations.length === 0) {
        console.log(`pg-schema-case: clean — ${scanned} PostgreSQL SQL file(s) scanned.`);
        process.exit(0);
    }

    console.error(`\npg-schema-case: ${violations.length} PostgreSQL schema-case violation(s) found:\n`);
    for (const v of violations) {
        console.error(`    ${v.file}:${v.line}  [${v.rule}] ${v.message}`);
    }
    console.error('\nWrite PostgreSQL schema identifiers unquoted (or lowercase) and compare catalog schema');
    console.error("columns (`table_schema`, `nspname`, `v_target_schema`) against lowercase names (e.g. '__mj_bizappssales').\n");
    process.exit(1);
}
