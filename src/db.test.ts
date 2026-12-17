import 'fake-indexeddb/auto';
import { afterAll, beforeEach, describe, expect, it } from 'vitest';
import {
  creditBalance,
  creditStatus,
  db,
  pendingPaymentTotal,
  seed,
  type CreditEntry,
} from './db';

const entry = (overrides: Partial<CreditEntry>): CreditEntry => ({
  id: crypto.randomUUID(),
  customerId: 'customer-1',
  customerName: 'Juan Dela Cruz',
  type: 'charge',
  amount: 500,
  note: '',
  createdAt: new Date().toISOString(),
  ...overrides,
});

describe('local store initialization', () => {
  beforeEach(async () => {
    await db.delete();
    await db.open();
  });

  afterAll(async () => {
    await db.delete();
  });

  it('seeds only once when initialization runs concurrently', async () => {
    await Promise.all([seed(), seed(), seed(), seed()]);

    expect(await db.products.count()).toBe(6);
  });
});

describe('credit ledger balance helpers', () => {
  it('does not count pending or archived payments as received', () => {
    const records = [
      entry({ id: 'charge' }),
      entry({ id: 'pending', type: 'payment', amount: 200, paymentStatus: 'pending_verification' }),
      entry({ id: 'archived', type: 'payment', amount: 100, paymentStatus: 'archived' }),
    ];

    expect(creditBalance(records)).toBe(500);
    expect(pendingPaymentTotal(records)).toBe(200);
    expect(creditStatus(records)).toBe('Pending Verification');
  });

  it('classifies partial and fully verified payments from the remaining balance', () => {
    const charge = entry({ id: 'charge' });
    const partial = entry({ id: 'partial', type: 'payment', amount: 200, paymentStatus: 'verified' });
    const remainder = entry({ id: 'remainder', type: 'payment', amount: 300, paymentStatus: 'verified' });

    expect(creditBalance([charge, partial])).toBe(300);
    expect(creditStatus([charge, partial])).toBe('Partially Paid');
    expect(creditBalance([charge, partial, remainder])).toBe(0);
    expect(creditStatus([charge, partial, remainder])).toBe('Paid');
  });
});
