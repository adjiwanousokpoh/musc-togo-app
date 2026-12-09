import { createHmac, timingSafeEqual } from 'node:crypto';

import type { PaymentMethod } from '../model.js';

/**
 * Interface commune aux agrégateurs Mobile Money (guide technique :
 * `PaymentProvider`). Le choix entre PayGate Global et CinetPay (tâche T18)
 * se fera en écrivant une seconde implémentation ; le reste du code ne change pas.
 */
export interface PaymentProvider {
  readonly name: string;

  /** Demande le paiement à l'agrégateur ; le client valide ensuite sur son téléphone. */
  initiate(request: {
    reference: string;
    amountXof: number;
    method: PaymentMethod;
    payerPhone: string;
  }): Promise<{ providerRef: string }>;

  /**
   * Lit une notification serveur (webhook) de l'agrégateur. Lève une erreur si
   * la signature est absente ou fausse : seul l'agrégateur peut confirmer un paiement.
   */
  parseWebhook(rawBody: Buffer, headers: Record<string, string | string[] | undefined>): WebhookEvent;
}

export interface WebhookEvent {
  /** Identifiant du document `payments` (notre référence, gage d'idempotence). */
  reference: string;
  providerRef: string;
  status: 'succeeded' | 'failed';
  amountXof: number;
  failureReason?: string;
}

export class InvalidWebhookSignature extends Error {
  constructor() {
    super('Signature du webhook invalide');
  }
}

export const FAKE_SIGNATURE_HEADER = 'x-musc-signature';

/**
 * Faux agrégateur, pour les émulateurs et les tests seulement : accepte toutes
 * les demandes et signe ses webhooks avec un secret partagé (HMAC-SHA256).
 * Refusé en production (voir `providerFromEnv`).
 */
export class FakePaymentProvider implements PaymentProvider {
  readonly name = 'fake';

  constructor(private readonly webhookSecret: string) {}

  async initiate(request: { reference: string }): Promise<{ providerRef: string }> {
    return { providerRef: `FAKE-${request.reference}` };
  }

  sign(rawBody: Buffer): string {
    return createHmac('sha256', this.webhookSecret).update(rawBody).digest('hex');
  }

  parseWebhook(rawBody: Buffer, headers: Record<string, string | string[] | undefined>): WebhookEvent {
    const header = headers[FAKE_SIGNATURE_HEADER];
    const received = Buffer.from(typeof header === 'string' ? header : '', 'hex');
    const expected = Buffer.from(this.sign(rawBody), 'hex');
    if (received.length !== expected.length || !timingSafeEqual(received, expected)) {
      throw new InvalidWebhookSignature();
    }
    const body = JSON.parse(rawBody.toString('utf8')) as Partial<WebhookEvent>;
    if (
      typeof body.reference !== 'string' ||
      typeof body.providerRef !== 'string' ||
      (body.status !== 'succeeded' && body.status !== 'failed') ||
      typeof body.amountXof !== 'number'
    ) {
      throw new InvalidWebhookSignature();
    }
    return body as WebhookEvent;
  }
}

/** Agrégateur selon l'environnement. Le faux n'est accepté que dans les émulateurs. */
export function providerFromEnv(env: NodeJS.ProcessEnv = process.env): PaymentProvider {
  const name = env.PAYMENT_PROVIDER ?? 'fake';
  if (name === 'fake') {
    if (env.FUNCTIONS_EMULATOR !== 'true' && env.NODE_ENV !== 'test') {
      throw new Error('Le faux agrégateur de paiement est interdit hors des émulateurs.');
    }
    return new FakePaymentProvider(env.FAKE_PAYMENT_WEBHOOK_SECRET ?? 'secret-de-dev');
  }
  throw new Error(`Agrégateur « ${name} » pas encore implémenté (tâche T18).`);
}
