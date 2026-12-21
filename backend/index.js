import {handleGarments, fabricOptionsInput} from './garments.js';
import {initializeApp} from 'firebase-admin/app';
import {getAuth} from 'firebase-admin/auth';
import {getFirestore, FieldValue} from 'firebase-admin/firestore';
import {onRequest} from 'firebase-functions/v2/https';
import {defineSecret} from 'firebase-functions/params';
import {handleIntegrations, handleWebhook} from './integrations.js';
import {paymentConfig} from './payment-provider.js';
import {entitlementState, enforceEntitlement} from './entitlements.js';
import {ApiError, identifier, text, customerInput, draftInput, orderInput, validateTransition, validatePayment, garments} from './domain.js';
import {handleOperations, operationCollections} from './operations.js';
import {handleTeam, acceptInvitation} from './team.js';
import {handleFinance, publicFinanceCollections, privateFinanceCollections} from './finance.js';
import {handleRetail} from './retail.js';
import {retailCollections} from './retail-domain.js';
initializeApp();
const db = getFirestore('crama');
const workspaceCollection = db.collection('crama_v1_workspaces');
const userCollection = db.collection('crama_v1_users');
const rows = snapshot => snapshot.docs.map(document => ({...document.data(), id: document.id}));
const audit = (transaction, workspace, uid, action, target) => transaction.set(workspace.collection('audit').doc(), {actor: uid, action, target, createdAt: new Date().toISOString()});
const changed = (transaction, workspace, collection, fields = {}) => transaction.update(workspace, {...fields, revision: FieldValue.increment(1), ...Object.fromEntries((Array.isArray(collection) ? collection : [collection]).map(key => [`collectionRevisions.${key}`, FieldValue.increment(1)]))});

