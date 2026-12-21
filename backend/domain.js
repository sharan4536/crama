import catalogue from './garment-catalogue.json' with {type: 'json'};
export class ApiError extends Error {
  constructor(status, message) { super(message); this.status = status; }
}
export function text(value, label, {required = true, max = 200} = {}) {
  if (typeof value !== 'string' || (required && value.trim().length < 1) || value.trim().length > max) throw new ApiError(400, `${label} is invalid.`);
  return value.trim();
}
export function identifier(value) {
  if (typeof value !== 'string' || !/^[a-zA-Z0-9_-]{1,100}$/.test(value)) throw new ApiError(400, 'Invalid record identifier.');
  return value;
}
export function money(value, {positive = false} = {}) {
  if (!Number.isSafeInteger(value) || value < (positive ? 1 : 0) || value > 9999999999) throw new ApiError(400, 'Enter a valid amount in cents.');
  return value;
}
export function customerInput(body) {
  const name = text(body.name, 'Customer name', {max: 120});
  if (name.length < 2) throw new ApiError(400, 'Customer name must contain at least two characters.');
  const email = text(body.email ?? '', 'Email', {required: false, max: 254});
  if (email && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) throw new ApiError(400, 'Enter a valid email address.');
  return {name, email, phone: text(body.phone ?? '', 'Phone', {required: false, max: 40})};
}
export const garments = [
  ...catalogue.garments,
  {id: 'gown-a-line', name: 'A-Line Silhouette', measurements: ['chest', 'waist', 'hips', 'shoulder', 'length']},
  {id: 'gown-mermaid', name: 'Mermaid Silhouette', measurements: ['chest', 'waist', 'hips', 'shoulder', 'length']},
  {id: 'gown-architectural', name: 'Architectural Ballgown', measurements: ['chest', 'waist', 'hips', 'shoulder', 'length']},
  {id: 'tailored-suit', name: 'Tailored Suit', measurements: ['chest', 'waist', 'hips', 'shoulder', 'length']},
  {id: 'leather-holdall', name: 'Leather Holdall', measurements: []},
  {id: 'bespoke-coat', name: 'Bespoke Coat', measurements: ['chest', 'waist', 'shoulder', 'length']},
];
export function measurementsInput(value = {}) {
  if (!value || typeof value !== 'object' || Array.isArray(value)) throw new ApiError(400, 'Measurements are invalid.');
  const result = {};
  if(Object.keys(value).length>100) throw new ApiError(400,'Too many measurement fields.');
  for (const [key, amount] of Object.entries(value)) {
    if (['__proto__','constructor','prototype'].includes(key) || !(/^[a-zA-Z0-9_-]{1,100}$/.test(key)) || typeof amount !== 'number' || !Number.isFinite(amount) || amount < 0 || (amount === 0 && !/(^|_)(sleeveLength|frontNeck|backNeck)$/.test(key)) || amount > 400) throw new ApiError(400, 'Measurements must be greater than zero and at most 400 inches.');
    result[key] = amount;
  }
  return result;
}
export function draftInput(body, now = new Date()) {
  const currency = body.currency ?? 'USD';
  if (!['USD', 'INR', 'EUR', 'GBP', 'AUD', 'CAD', 'SGD', 'NZD', 'AED'].includes(currency)) throw new ApiError(400, 'Choose a supported currency.');
  const step = body.step ?? 0;
  if (!Number.isInteger(step) || step < 0 || step > 3) throw new ApiError(400, 'Draft step is invalid.');
  const dueDate = body.dueDate == null ? null : text(body.dueDate, 'Delivery date', {max: 40});
  if (dueDate && !Number.isFinite(Date.parse(dueDate))) throw new ApiError(400, 'Delivery date is invalid.');
  return {currency, id: identifier(body.id), customerId: body.customerId == null ? null : identifier(body.customerId), garmentId: body.garmentId == null ? null : identifier(body.garmentId), measurements: measurementsInput(body.measurements), priceCents: body.priceCents == null ? null : money(body.priceCents), depositCents: money(body.depositCents ?? 0), dueDate, notes: text(body.notes ?? '', 'Notes', {required: false, max: 2000}), step, updatedAt: now.toISOString()};
}
export function orderInput(body, now = new Date(), catalogueOverride = garments) {
  const draft = draftInput(body, now);
  if (!draft.customerId) throw new ApiError(400, 'Choose a customer.');
  const garment = catalogueOverride.find(item => item.id === draft.garmentId);
  if (!garment || garment.archived) throw new ApiError(400, 'Choose a valid garment.');
  for (const key of garment.measurements) if (!(key in draft.measurements)) throw new ApiError(400, `Enter the ${key} measurement.`);
  money(draft.priceCents, {positive: true});
  if (draft.depositCents > draft.priceCents) throw new ApiError(400, 'The deposit cannot exceed the order price.');
  const offset = body.utcOffsetMinutes ?? 0;
  if (!Number.isInteger(offset) || offset < -840 || offset > 840) throw new ApiError(400, 'Time zone offset is invalid.');
  const localToday = new Date(now.getTime() + offset * 60000).toISOString().slice(0, 10);
  if (!draft.dueDate || draft.dueDate.slice(0, 10) < localToday) throw new ApiError(400, 'Choose today or a future delivery date.');
  return {...draft, itemName: garment.name};
}
export const transitions = {inProgress: ['ready', 'cancelled'], ready: ['inProgress', 'delivered', 'cancelled'], delivered: [], cancelled: []};
export function validateTransition(current, next) {
  if (!transitions[current]?.includes(next)) throw new ApiError(409, 'This status change is not available. Refresh the order.');
}
export function validatePayment(order, amount) {
  money(amount, {positive: true});
  if (order.stage === 'cancelled') throw new ApiError(409, 'A cancelled order cannot receive payments.');
  if (amount > order.priceCents - (order.creditedCents ?? 0) - order.paidCents + (order.refundedCents ?? 0)) throw new ApiError(409, 'The payment exceeds the outstanding balance. Refresh the order.');
}
