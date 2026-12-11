-- =============================================================================
-- MUSC TOGO — Seed data (événements de démonstration)
-- =============================================================================
-- Prérequis : migrations 20261210210000_event_type et
--             20261210210001_event_registration_guard appliquées.
-- =============================================================================

-- ─── Événements ───────────────────────────────────────────────────────────────
-- created_by : premier profil existant (super admin / premier inscrit)
DO $$
DECLARE
  _author uuid;
BEGIN
  SELECT id INTO _author FROM public.profiles ORDER BY created_at LIMIT 1;
  IF _author IS NULL THEN
    RAISE EXCEPTION 'Aucun profil trouvé — créer un compte avant de charger le seed.';
  END IF;

  -- ── Passés ──────────────────────────────────────────────────────────────────
  INSERT INTO public.events
    (id, type, audience, title, description, location, starts_at, ends_at, capacity, price_xof, created_by)
  VALUES
    (
      'b1a00000-0000-0000-0000-000000000001',
      'screening', 'members',
      'Projection : Man United vs Aston Villa',
      'Man United se déplace à Villa Park pour ce choc de Premier League. '
      'Venez supporter les Red Devils entre fans. Entrée libre pour les membres.',
      'Tropic Bar, Lomé',
      NOW() - INTERVAL '25 days' + TIME '15:00:00',
      NOW() - INTERVAL '25 days' + TIME '17:30:00',
      60, 0, _author
    ),
    (
      'b1a00000-0000-0000-0000-000000000002',
      'meeting', 'members',
      'Réunion mensuelle de novembre',
      'Point sur les cotisations, bilan des activités du mois et '
      'préparation de l''assemblée générale de décembre.',
      'Siège du club, Lomé',
      NOW() - INTERVAL '11 days' + TIME '15:00:00',
      NOW() - INTERVAL '11 days' + TIME '17:00:00',
      30, 0, _author
    ),
    (
      'b1a00000-0000-0000-0000-000000000003',
      'outing', 'members',
      'Sortie plage du club',
      'Journée détente entre supporters : foot sur le sable, repas partagé '
      'et photos du club. Venez avec votre maillot.',
      'Plage de Lomé, départ devant le siège',
      NOW() - INTERVAL '4 days' + TIME '09:00:00',
      NOW() - INTERVAL '4 days' + TIME '18:00:00',
      40, 0, _author
    ),

  -- ── Aujourd'hui ─────────────────────────────────────────────────────────────
    (
      'b1a00000-0000-0000-0000-000000000004',
      'screening', 'public',
      'Projection : Man United vs Bournemouth',
      'Man United reçoit Bournemouth à Old Trafford ce soir. '
      'Entrée libre pour tous, membres et sympathisants bienvenus.',
      'Tropic Bar, Lomé',
      DATE_TRUNC('day', NOW()) + TIME '20:00:00',
      DATE_TRUNC('day', NOW()) + TIME '22:30:00',
      60, 0, _author
    ),

  -- ── À venir ─────────────────────────────────────────────────────────────────
    (
      'b1a00000-0000-0000-0000-000000000005',
      'screening', 'public',
      'Projection : Man United vs Manchester City',
      'Derby de Manchester ! Venez nombreux supporter les Red Devils. '
      'Entrée gratuite pour les membres. Réservez votre place.',
      'Tropic Bar, Lomé',
      NOW() + INTERVAL '3 days' + TIME '16:00:00',
      NOW() + INTERVAL '3 days' + TIME '18:30:00',
      60, 0, _author
    ),
    (
      'b1a00000-0000-0000-0000-000000000006',
      'outing', 'members',
      'Sortie de Noël du club',
      'Sortie entre supporters pour célébrer Noël ! Transport en bus depuis Lomé. '
      'Pique-nique inclus. Inscription auprès du bureau avant le 18 déc.',
      'Cascade de Kpalimé',
      NOW() + INTERVAL '11 days' + TIME '09:00:00',
      NOW() + INTERVAL '11 days' + TIME '20:00:00',
      25, 5000, _author
    ),
    (
      'b1a00000-0000-0000-0000-000000000007',
      'general_assembly', 'members',
      'Assemblée générale annuelle 2026',
      'Bilan moral et financier, renouvellement du bureau, projets 2027. '
      'Présence obligatoire pour les membres du bureau. Carte de membre requise.',
      'Hôtel Onomo, Lomé',
      NOW() + INTERVAL '17 days' + TIME '15:00:00',
      NOW() + INTERVAL '17 days' + TIME '18:00:00',
      100, 0, _author
    )
  ON CONFLICT (id) DO NOTHING;
END $$;