const integrationSecrets = [
  ...(['stripe', 'razorpay'].includes(process.env.CRAMA_PAYMENT_PROVIDER) ? [defineSecret('CRAMA_PAYMENT_API_KEY'), defineSecret('CRAMA_PAYMENT_WEBHOOK_SECRET')] : []),
  ...(['openai', 'gemini'].includes(process.env.CRAMA_AI_PROVIDER) ? [defineSecret('CRAMA_AI_API_KEY')] : []),
];
export const cramaApi = onRequest({secrets: integrationSecrets, region: 'asia-south1', cors: true, minInstances: 0, maxInstances: 2, timeoutSeconds: 60, memory: '256MiB'}, async (request, response) => {
  response.set('Cache-Control', 'no-store');
  try {
    if (Number(request.get('content-length') ?? 0) > 100000) throw new ApiError(413, 'Request is too large.');
    if (new URL(request.url, 'https://localhost').pathname.startsWith('/webhooks/')) return await handleWebhook({request, response, db, changed, audit});
    const token = request.get('authorization')?.match(/^Bearer (.+)$/)?.[1];
    if (!token) throw new ApiError(401, 'Sign in to continue.');
    let user;
    try { user = await getAuth().verifyIdToken(token, true); }
    catch { throw new ApiError(401, 'Your session has expired. Sign in again.'); }
    const uid = user.uid;
    const path = new URL(request.url, 'https://localhost').pathname.split('/').filter(Boolean);
    const body = request.body ?? {};
    if (!body || typeof body !== 'object' || Array.isArray(body)) throw new ApiError(400, 'Invalid request.');
    if (path[0] !== 'workspaces') throw new ApiError(404, 'Endpoint not found.');
    if (path.length === 2 && path[1] === 'join' && request.method === 'POST') return await acceptInvitation({db, body, user, response});
    if (path.length === 1 && request.method === 'GET') {
      const memberships = await userCollection.doc(uid).collection('memberships').get();
      return response.json({workspaces: rows(memberships)});
    }
    if (path.length === 1 && request.method === 'POST') {
      if (!user.email_verified) throw new ApiError(403, 'Verify your email address before creating a workspace.');
      const name = text(body.name, 'Studio name', {max: 120});
      const workspace = workspaceCollection.doc(uid);
      const result = await db.runTransaction(async transaction => {
        const existing = await transaction.get(workspace);
        if (existing.exists) return {id: existing.id, ...existing.data()};
        const value = {name, currency: 'USD', ownerId: uid, revision: 0, collectionRevisions: {customers: 0, orders: 0, drafts: 0}, nextOrderNumber: 1, createdAt: new Date().toISOString()};
        transaction.set(workspace, value);
        transaction.set(workspace.collection('members').doc(uid), {role: 'owner', createdAt: value.createdAt});
        transaction.set(userCollection.doc(uid).collection('memberships').doc(workspace.id), {name, role: 'owner'});
        return {id: workspace.id, ...value};
      });
      return response.status(201).json(result);
    }
    const workspace = workspaceCollection.doc(identifier(path[1]));
    const membership = await workspace.collection('members').doc(uid).get();
    if (!membership.exists) throw new ApiError(403, 'You do not have access to this workspace.');
    if (!['owner', 'manager', 'staff'].includes(membership.data().role)) throw new ApiError(403, 'Workspace access is unavailable.');
    const entity = path[2], recordId = path[3];
    if (entity === 'snapshot' && path.length === 3 && request.method === 'GET') {
      // A read-only transaction prevents mixed snapshots when another device writes.
      const result = await db.runTransaction(async transaction => {
        const current = await transaction.get(workspace);
        if (!current.exists) throw new ApiError(404, 'Workspace not found.');
        if (String(current.data().revision) === request.query.revision && request.query.role === membership.data().role && (request.query.billingPolicy ?? 'false') === String(process.env.CRAMA_REQUIRE_SUBSCRIPTION === 'true')) return null;
        // Missing counters are zero for workspaces created before this protocol.
        const privileged = ['owner', 'manager'].includes(membership.data().role);
        const versions = Object.fromEntries(['customers', 'orders', 'drafts', ...operationCollections, ...publicFinanceCollections, ...retailCollections, ...(privileged ? privateFinanceCollections : [])].map(key => [key, current.data().collectionRevisions?.[key] ?? 0]));
        const result = {workspace: {id: current.id, ...current.data(), entitlements: entitlementState(current.data(), process.env.CRAMA_REQUIRE_SUBSCRIPTION === 'true'), memberRole: membership.data().role, collectionRevisions: versions}};
        if (!privileged) for (const key of privateFinanceCollections) result[key] = [];
        await Promise.all(Object.keys(versions).map(async key => {
          if (String(versions[key]) === request.query[`${key}Revision`]) return;
          let query = workspace.collection(key);
          const previous = Number(request.query[`${key}Revision`]);
          if ([...publicFinanceCollections, ...retailCollections, ...privateFinanceCollections].includes(key) && Number.isSafeInteger(previous) && previous >= 0 && previous <= versions[key]) {
            query = query.where('_revision', '>', previous);
            (result.deltas ??= []).push(key);
          }
          result[key] = rows(await transaction.get(query));
        }));
        return result;
      }, {readOnly: true});
      if (result === null) return response.status(304).end();
      return response.json(result);
    }
    if (process.env.CRAMA_REQUIRE_SUBSCRIPTION === 'true' && request.method !== 'GET' && ['garments', 'customers', 'orders', 'drafts', 'materials', 'suppliers', 'employees', 'attendance', 'payroll', 'expenses', 'invoices', 'credits', ...retailCollections].includes(entity) && !(entity === 'payroll' && recordId === 'preview')) enforceEntitlement((await workspace.get()).data(), true, paymentConfig().configured);
    if (await handleIntegrations({request, response, workspace, path, body, db, uid, role: membership.data().role, changed, audit})) return;
    if (await handleTeam({request, response, workspace, path, body, db, uid, role: membership.data().role, changed, audit})) return;
    if (await handleGarments({request, response, workspace, path, body, db, uid, role: membership.data().role, changed, audit})) return;
    if (await handleFinance({request, response, workspace, path, body, db, uid, role: membership.data().role, changed, audit})) return;
    if (await handleRetail({request, response, workspace, path, body, db, uid, role: membership.data().role, changed, audit})) return;
    if (await handleOperations({request, response, workspace, path, body, db, uid, role: membership.data().role, changed, audit})) return;
    if (entity === 'customers' && path.length === 3 && request.method === 'POST') {
      const value = customerInput(body);
      const id = identifier(body.requestId);
      const customer = workspace.collection('customers').doc(id);
      const result = await db.runTransaction(async transaction => {
        const existing = await transaction.get(customer);
        if (existing.exists) return {id, ...existing.data()};
        const record = {...value, measurements: {}, createdAt: new Date().toISOString(), createdBy: uid};
        transaction.set(customer, record); changed(transaction, workspace, 'customers'); audit(transaction, workspace, uid, 'customer.created', id);
        return {id, ...record};
      });
      return response.status(201).json(result);
    }
    if (entity === 'drafts' && path.length === 4 && request.method === 'PUT') {
      const draft = {...draftInput({...body, id: identifier(recordId)}), fabricOptions: fabricOptionsInput(body.fabricOptions)};
      await db.runTransaction(async transaction => {
        const submitted = await transaction.get(workspace.collection('order_requests').doc(draft.id));
        if (submitted.exists) throw new ApiError(409, 'This draft has already been submitted.');
        if (draft.customerId && !(await transaction.get(workspace.collection('customers').doc(draft.customerId))).exists) throw new ApiError(400, 'Customer not found.');
        transaction.set(workspace.collection('drafts').doc(draft.id), {...draft, updatedBy: uid}); changed(transaction, workspace, 'drafts');
      });
      return response.json(draft);
    }
    if (entity === 'drafts' && path.length === 4 && request.method === 'DELETE') {
      await db.runTransaction(async transaction => {
        const draft = workspace.collection('drafts').doc(identifier(recordId));
        if (!(await transaction.get(draft)).exists) return;
        transaction.delete(draft); changed(transaction, workspace, 'drafts');
      });
      return response.status(204).end();
    }
    if (entity === 'orders' && path.length === 3 && request.method === 'POST') {
      const draftId = identifier(body.id);
      const result = await db.runTransaction(async transaction => {
        const requestRecord = workspace.collection('order_requests').doc(draftId);
        const submitted = await transaction.get(requestRecord);
        if (submitted.exists) {
          const existing = await transaction.get(workspace.collection('orders').doc(submitted.data().orderId));
          return {id: existing.id, ...existing.data()};
        }
        const customGarment = await transaction.get(workspace.collection('garments').doc(identifier(body.garmentId)));
        const options = fabricOptionsInput(body.fabricOptions);
        let garmentSpec = customGarment.exists ? {id:customGarment.id,...customGarment.data()} : garments.find(g=>g.id===body.garmentId);
        if(!garmentSpec || garmentSpec.archived) throw new ApiError(400,'Choose an active garment.');
        const componentSpecs = await Promise.all((garmentSpec.components ?? []).map(async id=>{ const doc=await transaction.get(workspace.collection('garments').doc(id));return doc.exists ? {id,...doc.data()} : garments.find(g=>g.id===id); }));
        if(componentSpecs.some(g=>!g || g.archived || g.recipe==='set')) throw new ApiError(400,'Choose active individual set components.');
        if(garmentSpec.recipe==='set') garmentSpec={...garmentSpec,measurements:componentSpecs.flatMap(g=>g.measurements.map(k=>`${g.id}_${k}`)),labels:Object.fromEntries(componentSpecs.flatMap(g=>g.measurements.map(k=>[`${g.id}_${k}`,`${g.name} · ${g.labels?.[k] ?? k}`])))};
        const input = orderInput(body, new Date(), [garmentSpec]);
        if(options && !garmentSpec.variants?.includes(options.variant)) throw new ApiError(400,'Choose a current garment variant.');
        const [studio, customer] = await Promise.all([transaction.get(workspace), transaction.get(workspace.collection('customers').doc(input.customerId))]);
        if (!customer.exists) throw new ApiError(400, 'Choose an existing customer.');
        const number = studio.data().nextOrderNumber;
        const id = `ORD-${String(number).padStart(4, '0')}`;
        const value = {fabricOptions: options, garmentSpecs: [garmentSpec, ...componentSpecs].map(g=>({...g, priceCents:g.priceCents ?? 0})), currency: input.currency, customerId: input.customerId, garmentId: input.garmentId, itemName: input.itemName, notes: input.notes, dueDate: input.dueDate, measurements: input.measurements, priceCents: input.priceCents, paidCents: input.depositCents, stage: 'inProgress', createdAt: new Date().toISOString(), createdBy: uid};
        transaction.create(workspace.collection('orders').doc(id), value);
        transaction.set(requestRecord, {orderId: id});
        transaction.delete(workspace.collection('drafts').doc(input.id));
        if (Object.keys(input.measurements).length) transaction.update(customer.ref, {measurements: input.measurements});
        if (input.depositCents) transaction.create(workspace.collection('orders').doc(id).collection('payments').doc('deposit'), {amountCents: input.depositCents, receivedAt: value.createdAt, recordedBy: uid});
        transaction.update(workspace, {nextOrderNumber: number + 1, revision: FieldValue.increment(1), 'collectionRevisions.orders': FieldValue.increment(1), 'collectionRevisions.drafts': FieldValue.increment(1), ...(Object.keys(input.measurements).length ? {'collectionRevisions.customers': FieldValue.increment(1)} : {})});
        audit(transaction, workspace, uid, 'order.created', id);
        return {id, ...value};
      });
      return response.status(201).json(result);
    }
    if (entity === 'orders' && path.length === 4 && request.method === 'PATCH') {
      const orderRef = workspace.collection('orders').doc(identifier(recordId));
      await db.runTransaction(async transaction => {
        const current = await transaction.get(orderRef);
        if (!current.exists) throw new ApiError(404, 'Order not found.');
        if (current.data().stage === body.stage) return;
        if (body.stage === 'cancelled' && current.data().activeCheckoutId) throw new ApiError(409, 'Cancel the active payment link before cancelling this order.');
        validateTransition(current.data().stage, body.stage);
        transaction.update(orderRef, {stage: body.stage}); changed(transaction, workspace, 'orders'); audit(transaction, workspace, uid, 'order.status', current.id);
      });
      return response.status(204).end();
    }
    if (entity === 'orders' && path.length === 5 && path[4] === 'payments' && request.method === 'POST') {
      if (!['owner', 'manager'].includes(membership.data().role)) throw new ApiError(403, 'Only an owner or manager can record payments.');
      const orderRef = workspace.collection('orders').doc(identifier(recordId));
      const paymentRef = orderRef.collection('payments').doc(identifier(body.requestId));
      await db.runTransaction(async transaction => {
        const [order, previous] = await Promise.all([transaction.get(orderRef), transaction.get(paymentRef)]);
        if (!order.exists) throw new ApiError(404, 'Order not found.');
        if (previous.exists) {
          if (previous.data().amountCents !== body.amountCents) throw new ApiError(409, 'This payment reference was already used for a different amount.');
          return;
        }
        if (order.data().activeCheckoutId) throw new ApiError(409, 'An online payment link is active. Cancel it before recording manual payments.');
        validatePayment(order.data(), body.amountCents);
        transaction.create(paymentRef, {amountCents: body.amountCents, receivedAt: new Date().toISOString(), recordedBy: uid});
        transaction.update(orderRef, {paidCents: order.data().paidCents + body.amountCents}); changed(transaction, workspace, 'orders'); audit(transaction, workspace, uid, 'payment.recorded', order.id);
      });
      return response.status(204).end();
    }
    throw new ApiError(404, 'Endpoint not found.');
  } catch (error) {
    if (error instanceof ApiError) return response.status(error.status).json({error: error.message});
    // Never log request bodies, identity tokens, credentials or customer details.
    console.error('CRAMA API error', {code: error.code ?? 'internal', type: error.name});
    return response.status(500).json({error: 'The operation could not be completed. Please try again.'});
  }
});
