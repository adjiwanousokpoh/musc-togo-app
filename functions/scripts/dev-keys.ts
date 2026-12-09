// Crée la clé de signature des cartes de membre pour les ÉMULATEURS uniquement.
// Écrit functions/.secret.local (exclu de Git) et affiche la clé publique à
// copier dans lib/app/config.dart (configuration « dev » de l'app).
// La clé de production sera créée à la tâche T05 et rangée dans Secret Manager.
import { generateKeyPairSync } from 'node:crypto';
import { existsSync, writeFileSync } from 'node:fs';
import { resolve } from 'node:path';

import { rawPublicKeyBase64 } from '../src/memberCard.js';

const target = resolve(__dirname, '../.secret.local');
if (existsSync(target) && !process.argv.includes('--force')) {
  console.log('functions/.secret.local existe déjà (relancer avec --force pour le remplacer).');
  process.exit(0);
}
const { privateKey } = generateKeyPairSync('ed25519');
const pem = privateKey.export({ format: 'pem', type: 'pkcs8' }).toString();
writeFileSync(target, `MEMBER_CARD_PRIVATE_KEY="${pem.trim().replace(/\n/g, '\\n')}"\n`);
console.log('Clé publique (dev) :', rawPublicKeyBase64(privateKey));
