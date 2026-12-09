// Modèle de données partagé par les Functions. Détail : docs/MODELE-DONNEES.md.

import type { Timestamp } from 'firebase-admin/firestore';

export const REGION = 'europe-west1';

/** Statut d'adhésion (parcours utilisateur : inscrit → demande → membre ou refusée). */
export type MembershipStatus = 'none' | 'pending' | 'member' | 'refused';

/** Rôles attribués par le super administrateur, en plus de la qualité de membre. */
export type StaffRole = 'treasurer' | 'board';
export type Role = StaffRole | 'superadmin';

export interface UserDoc {
  firstName: string;
  lastName: string;
  phone: string;
  city: string;
  photoUrl?: string | null;
  fcmTokens?: string[];
  membershipStatus: MembershipStatus;
  membershipRequest?: {
    requestedAt: Timestamp;
    claimsExistingMember: boolean;
    rulesAcceptedAt: Timestamp;
  };
  refusalReason?: string | null;
  memberNumber?: string;
  memberSince?: Timestamp;
  role?: Role | null;
  paidUntil?: Timestamp | null;
  createdAt: Timestamp;
  updatedAt?: Timestamp;
}

export interface ClubSettings {
  /** Préfixe des numéros de membre : PREFIXE-AAAA-NNNN (point ouvert : MUSC ou MUSCU). */
  memberNumberPrefix?: string;
  /** Cotisation (tâche T03, pas encore fixée par le bureau). */
  dues?: { amountXof: number; periodMonths: number };
}

export type PaymentMethod = 'tmoney' | 'moov';
export type PaymentStatus = 'pending' | 'succeeded' | 'failed';

export interface PaymentDoc {
  uid: string;
  purpose: 'dues';
  amountXof: number;
  currency: 'XOF';
  method: PaymentMethod;
  payerPhone: string;
  periodMonths: number;
  status: PaymentStatus;
  provider: string;
  providerRef?: string | null;
  failureReason?: string | null;
  coversUntil?: Timestamp | null;
  createdAt: Timestamp;
  completedAt?: Timestamp | null;
}

/** Personne qui appelle une Function (jeton Firebase Auth vérifié). */
export interface Caller {
  uid: string;
  token: { role?: string; member?: boolean; [key: string]: unknown };
}
