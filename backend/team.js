import {createHash} from 'node:crypto';
import {ApiError, identifier, text} from './domain.js';
const hash = token => createHash('sha256').update(token).digest('hex');
function token(value) { if (typeof value !== 'string' || !/^[A-Za-z0-9_-]{43}$/.test(value)) throw new ApiError(400, 'Invitation code is invalid.'); return value; }
export async function acceptInvitation({db, body, user, response}) {
  if (!user.email_verified) throw new ApiError(403, 'Verify your email before accepting an invitation.');
  const parts = text(body.code, 'Invitation code', {max: 200}).split('.');
  if (parts.length !== 2) throw new ApiError(400, 'Invitation code is invalid.');
  const studio = db.collection('crama_v1_workspaces').doc(identifier(parts[0])), invite = studio.collection('invitations').doc(hash(token(parts[1])));
  const result = await db.runTransaction(async tx => {
    const [workspace, invitation, existing] = await Promise.all([tx.get(studio), tx.get(invite), tx.get(studio.collection('members').doc(user.uid))]);
    if (!workspace.exists || !invitation.exists || invitation.data().email !== user.email?.toLowerCase()) throw new ApiError(403, 'This invitation is not available for your verified email.');
    if (invitation.data().acceptedBy === user.uid) return {id: studio.id, name: workspace.data().name};
    if (invitation.data().revoked || invitation.data().acceptedBy || invitation.data().expiresAt < new Date().toISOString()) throw new ApiError(409, 'This invitation has expired or was revoked.');
    if (existing.exists) throw new ApiError(409, 'You already have access to this studio.');
    const member = {role: invitation.data().role, email: invitation.data().email, joinedAt: new Date().toISOString()};
    tx.create(studio.collection('members').doc(user.uid), member);
    tx.set(db.collection('crama_v1_users').doc(user.uid).collection('memberships').doc(studio.id), {name: workspace.data().name, role: member.role});
    tx.update(invite, {acceptedBy: user.uid, acceptedAt: member.joinedAt});
    return {id: studio.id, name: workspace.data().name};
  });
  response.json(result);
}
export async function handleTeam({request, response, workspace, path, body, db, uid, role, changed, audit}) {
  const entity = path[2];
  if (!['team-members', 'team-invitations'].includes(entity)) return false;
  if (!['owner', 'manager'].includes(role)) throw new ApiError(403, 'Only owners and managers can view studio access.');
  if (entity === 'team-members' && request.method === 'GET' && path.length === 3) {
    const members = await workspace.collection('members').limit(200).get();
    response.json({members: members.docs.map(d => ({id: d.id, role: d.data().role, email: d.data().email ?? '', joinedAt: d.data().joinedAt ?? d.data().createdAt ?? ''}))}); return true;
  }
  if (role !== 'owner') throw new ApiError(403, 'Only the owner can change studio access.');
  if (entity === 'team-invitations' && request.method === 'POST' && path.length === 3) {
    const email = text(body.email, 'Email', {max: 254}).toLowerCase();
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email) || !['manager', 'staff'].includes(body.role)) throw new ApiError(400, 'Choose a valid email and role.');
    const raw = token(body.token), ref = workspace.collection('invitations').doc(hash(raw));
    const value = await db.runTransaction(async tx => {
      const old = await tx.get(ref);
      if (old.exists) { if (old.data().email !== email || old.data().role !== body.role) throw new ApiError(409, 'Invitation reference already used.'); return old.data(); }
      const value = {email, role: body.role, expiresAt: new Date(Date.now() + 7 * 86400000).toISOString(), createdBy: uid, createdAt: new Date().toISOString(), revoked: false};
      tx.create(ref, value); audit(tx, workspace, uid, 'invitation.created', ref.id); return value;
    });
    response.json({code: `${workspace.id}.${raw}`, expiresAt: value.expiresAt, email, role: body.role}); return true;
  }
  if (entity === 'team-invitations' && request.method === 'PATCH' && path.length === 3) {
    const ref = workspace.collection('invitations').doc(hash(token(body.token)));
    await db.runTransaction(async tx => { const invitation = await tx.get(ref); if (!invitation.exists) throw new ApiError(404, 'Invitation not found.'); if (invitation.data().acceptedBy) throw new ApiError(409, 'This invitation was accepted. Revoke the member’s access instead.'); if (!invitation.data().revoked) { tx.update(ref, {revoked: true}); audit(tx, workspace, uid, 'invitation.revoked', ref.id); } }); response.json({revoked: true}); return true;
  }
  if (entity === 'team-members' && request.method === 'PATCH' && path.length === 4) {
    if (!['manager', 'staff', 'revoke'].includes(body.role)) throw new ApiError(400, 'Choose a valid access level.');
    const memberId = identifier(path[3]);
    await db.runTransaction(async tx => {
      const [studio, current] = await Promise.all([tx.get(workspace), tx.get(workspace.collection('members').doc(memberId))]);
      if (memberId === studio.data().ownerId || memberId === uid) throw new ApiError(403, 'The owner’s access cannot be changed here.');
      if (!current.exists) throw new ApiError(404, 'Member not found.');
      const member = workspace.collection('members').doc(memberId), membership = db.collection('crama_v1_users').doc(memberId).collection('memberships').doc(workspace.id);
      if (body.role === 'revoke') { tx.delete(member); tx.delete(membership); } else { tx.update(member, {role: body.role}); tx.set(membership, {name: studio.data().name, role: body.role}); }
      changed(tx, workspace, 'members'); audit(tx, workspace, uid, 'membership.changed', memberId);
    });
    response.json({updated: true}); return true;
  }
  throw new ApiError(404, 'Endpoint not found.');
}
