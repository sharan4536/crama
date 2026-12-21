import {ApiError, identifier, text, money} from './domain.js';
import {settingsInput, employeeInput, attendanceInput, payrollTotals, inclusiveTax, expenseInput, today} from './finance-domain.js';
import {createHash} from 'node:crypto';
export const publicFinanceCollections = ['invoices', 'garments'];
export const privateFinanceCollections = ['employees', 'attendance', 'payroll', 'expenses', 'credits'];
export const fingerprint = value => createHash('sha256').update(JSON.stringify(value)).digest('hex');
const row = d => ({id: d.id, ...d.data()});
const stamp = () => new Date().toISOString();
const same = (a, b) => Object.entries(b).every(([k, v]) => a?.[k] === v);
export async function handleFinance({request, response, workspace, path, body, db, uid, role, changed, audit}) {
  const entity = path[2], id = path[3], method = request.method;
  if (!['finance-settings', ...publicFinanceCollections, ...privateFinanceCollections].includes(entity)) return false;
  if (!['owner', 'manager'].includes(role)) throw new ApiError(403, 'Only owners and managers can manage finance and team records.');
  const result = await db.runTransaction(async tx => {
    const studio = await tx.get(workspace);
    const settings = studio.data().financeSettings ?? {country: 'US', currency: studio.data().currency ?? 'USD', timeZone: 'UTC', taxMode: 'none', taxBps: 0, taxLabel: 'Tax', invoicePrefix: 'INV'};
    const revision = key => (studio.data().collectionRevisions?.[key] ?? 0) + 1;
    const currentCurrency = studio.data().currency ?? 'USD', legacyCurrency = studio.data().legacyCurrency ?? currentCurrency;
    if (entity === 'finance-settings' && method === 'PUT' && path.length === 3) {
      if (role !== 'owner') throw new ApiError(403, 'Only the owner can change finance settings.');
      const value = settingsInput(body);
      if (same(studio.data().financeSettings, value)) return value;
      changed(tx, workspace, 'settings', {financeSettings: value, currency: value.currency, legacyCurrency});
      audit(tx, workspace, uid, 'finance.settings', workspace.id); return value;
    }
    if (entity === 'employees' && method === 'PUT' && path.length === 4) {
      const ref = workspace.collection(entity).doc(identifier(id)), old = await tx.get(ref), value = employeeInput(body);
      if (old.exists && same(old.data(), value)) return row(old);
      const record = {...value, _revision: revision(entity), currency: old.data()?.currency ?? (old.exists ? legacyCurrency : currentCurrency), createdAt: old.data()?.createdAt ?? stamp(), updatedAt: stamp()};
      tx.set(ref, record); changed(tx, workspace, entity); audit(tx, workspace, uid, 'employee.saved', ref.id); return {id: ref.id, ...record};
    }
    if (entity === 'attendance' && method === 'PUT' && path.length === 3) {
      const value = attendanceInput(body);
      if (value.date > today(settings.timeZone)) throw new ApiError(400, 'Attendance cannot be recorded in the future.');
      const employee = await tx.get(workspace.collection('employees').doc(value.employeeId));
      if (!employee.exists || employee.data().archived) throw new ApiError(400, 'Choose an active employee.');
      if (value.date < employee.data().startDate) throw new ApiError(400, 'Attendance predates this employee’s start date.');
      const period = await tx.get(workspace.collection('payroll_periods').doc(`${value.employeeId}_${value.date.slice(0, 7)}`));
      if (period.data()?.activeId) throw new ApiError(409, 'Attendance is locked by issued payroll. Void unpaid payroll before correcting it.');
      const ref = workspace.collection('attendance').doc(`${value.employeeId}_${value.date}`), old = await tx.get(ref);
      if (old.exists && same(old.data(), value)) return row(old);
      const record = {...value, _revision: revision(entity), updatedAt: stamp(), recordedBy: uid};
      tx.set(ref, record); changed(tx, workspace, entity); audit(tx, workspace, uid, 'attendance.recorded', ref.id); return {id: ref.id, ...record};
    }
    if (entity === 'payroll' && method === 'POST' && (path.length === 3 || (path.length === 4 && id === 'preview'))) {
      const employeeId = identifier(body.employeeId), requestId = identifier(body.requestId);
      if (typeof body.month !== 'string' || !/^\d{4}-(0[1-9]|1[0-2])$/.test(body.month) || body.month >= today(settings.timeZone).slice(0, 7)) throw new ApiError(400, 'Choose a completed payroll month.');
      const command = {employeeId, month: body.month, workingDays: body.workingDays, additionsCents: body.additionsCents ?? 0, deductionsCents: body.deductionsCents ?? 0, note: text(body.note ?? '', 'Payroll note', {required: false, max: 1000})};
      const hash = fingerprint(command), ref = workspace.collection(entity).doc(requestId), previous = await tx.get(ref);
      if (previous.exists) { if (previous.data().fingerprint !== hash) throw new ApiError(409, 'This payroll request was already used.'); return row(previous); }
      const employee = await tx.get(workspace.collection('employees').doc(employeeId));
      if (!employee.exists) throw new ApiError(400, 'Employee not found.');
      const periodRef = workspace.collection('payroll_periods').doc(`${employeeId}_${body.month}`), period = await tx.get(periodRef);
      if (period.data()?.activeId) throw new ApiError(409, 'Payroll has already been issued for this employee and month.');
      // One equality query; filter dates in memory to avoid a composite index.
      const monthEnd = new Date(Date.UTC(Number(body.month.slice(0, 4)), Number(body.month.slice(5, 7)), 1)).toISOString().slice(0, 10);
      const attendance = await tx.get(workspace.collection('attendance').where('employeeId', '==', employeeId).where('date', '>=', body.month + '-01').where('date', '<', monthEnd));
      const rows = attendance.docs.map(d => d.data()).filter(a => a.date.startsWith(body.month));
      const totals = payrollTotals(employee.data(), rows, command);
      if (body.expectedNetCents !== undefined && (body.expectedNetCents !== totals.netCents || body.expectedBaseCents !== totals.baseCents || body.expectedRateCents !== employee.data().rateCents)) throw new ApiError(409, 'Attendance or pay rate changed. Review the payroll preview again.');
      const record = {...command, ...totals, seller: studio.data().profile ?? {legalName: studio.data().name}, _revision: revision(entity), employeeName: employee.data().name, rateCents: employee.data().rateCents, payBasis: employee.data().payBasis, currency: employee.data().currency ?? legacyCurrency, status: 'issued', issuedAt: stamp(), issuedBy: uid, fingerprint: hash};
      if (id === 'preview') return {...record, preview: true};
      tx.create(ref, record); tx.set(periodRef, {activeId: ref.id}); changed(tx, workspace, entity); audit(tx, workspace, uid, 'payroll.issued', ref.id); return {id: ref.id, ...record};
    }
    if (entity === 'expenses' && method === 'POST' && path.length === 3) {
      const value = expenseInput(body), ref = workspace.collection(entity).doc(identifier(body.requestId)), old = await tx.get(ref), hash = fingerprint(value);
      if (old.exists) { if (old.data().fingerprint !== hash) throw new ApiError(409, 'This expense reference was already used.'); return row(old); }
      if (value.date > today(settings.timeZone)) throw new ApiError(400, 'Record an expense after it is incurred.');
      const record = {...value, _revision: revision(entity), currency: currentCurrency, status: 'recorded', createdAt: stamp(), recordedBy: uid, fingerprint: hash};
      tx.create(ref, record); changed(tx, workspace, entity); audit(tx, workspace, uid, 'expense.recorded', ref.id); return {id: ref.id, ...record};
    }
    if (entity === 'invoices' && method === 'POST' && path.length === 3) {
      const orderId = identifier(body.orderId), orderRef = workspace.collection('orders').doc(orderId), order = await tx.get(orderRef);
      if (!order.exists || order.data().stage === 'cancelled') throw new ApiError(400, 'Choose an active order.');
      // One invoice per order; retries never allocate another number.
      const ref = workspace.collection(entity).doc(orderId), old = await tx.get(ref);
      if (old.exists) return row(old);
      const customer = await tx.get(workspace.collection('customers').doc(order.data().customerId));
      if (!customer.exists) throw new ApiError(400, 'Customer not found.');
      const profile = studio.data().profile;
      if (!profile?.legalName?.trim() || !profile?.address?.trim()) throw new ApiError(400, 'Set the legal business name and address before issuing an invoice.');
      const billingAddress = text(body.billingAddress, 'Customer billing address', {max: 1000}), buyerTaxId = text(body.buyerTaxId ?? '', 'Buyer tax identifier', {required: false, max: 80}), itemTaxCode = text(body.itemTaxCode ?? '', 'Item tax code', {required: false, max: 80});
      const taxBps = settings.taxMode === 'inclusive' ? settings.taxBps : 0;
      const totals = inclusiveTax(order.data().priceCents, taxBps), number = studio.data().nextInvoiceNumber ?? 1;
      const record = {_revision: revision(entity), billingAddress, buyerTaxId, itemTaxCode, orderId, number: `${settings.invoicePrefix ?? 'INV'}-${String(number).padStart(5, '0')}`, itemName: order.data().itemName, customer: {name: customer.data().name, phone: customer.data().phone ?? '', email: customer.data().email ?? ''}, seller: profile, country: settings.country, currency: order.data().currency ?? legacyCurrency, ...totals, taxBps, taxLabel: settings.taxLabel, taxMode: settings.taxMode, issuedAt: stamp(), issuedBy: uid, status: 'issued', paidAtIssueCents: order.data().paidCents, creditedCents: 0, refundedCents: 0};
      tx.create(ref, record); tx.update(orderRef, {invoiceId: ref.id}); changed(tx, workspace, entity, {nextInvoiceNumber: number + 1}); audit(tx, workspace, uid, 'invoice.issued', ref.id); return {id: ref.id, ...record};
    }
    if (entity === 'credits' && method === 'POST' && path.length === 3) {
      const invoiceId = identifier(body.invoiceId), ref = workspace.collection(entity).doc(identifier(body.requestId));
      const value = {invoiceId, amountCents: money(body.amountCents, {positive: true}), refundCents: money(body.refundCents ?? 0), reason: text(body.reason, 'Reason', {max: 1000}), reference: text(body.reference ?? '', 'Refund reference', {required: false, max: 120})}, hash = fingerprint(value), previous = await tx.get(ref);
      if (previous.exists) { if (previous.data().fingerprint !== hash) throw new ApiError(409, 'This credit reference was already used.'); return row(previous); }
      if (value.refundCents > value.amountCents) throw new ApiError(400, 'A recorded refund cannot exceed this credit.');
      if (value.refundCents && !value.reference) throw new ApiError(400, 'Enter a reference for the refund already paid.');
      const invoiceRef = workspace.collection('invoices').doc(invoiceId), invoice = await tx.get(invoiceRef);
      if (!invoice.exists) throw new ApiError(404, 'Invoice not found.');
      const orderRef = workspace.collection('orders').doc(invoice.data().orderId), order = await tx.get(orderRef);
      if (order.data().activeCheckoutId) throw new ApiError(409, 'Cancel the active payment link before crediting this order.');
      const credited = (invoice.data().creditedCents ?? 0) + value.amountCents;
      if (credited > invoice.data().totalCents) throw new ApiError(409, 'Credit exceeds the invoice’s uncredited total.');
      if ((invoice.data().refundedCents ?? 0) + value.refundCents > order.data().paidCents) throw new ApiError(409, 'Refund exceeds payments received.');
      // Credit reduces collectible total. Existing received payments remain a historical gross figure.
      const newTotal = invoice.data().totalCents - credited;
      const netReceived = order.data().paidCents - (invoice.data().refundedCents ?? 0) - value.refundCents;
      if (netReceived > newTotal) throw new ApiError(409, 'Record enough of the refund already paid to keep net received within the adjusted total.');
      const taxCents = inclusiveTax(invoice.data().totalCents - (invoice.data().creditedCents ?? 0), invoice.data().taxBps).taxCents - inclusiveTax(invoice.data().totalCents - credited, invoice.data().taxBps).taxCents;
      const record = {...value, seller: invoice.data().seller, _revision: revision(entity), currency: invoice.data().currency, invoiceNumber: invoice.data().number, taxCents, createdAt: stamp(), recordedBy: uid, fingerprint: hash};
      tx.create(ref, record); tx.update(invoiceRef, {_revision: revision('invoices'), creditedCents: credited, refundedCents: (invoice.data().refundedCents ?? 0) + value.refundCents});
      tx.update(orderRef, {creditedCents: credited, refundedCents: (invoice.data().refundedCents ?? 0) + value.refundCents});
      changed(tx, workspace, [entity, 'invoices', 'orders']); audit(tx, workspace, uid, 'credit.recorded', ref.id); return {id: ref.id, ...record};
    }
    if (['payroll', 'expenses'].includes(entity) && method === 'PATCH' && path.length === 4) {
      const ref = workspace.collection(entity).doc(identifier(id)), old = await tx.get(ref);
      if (!old.exists) throw new ApiError(404, 'Record not found.');
      if (body.action === 'void') {
        if (old.data().status === 'paid') throw new ApiError(409, 'Paid payroll cannot be voided. Record an adjustment in a later payroll.');
        if (old.data().status === 'void') return row(old);
        const reason = text(body.reason, 'Void reason', {max: 1000});
        if (entity === 'payroll') tx.set(workspace.collection('payroll_periods').doc(`${old.data().employeeId}_${old.data().month}`), {activeId: null});
        tx.update(ref, {_revision: revision(entity), status: 'void', voidReason: reason, voidedAt: stamp()}); changed(tx, workspace, entity); audit(tx, workspace, uid, `${entity}.voided`, ref.id); return {...row(old), status: 'void', voidReason: reason};
      }
      if (entity === 'payroll' && body.action === 'paid') {
        if (old.data().status === 'paid') return row(old);
        if (old.data().status !== 'issued') throw new ApiError(409, 'Only issued payroll can be marked paid.');
        const reference = text(body.reference, 'Payment reference', {max: 120});
        tx.update(ref, {_revision: revision(entity), status: 'paid', paymentReference: reference, paidAt: stamp()}); changed(tx, workspace, entity); audit(tx, workspace, uid, 'payroll.paid', ref.id); return {...row(old), status: 'paid', paymentReference: reference};
      }
    }
    throw new ApiError(404, 'Endpoint not found.');
  });
  response.json(result); return true;
}
