import {ApiError, identifier, text, money} from './domain.js';
export const currencies = ['USD', 'INR', 'EUR', 'GBP', 'AUD', 'CAD', 'SGD', 'NZD', 'AED'];
export const countries = ['IN', 'US', 'GB', 'AU', 'CA', 'SG', 'DE', 'FR', 'NZ', 'AE'];
export function currency(value) { if (!currencies.includes(value)) throw new ApiError(400, 'Choose a supported currency.'); return value; }
export function integer(value, label, min, max) { if (!Number.isSafeInteger(value) || value < min || value > max) throw new ApiError(400, `${label} is invalid.`); return value; }
export function date(value, label = 'Date') {
  if (typeof value !== 'string' || !/^\d{4}-\d{2}-\d{2}$/.test(value) || !Number.isFinite(Date.parse(value)) || new Date(value).toISOString().slice(0, 10) !== value) throw new ApiError(400, `${label} is invalid.`);
  return value;
}
export function today(timeZone = 'UTC') { const parts = Object.fromEntries(new Intl.DateTimeFormat('en-CA', {timeZone, year: 'numeric', month: '2-digit', day: '2-digit'}).formatToParts(new Date()).map(p => [p.type, p.value])); return `${parts.year}-${parts.month}-${parts.day}`; }
export function settingsInput(body) {
  if (!countries.includes(body.country)) throw new ApiError(400, 'Choose a supported country.');
  const zone = text(body.timeZone ?? 'UTC', 'Time zone', {max: 80});
  try { today(zone); } catch { throw new ApiError(400, 'Choose a valid IANA time zone.'); }
  if (!['none', 'inclusive'].includes(body.taxMode)) throw new ApiError(400, 'Choose a tax mode.');
  return {country: body.country, currency: currency(body.currency), timeZone: zone, taxMode: body.taxMode, taxBps: integer(body.taxBps ?? 0, 'Tax rate', 0, 10000), taxLabel: text(body.taxLabel ?? 'Tax', 'Tax label', {max: 40}), invoicePrefix: text(body.invoicePrefix ?? 'INV', 'Invoice prefix', {max: 20}).replace(/[^A-Za-z0-9_-]/g, '') || 'INV'};
}
export function employeeInput(body) {
  if (!['daily', 'monthly'].includes(body.payBasis)) throw new ApiError(400, 'Choose a pay basis.');
  return {name: text(body.name, 'Employee name', {max: 120}), role: text(body.role ?? '', 'Job title', {required: false, max: 100}), phone: text(body.phone ?? '', 'Phone', {required: false, max: 40}), startDate: date(body.startDate, 'Start date'), payBasis: body.payBasis, rateCents: money(body.rateCents), archived: body.archived === true};
}
export function attendanceInput(body) {
  if (!['present', 'halfDay', 'absent', 'leave'].includes(body.status)) throw new ApiError(400, 'Choose an attendance status.');
  return {employeeId: identifier(body.employeeId), date: date(body.date), status: body.status, paid: body.status === 'leave' && body.paid === true, note: text(body.note ?? '', 'Note', {required: false, max: 500})};
}
export function payrollTotals(employee, attendance, body) {
  const workingDays = integer(body.workingDays, 'Working days', 1, 31);
  const units = attendance.reduce((n, a) => n + (a.status === 'present' || (a.status === 'leave' && a.paid) ? 2 : a.status === 'halfDay' ? 1 : 0), 0);
  if (attendance.length !== workingDays) throw new ApiError(409, `Record attendance for all ${workingDays} working days before issuing payroll.`);
  const baseCents = employee.payBasis === 'daily' ? Math.round(employee.rateCents * units / 2) : Math.round(employee.rateCents * units / (workingDays * 2));
  const additionsCents = money(body.additionsCents ?? 0), deductionsCents = money(body.deductionsCents ?? 0);
  if (deductionsCents > baseCents + additionsCents) throw new ApiError(400, 'Deductions cannot exceed earnings.');
  money(baseCents + additionsCents);
  return {workingDays, paidHalfDays: units, baseCents, additionsCents, deductionsCents, netCents: baseCents + additionsCents - deductionsCents};
}
export function inclusiveTax(totalCents, taxBps) {
  money(totalCents); integer(taxBps, 'Tax rate', 0, 10000);
  // BigInt gives exact half-up rounding, including at the maximum allowed price.
  const denominator = BigInt(10000 + taxBps);
  const subtotalCents = Number((BigInt(totalCents) * 10000n + denominator / 2n) / denominator);
  return {subtotalCents, taxCents: totalCents - subtotalCents, totalCents};
}
export function expenseInput(body) {
  return {date: date(body.date), category: text(body.category, 'Category', {max: 80}), vendor: text(body.vendor ?? '', 'Vendor', {required: false, max: 160}), description: text(body.description, 'Description', {max: 1000}), amountCents: money(body.amountCents, {positive: true}), reference: text(body.reference ?? '', 'Reference', {required: false, max: 120})};
}
