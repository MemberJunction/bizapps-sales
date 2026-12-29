import { describe, it, expect } from 'vitest';
import type { UserInfo } from '@memberjunction/core';
import {
    CanCorrectDealCloseDate,
    IsDealFieldEditableWhileLocked,
    ValidateCloseDate,
} from '../close-lock';

function userWithRoles(roles: string[]): UserInfo {
    return {
        ID: 'u-1',
        Name: 'Test User',
        UserRoles: roles.map((Role) => ({ Role })),
    } as unknown as UserInfo;
}

describe('ValidateCloseDate (golive#571, #515)', () => {
    const today = '2026-12-15';

    it('accepts today without warning', () => {
        const res = ValidateCloseDate('2026-12-15', today, true);
        expect(res.Valid).toBe(true);
        expect(res.NormalizedDay).toBe('2026-12-15');
        expect(res.Error).toBeNull();
        expect(res.PriorMonthWarning).toBeNull();
    });

    it('accepts an earlier day in the same month without warning', () => {
        const res = ValidateCloseDate('2026-12-01', today, true);
        expect(res.Valid).toBe(true);
        expect(res.NormalizedDay).toBe('2026-12-01');
        expect(res.PriorMonthWarning).toBeNull();
    });

    it('accepts a prior-month date with a non-blocking warning', () => {
        const res = ValidateCloseDate('2026-11-28', today, true);
        expect(res.Valid).toBe(true);
        expect(res.NormalizedDay).toBe('2026-11-28');
        expect(res.Error).toBeNull();
        expect(res.PriorMonthWarning).toMatch(/prior month/i);
    });

    it('refuses a future date', () => {
        const res = ValidateCloseDate('2026-12-16', today, true);
        expect(res.Valid).toBe(false);
        expect(res.Error).toMatch(/future/i);
    });

    it('refuses a malformed or impossible calendar date', () => {
        expect(ValidateCloseDate('2026-02-30', today, true).Valid).toBe(false);
        expect(ValidateCloseDate('not-a-date', today, true).Valid).toBe(false);
    });

    it('treats blank as valid when optional and invalid when required', () => {
        expect(ValidateCloseDate('', today, false).Valid).toBe(true);
        expect(ValidateCloseDate(null, today, false).Valid).toBe(true);
        expect(ValidateCloseDate('', today, true).Valid).toBe(false);
    });
});

describe('CanCorrectDealCloseDate & ExecutionDate carve-out (golive#515, #571)', () => {
    it('allows Sales Admin, Finance, Finance Admin, Administrator and Developer', () => {
        for (const role of ['Sales Admin', 'Finance', 'Finance Admin', 'Administrator', 'Developer']) {
            expect(CanCorrectDealCloseDate(userWithRoles([role])), role).toBe(true);
        }
    });

    it('denies standard Sales User and unauthenticated callers', () => {
        expect(CanCorrectDealCloseDate(userWithRoles(['Sales User']))).toBe(false);
        expect(CanCorrectDealCloseDate(userWithRoles([]))).toBe(false);
        expect(CanCorrectDealCloseDate(null)).toBe(false);
    });

    it('keeps ExecutionDate editable on closed deals (won and lost)', () => {
        expect(IsDealFieldEditableWhileLocked('ExecutionDate', false)).toBe(true);
        expect(IsDealFieldEditableWhileLocked('ExecutionDate', true)).toBe(true);
    });
});
