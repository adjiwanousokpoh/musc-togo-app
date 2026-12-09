import { FieldValue, type Firestore, type Transaction } from 'firebase-admin/firestore';

/**
 * Journal d'audit (cahier des charges M4-08, M15-07) : qui, quand, quoi,
 * avant / après. Non modifiable : écrit seulement par le serveur, lu par le
 * super administrateur (voir firestore.rules).
 */
export interface AuditEntry {
  action: string;
  actorUid: string | null;
  targetUid?: string | null;
  entity: string;
  before?: Record<string, unknown> | null;
  after?: Record<string, unknown> | null;
}

export function writeAudit(db: Firestore, tx: Transaction, entry: AuditEntry): void {
  tx.create(db.collection('auditLog').doc(), {
    ...entry,
    targetUid: entry.targetUid ?? null,
    before: entry.before ?? null,
    after: entry.after ?? null,
    at: FieldValue.serverTimestamp(),
  });
}
