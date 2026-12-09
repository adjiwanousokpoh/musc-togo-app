import { HttpsError } from 'firebase-functions/v2/https';

import type { Caller, Role } from './model.js';

/** Vérifie qu'un appel vient d'une personne connectée. Messages en français : ils remontent jusqu'à l'app. */
export function requireCaller(caller: Caller | undefined): Caller {
  if (!caller) {
    throw new HttpsError('unauthenticated', 'Connecte-toi pour continuer.');
  }
  return caller;
}

export function roleOf(caller: Caller): Role | undefined {
  const role = caller.token.role;
  return role === 'treasurer' || role === 'board' || role === 'superadmin' ? role : undefined;
}

export function requireRole(caller: Caller | undefined, allowed: Role[]): Caller {
  const c = requireCaller(caller);
  const role = roleOf(c);
  if (!role || !allowed.includes(role)) {
    throw new HttpsError('permission-denied', "Tu n'as pas les droits pour cette action.");
  }
  return c;
}

export function requireMember(caller: Caller | undefined): Caller {
  const c = requireCaller(caller);
  if (c.token.member !== true) {
    throw new HttpsError('permission-denied', 'Réservé aux membres.');
  }
  return c;
}

export function requireString(value: unknown, field: string, maxLength = 500): string {
  if (typeof value !== 'string' || value.trim().length === 0 || value.length > maxLength) {
    throw new HttpsError('invalid-argument', `Champ « ${field} » manquant ou invalide.`);
  }
  return value.trim();
}
