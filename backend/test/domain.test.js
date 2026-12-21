import {test} from 'node:test';
import assert from 'node:assert/strict';
import {customerInput, orderInput, validatePayment, validateTransition, money} from '../domain.js';
const validOrder = () => ({id: 'draft-1', customerId: 'customer-1', garmentId: 'gown-a-line', priceCents: 420000, depositCents: 10000, measurements: {chest: 34, waist: 26, hips: 36, shoulder: 16, length: 54}, dueDate: '2027-01-18', notes: '', step: 3});
test('money uses integer cents and rejects fractions, negative and unsafe values', () => {
  for (const value of [-1, 1.1, NaN, Infinity, Number.MAX_SAFE_INTEGER, '100']) assert.throws(() => money(value));
  assert.equal(money(125), 125);
});
test('customer input trims fields and validates email', () => {
  assert.deepEqual(customerInput({name: '  Eleanor Vance ', phone: ' 123 ', email: ''}), {name: 'Eleanor Vance', phone: '123', email: ''});
  assert.throws(() => customerInput({name: 'A', email: ''}));
  assert.throws(() => customerInput({name: 'Valid Name', email: 'invalid'}));
});
test('garment-specific measurement and deposit validation', () => {
  const now = new Date('2026-12-04T12:00:00Z');
  assert.equal(orderInput(validOrder(), now).itemName, 'A-Line Silhouette');
  for (const change of [{measurements: {}}, {depositCents: 500000}, {priceCents: 0}, {dueDate: '2026-01-01'}, {garmentId: 'invented'}, {measurements: {chest: Infinity}}]) assert.throws(() => orderInput({...validOrder(), ...change}, now));
  assert.equal(orderInput({...validOrder(), garmentId: 'leather-holdall', measurements: {}}, now).itemName, 'Leather Holdall');
});
test('terminal states and overpayments are rejected', () => {
  validateTransition('inProgress', 'ready'); validateTransition('ready', 'delivered');
  assert.throws(() => validateTransition('delivered', 'inProgress'));
  assert.throws(() => validateTransition('inProgress', 'delivered'));
  const order = {stage: 'inProgress', priceCents: 10000, paidCents: 2500};
  validatePayment(order, 7500);
  assert.throws(() => validatePayment(order, 7501));
  assert.throws(() => validatePayment({...order, stage: 'cancelled'}, 100));
});
