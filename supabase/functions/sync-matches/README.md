# Synchronisation des matchs MUSC TOGO

La fonction `sync-matches` lit `/v4/teams/66/matches` chez football-data.org. Elle vérifie la session et l’adhésion, puis met en cache les matchs dans `public.matches`. Le jeton football-data.org reste dans les secrets Supabase ; aucune requête du téléphone ne contacte le fournisseur directement. Une invocation peut interroger le fournisseur au plus une fois toutes les 10 minutes.

## Mise en service

1. Créer un jeton API sur football-data.org et vérifier que le plan couvre les compétitions voulues.
2. Appliquer la migration `20261210150000_match_sync_state.sql` au projet Supabase MUSC TOGO.
3. Ajouter le secret `FOOTBALL_DATA_API_TOKEN` dans **Supabase → Edge Functions → Secrets**. Ne pas le mettre dans l’app, Git, une capture d’écran ou un message.
4. Déployer `sync-matches` avec le projet `pavsxcycqctosbsujxxy`.
5. Ouvrir Matchs dans l’app connectée avec un compte membre. La fonction se lance à l’ouverture ; tirer la liste vers le bas redemande une synchronisation, sous réserve du délai de protection serveur.

Avec la CLI Supabase, depuis `Code/` :

```powershell
supabase link --project-ref pavsxcycqctosbsujxxy
supabase db push
supabase functions deploy sync-matches
```

Ajouter le jeton directement dans le gestionnaire de secrets du tableau de bord Supabase ; ne pas le passer en argument de commande, ni le copier dans un fichier versionné ou une conversation.

## Couverture

L’équipe est exclusivement identifiée par l’ID `66`. L’API ne fournit que les compétitions et saisons accessibles au jeton. L’offre gratuite ne constitue pas un historique complet : les rencontres des saisons actives disparaissent de l’API 30 jours après leur dernier match. Un plan donnant l’historique est nécessaire pour remonter jusqu’aux saisons archivées couvertes par ce plan. Les changements de calendrier futurs ne sont visibles qu’après publication par le fournisseur.

Références fournisseur : [endpoint Matchs d’une équipe](https://docs.football-data.org/general/v4/team.html), [couverture par formule](https://www.football-data.org/coverage), [tarifs et historique](https://www.football-data.org/pricing), [règles de saison active](https://www.football-data.org/documentation/api).
