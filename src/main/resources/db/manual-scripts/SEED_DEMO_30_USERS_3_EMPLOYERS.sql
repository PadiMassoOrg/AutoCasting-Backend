-- ============================================================
-- DEMO SEED (DEV/TEST)
-- - 3 employers: asd@asd.com / asd10@asd.com / asd20@asd.com (password: asdasd)
--   * asd@asd.com   -> ASD Studios (company) -- también funciona como TALENT (dual-mode, ver abajo)
--   * asd10@asd.com -> Agencia Vértice Talentos (talent_agency)
--   * asd20@asd.com -> Sur Content Producciones (producer)
-- - 30 talents: asd1@asd.com ... asd30@asd.com (password: asdasd)
-- - 22 castings totales, 5 roles c/u (110 roles totales):
--   * asd@asd.com: 18 castings (13 published, 2 draft -- uno completo y uno incompleto --,
--     1 paused, 1 closed, 1 archived), para cubrir todos los status posibles y dejar drafts
--     editables listos para pruebas de employer.
--   * asd10@asd.com / asd20@asd.com: 2 castings c/u sin cambios (1 draft + 1 published).
-- - cada role de casting PUBLISHED recibe entre 3 y 16 applicants (distribución determinística;
--   el límite 16 en vez de 15 es por la aplicación adicional garantizada de asd@asd.com, ver
--   siguiente punto); roles de castings DRAFT no reciben applicants (aún no publicados)
-- - asd@asd.com (dual-mode: TALENT + EMPLOYER) aplica como talent a exactamente 1 role de cada
--   uno de los 15 castings PUBLISHED distintos que existen en todo el seed (15 aplicaciones a
--   15 castings diferentes), para pruebas de talent-side sobre la misma cuenta que administra
--   sus propios castings como employer.
-- - talent gender/ethnicity/hair/eye/diet/height/weight/measurements/tattoo/passport/driving_license
--   y casting_role gender/ethnicity/pay_rate_type varían de forma determinística (hash-based) para
--   habilitar pruebas reales de los filtros de búsqueda de talent-database y casting-database
-- - cada talent recibe 6 registros de education y 6 de credits (hash-based, idempotente) para
--   habilitar pruebas de scroll en el InfoCarousel de public-profile
-- - legal_acceptances para current TERMS + PRIVACY (locale=es) en los usuarios seed
-- - 5 talent profiles NO visibles en el catálogo (faltan fotos obligatorias), para probar el filtro
--   "No visible en catálogo" y los emails de "Completá tu perfil" de Admin:
--   * asd26 / asd27: sin headshot ni full body, onboarding de talent IN_PROGRESS
--   * asd28: solo headshot; asd29: solo full body
--   * asd25: employer puro (onboarding de talent NOT_STARTED, employer IN_PROGRESS, modo EMPLOYER)
--   no reciben aplicaciones (sin fotos no pueden postularse)
-- - personas para probar los emails masivos de Admin (email_deliveries / baja / suspensión):
--   * asd21: TALENT_WELCOME enviado hace 3 días (se omite por RECENTLY_SENT, salvo "forzar")
--   * asd22: TALENT_WELCOME enviado hace 25 días (se puede reenviar)
--   * asd23: TALENT_WELCOME enviado hace 40 días y dado de baja (fila deshabilitada, "De baja")
--   * asd24: suspendido (fila deshabilitada)
--   * asd25: employer puro (fuera de la audiencia de TALENT_WELCOME)
--   * asd26: TALENT_WELCOME (variante "completá tu perfil") enviado hace 5 días
--   * asd10: talent + employer, TALENT_WELCOME enviado hace 15 días
--   * asd30: dado de baja por un admin (sin token ni envíos previos; "Lista de emails" = no)
--   asd21/asd22/asd23 tienen token de baja fijo `seed-unsub-<usuario>` para probar el link
--   /unsubscribe/<token> del Frontend (ej. /unsubscribe/seed-unsub-asd22).
-- - 37 events demo (8 terminados, 7 en curso, 22 futuros; FREE / FREE_WITH_RESERVATION / PAY_AT_DOOR / ONLINE) con fechas relativas a hoy, para probar el catálogo público, su orden y el botón de Admin "Eliminar eventos terminados"
-- - "Mis Eventos" (GET /events/mine): asd@asd.com tiene 11 eventos visibles (pagina con 9 en desktop y 6 en mobile),
--   asd25 (employer puro) tiene 1 (el evento es del user, no del profile) y asd5 no tiene ninguno (estado vacío)
--
-- - los employers seed no tienen logo (image_url NULL); las fotos de talent usan URLs externas (Pexels).
--   El seed no escribe URLs de Supabase Storage.
-- - antes de borrar los castings seed también borra las proposals que los referencian (V54/V56).
--
-- Reejecutable (idempotente) en cualquier momento, con backend levantado o no.
-- Requiere schema y metadata al día (Flyway aplicado).
--
-- Ejecución segura:
-- 1) Crea procedure
-- 2) Ejecuta en transacción
-- 3) Si falla algo => rollback completo
-- ============================================================

DROP PROCEDURE IF EXISTS public.seed_demo_30_users_3_employers();

CREATE PROCEDURE public.seed_demo_30_users_3_employers()
LANGUAGE plpgsql
AS $proc$
DECLARE
  -- "Hoy" de negocio (America/Argentina/Buenos_Aires por defecto, como CastingDeadlines), no el del servidor.
  v_today date := (NOW() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date;
BEGIN
-- ============================================================
-- DEMO SEED (DEV/TEST)
-- - 3 employers: asd@asd.com / asd10@asd.com / asd20@asd.com (password: asdasd)
-- - 30 talents: asd1@asd.com ... asd30@asd.com (password: asdasd)
-- - 22 castings totales (18 para asd@asd.com con status variado, 2 c/u para los otros 2
--   employers), 5 roles c/u (110 roles totales)
-- - cada role de casting PUBLISHED recibe entre 3 y 16 applicants (distribución determinística)
-- - asd@asd.com (dual-mode) aplica a 15 castings PUBLISHED distintos como talent
-- - legal_acceptances para current TERMS + PRIVACY (locale=es) en los usuarios seed
-- - 37 events demo (8 terminados, 7 en curso, 22 futuros; FREE / FREE_WITH_RESERVATION / PAY_AT_DOOR / ONLINE) con fechas relativas a hoy, para probar el catálogo público, su orden y el botón de Admin "Eliminar eventos terminados"
-- - "Mis Eventos" (GET /events/mine): asd@asd.com tiene 11 eventos visibles (pagina con 9 en desktop y 6 en mobile),
--   asd25 (employer puro) tiene 1 (el evento es del user, no del profile) y asd5 no tiene ninguno (estado vacío)
--
-- Reejecutable (idempotente) en cualquier momento, con backend levantado o no.
-- ============================================================

  -- Evita ejecuciones concurrentes del seed en la misma base.
  PERFORM pg_advisory_xact_lock(hashtext('seed_demo_30_users_3_employers')::bigint);


-- ------------------------------------------------------------
-- 0) Precondiciones metadata (reutiliza Flyway, no inserta)
-- ------------------------------------------------------------
  IF NOT EXISTS (SELECT 1 FROM public.roles WHERE code = 'TALENT') THEN
    RAISE EXCEPTION 'Falta role TALENT. Ejecutá Flyway antes del seed.';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.roles WHERE code = 'EMPLOYER') THEN
    RAISE EXCEPTION 'Falta role EMPLOYER. Ejecutá Flyway antes del seed.';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public."plans" WHERE code = 'FREE') THEN
    RAISE EXCEPTION 'Falta plan FREE. Ejecutá Flyway antes del seed.';
  END IF;
  IF (SELECT COUNT(*) FROM public.gender_option WHERE string_code LIKE 'sitemetadata.gender.%') < 6 THEN
    RAISE EXCEPTION 'Faltan gender_option metadata (se requieren 6). Ejecutá Flyway antes del seed.';
  END IF;
  IF (SELECT COUNT(*) FROM public.ethnicity_option WHERE string_code LIKE 'sitemetadata.ethnicity.%') < 8 THEN
    RAISE EXCEPTION 'Faltan ethnicity_option metadata (se requieren 8). Ejecutá Flyway antes del seed.';
  END IF;
  IF (SELECT COUNT(*) FROM public.color_option WHERE category_string_code = 'sitemetadata.category.hair_color') < 11 THEN
    RAISE EXCEPTION 'Faltan color_option (hair_color) metadata (se requieren 11). Ejecutá Flyway antes del seed.';
  END IF;
  IF (SELECT COUNT(*) FROM public.color_option WHERE category_string_code = 'sitemetadata.category.eye_color') < 9 THEN
    RAISE EXCEPTION 'Faltan color_option (eye_color) metadata (se requieren 9). Ejecutá Flyway antes del seed.';
  END IF;
  IF (SELECT COUNT(*) FROM public.diet_option WHERE string_code LIKE 'sitemetadata.diet.%') < 11 THEN
    RAISE EXCEPTION 'Faltan diet_option metadata (se requieren 11). Ejecutá Flyway antes del seed.';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.company_type_option WHERE string_code = 'sitemetadata.company_type.company') THEN
    RAISE EXCEPTION 'Falta company type company. Ejecutá Flyway antes del seed.';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.company_type_option WHERE string_code = 'sitemetadata.company_type.talent_agency') THEN
    RAISE EXCEPTION 'Falta company type talent_agency. Ejecutá Flyway antes del seed.';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.company_type_option WHERE string_code = 'sitemetadata.company_type.producer') THEN
    RAISE EXCEPTION 'Falta company type producer. Ejecutá Flyway antes del seed.';
  END IF;
  IF (SELECT COUNT(*) FROM public.professions WHERE string_code LIKE 'sitemetadata.profession.%') < 8 THEN
    RAISE EXCEPTION 'Faltan professions metadata. Ejecutá Flyway antes del seed.';
  END IF;
  IF (SELECT COUNT(*) FROM public.skills WHERE string_code LIKE 'sitemetadata.skill.%') < 45 THEN
    RAISE EXCEPTION 'Faltan skills metadata (se requieren >=45). Ejecutá Flyway antes del seed.';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.casting_status_option WHERE string_code = 'sitemetadata.casting_status.published') THEN
    RAISE EXCEPTION 'Falta casting_status published. Ejecutá Flyway antes del seed.';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.casting_status_option WHERE string_code = 'sitemetadata.casting_status.draft') THEN
    RAISE EXCEPTION 'Falta casting_status draft. Ejecutá Flyway antes del seed.';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.project_type_option WHERE string_code = 'sitemetadata.project_type.commercial') THEN
    RAISE EXCEPTION 'Falta project_type commercial. Ejecutá Flyway antes del seed.';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.project_type_option WHERE string_code = 'sitemetadata.project_type.digital_content') THEN
    RAISE EXCEPTION 'Falta project_type digital_content. Ejecutá Flyway antes del seed.';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.project_type_option WHERE string_code = 'sitemetadata.project_type.documentary') THEN
    RAISE EXCEPTION 'Falta project_type documentary. Ejecutá Flyway antes del seed.';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.project_type_option WHERE string_code = 'sitemetadata.project_type.short_film') THEN
    RAISE EXCEPTION 'Falta project_type short_film. Ejecutá Flyway antes del seed.';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.casting_modality_option WHERE string_code = 'sitemetadata.casting_modality.on_site') THEN
    RAISE EXCEPTION 'Falta casting_modality on_site. Ejecutá Flyway antes del seed.';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.casting_modality_option WHERE string_code = 'sitemetadata.casting_modality.autocasting') THEN
    RAISE EXCEPTION 'Falta casting_modality autocasting. Ejecutá Flyway antes del seed.';
  END IF;
  IF (SELECT COUNT(*) FROM public.role_type_option WHERE string_code LIKE 'sitemetadata.role_type.%') < 8 THEN
    RAISE EXCEPTION 'Faltan role_type_option metadata (se requieren 8). Ejecutá Flyway antes del seed.';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.pay_rate_type_option WHERE string_code = 'sitemetadata.pay_rate_type.unpaid') THEN
    RAISE EXCEPTION 'Falta pay_rate_type unpaid. Ejecutá Flyway antes del seed.';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.pay_rate_type_option WHERE string_code = 'sitemetadata.pay_rate_type.fixed') THEN
    RAISE EXCEPTION 'Falta pay_rate_type fixed. Ejecutá Flyway antes del seed.';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.pay_rate_type_option WHERE string_code = 'sitemetadata.pay_rate_type.per_day') THEN
    RAISE EXCEPTION 'Falta pay_rate_type per_day. Ejecutá Flyway antes del seed.';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.pay_rate_type_option WHERE string_code = 'sitemetadata.pay_rate_type.per_hour') THEN
    RAISE EXCEPTION 'Falta pay_rate_type per_hour. Ejecutá Flyway antes del seed.';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.pay_rate_type_option WHERE string_code = 'sitemetadata.pay_rate_type.per_week') THEN
    RAISE EXCEPTION 'Falta pay_rate_type per_week. Ejecutá Flyway antes del seed.';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.pay_rate_type_option WHERE string_code = 'sitemetadata.pay_rate_type.to_be_agreed') THEN
    RAISE EXCEPTION 'Falta pay_rate_type to_be_agreed. Ejecutá Flyway antes del seed.';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.pay_rate_type_option WHERE string_code = 'sitemetadata.pay_rate_type.collaborative') THEN
    RAISE EXCEPTION 'Falta pay_rate_type collaborative. Ejecutá Flyway antes del seed.';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.currency_option WHERE string_code = 'sitemetadata.currency.ars') THEN
    RAISE EXCEPTION 'Falta currency ars. Ejecutá Flyway antes del seed.';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.currency_option WHERE string_code = 'sitemetadata.currency.usd') THEN
    RAISE EXCEPTION 'Falta currency usd. Ejecutá Flyway antes del seed.';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.casting_application_status_option WHERE string_code = 'sitemetadata.application_status.blank') THEN
    RAISE EXCEPTION 'Falta application_status blank. Ejecutá Flyway antes del seed.';
  END IF;

-- ------------------------------------------------------------
-- 1) Usuarios seed
-- ------------------------------------------------------------

CREATE TEMP TABLE tmp_seed_users (
  email text PRIMARY KEY,
  is_base boolean NOT NULL,
  stage_name text NOT NULL
) ON COMMIT DROP;

INSERT INTO tmp_seed_users (email, is_base, stage_name)
VALUES ('asd@asd.com', true, 'Dario Sombra');

INSERT INTO tmp_seed_users (email, is_base, stage_name)
SELECT
  format('asd%s@asd.com', gs.i) AS email,
  false AS is_base,
  trim(
    (ARRAY[
      'Luna','Gael','Mara','Bruno','Selene','Ivo','Ciro','Aitana','Nina','Tiziano',
      'Vera','Dante','Uma','Elio','Nora','Thiago','Alma','Renzo','Mila','Axel'
    ])[((gs.i - 1) % 20) + 1]
    || ' ' ||
    (ARRAY[
      'Montenegro','Rivas','Del Mar','Quintero','Salvatierra','Vidal','Acuña','Ferrer','Ortega','Mistral',
      'Larreta','Noguera','Pizarro','Valente','Soria','Del Río','Maldini','Carrizo','Balmaceda','Serrat'
    ])[(((gs.i - 1) * 7) % 20) + 1]
  ) AS stage_name
FROM generate_series(1, 30) AS gs(i);

-- Upsert users con password común: asdasd
INSERT INTO public.users (
  id, created_at, created_by, deleted, modified_at, modified_by,
  email, password, user_account_provider, active_mode,
  talent_onboarding_status, employer_onboarding_status
)
SELECT
  gen_random_uuid(), NOW(), 'SEED_DEMO', false, NOW(), 'SEED_DEMO',
  s.email,
  crypt('asdasd', gen_salt('bf', 10)),
  'LOCAL',
  CASE WHEN s.is_base THEN 'EMPLOYER' ELSE 'TALENT' END,
  'COMPLETED',
  CASE WHEN s.is_base THEN 'COMPLETED' ELSE 'NOT_STARTED' END
FROM tmp_seed_users s
ON CONFLICT (email) DO UPDATE SET
  password = crypt('asdasd', gen_salt('bf', 10)),
  user_account_provider = 'LOCAL',
  active_mode = EXCLUDED.active_mode,
  talent_onboarding_status = EXCLUDED.talent_onboarding_status,
  employer_onboarding_status = EXCLUDED.employer_onboarding_status,
  deleted = false,
  modified_at = NOW(),
  modified_by = 'SEED_DEMO';

-- Roles TALENT + EMPLOYER para todos los seed users
INSERT INTO public.user_roles (user_id, role_id)
SELECT u.id, r.id
FROM public.users u
JOIN tmp_seed_users s ON s.email = u.email
JOIN public.roles r ON r.code IN ('TALENT', 'EMPLOYER')
ON CONFLICT (user_id, role_id) DO NOTHING;

CREATE TEMP TABLE tmp_seed_user_ids ON COMMIT DROP AS
SELECT u.id AS user_id, u.email, s.is_base, s.stage_name
FROM public.users u
JOIN tmp_seed_users s ON s.email = u.email;

-- Employer personas (3): base + 2 upgrades sobre usuarios talent existentes
CREATE TEMP TABLE tmp_employer_personas (
  email text PRIMARY KEY,
  company_type_code text NOT NULL,
  company_name text NOT NULL,
  tax_number text NOT NULL,
  address text NOT NULL,
  website_url text NOT NULL,
  about text NOT NULL
) ON COMMIT DROP;

INSERT INTO tmp_employer_personas (email, company_type_code, company_name, tax_number, address, website_url, about) VALUES
('asd@asd.com',   'sitemetadata.company_type.company',       'ASD Studios',               'ASD-0001', 'Buenos Aires, AR', 'https://autocasting.app',        'Productora demo para QA de castings y aplicaciones.'),
('asd10@asd.com', 'sitemetadata.company_type.talent_agency', 'Agencia Vértice Talentos',   'AVT-0010', 'Rosario, AR',       'https://verticetalentos.com.ar', 'Agencia de representación de talento para publicidad, cine y streaming.'),
('asd20@asd.com', 'sitemetadata.company_type.producer',      'Sur Content Producciones',   'SCP-0020', 'Córdoba, AR',       'https://surcontent.com.ar',      'Productora audiovisual independiente especializada en documentales y ficción.');

-- Los employers "upgrade" (talents que además tienen empresa y castings) completaron también el
-- onboarding de employer; sin esto quedan NOT_STARTED y no aparecen como employers en Admin.
UPDATE public.users u
SET employer_onboarding_status = 'COMPLETED'
FROM tmp_employer_personas ep
WHERE u.email = ep.email
  AND u.employer_onboarding_status <> 'COMPLETED';

-- ------------------------------------------------------------
-- 1.5) Aceptaciones legales seed (current TERMS + PRIVACY, locale es)
-- ------------------------------------------------------------

CREATE TEMP TABLE tmp_current_legal_docs ON COMMIT DROP AS
SELECT d.id, d.type, d.content_hash
FROM (
  SELECT
    ld.id,
    ld.type,
    ld.content_hash,
    row_number() OVER (PARTITION BY ld.type ORDER BY ld.effective_at DESC, ld.created_at DESC) AS rn
  FROM public.legal_documents ld
  WHERE ld.deleted = false
    AND ld.status = 'PUBLISHED'
    AND ld.locale = 'es'
    AND ld.type IN ('TERMS', 'PRIVACY')
    AND ld.effective_at <= NOW()
) d
WHERE d.rn = 1;

IF (SELECT COUNT(*) FROM tmp_current_legal_docs) <> 2 THEN
  RAISE EXCEPTION 'Faltan documentos legales actuales (TERMS/PRIVACY, locale=es). Ejecutá Flyway release legal antes del seed.';
END IF;

DELETE FROM public.legal_acceptances la
USING public.legal_documents ld, tmp_seed_user_ids su
WHERE la.legal_document_id = ld.id
  AND la.user_id = su.user_id
  AND ld.type IN ('TERMS', 'PRIVACY');

INSERT INTO public.legal_acceptances (
  id, user_id, legal_document_id, accepted_at, ip, user_agent, content_hash,
  created_at, created_by, modified_at, modified_by, deleted
)
SELECT
  gen_random_uuid(),
  su.user_id,
  d.id,
  NOW() - interval '5 minutes',
  '127.0.0.1',
  'SEED_DEMO_30_USERS_3_EMPLOYERS',
  d.content_hash,
  NOW(), 'SEED_DEMO', NOW(), 'SEED_DEMO', false
FROM tmp_seed_user_ids su
CROSS JOIN tmp_current_legal_docs d;

-- ------------------------------------------------------------
-- 2) Profiles Talent + Employer y datos mínimos onboarding
-- ------------------------------------------------------------

-- Talent profile
INSERT INTO public.talent_profile (
  id, created_at, created_by, deleted, modified_at, modified_by,
  default_slug, premium_slug, plan_id, user_id
)
SELECT
  gen_random_uuid(), NOW(), 'SEED_DEMO', false, NOW(), 'SEED_DEMO',
  'AC-' || substr(replace(t.user_id::text, '-', ''), 1, 12),
  NULL,
  p.id,
  t.user_id
FROM tmp_seed_user_ids t
JOIN public."plans" p ON p.code = 'FREE'
LEFT JOIN public.talent_profile tp ON tp.user_id = t.user_id
WHERE tp.id IS NULL;

-- Employer profile
INSERT INTO public.employer_profile (
  id, created_at, created_by, deleted, modified_at, modified_by,
  default_slug, premium_slug, plan_id, user_id
)
SELECT
  gen_random_uuid(), NOW(), 'SEED_DEMO', false, NOW(), 'SEED_DEMO',
  'AC-' || substr(replace(t.user_id::text, '-', ''), 1, 12) || '-E',
  NULL,
  p.id,
  t.user_id
FROM tmp_seed_user_ids t
JOIN public."plans" p ON p.code = 'FREE'
LEFT JOIN public.employer_profile ep ON ep.user_id = t.user_id
WHERE ep.id IS NULL;

-- Gender pool (6 valores)
CREATE TEMP TABLE tmp_gender_pool (
  idx int PRIMARY KEY,
  string_code text NOT NULL
) ON COMMIT DROP;

INSERT INTO tmp_gender_pool (idx, string_code) VALUES
  (1, 'sitemetadata.gender.male'),
  (2, 'sitemetadata.gender.female'),
  (3, 'sitemetadata.gender.male_trans'),
  (4, 'sitemetadata.gender.female_trans'),
  (5, 'sitemetadata.gender.non_binary'),
  (6, 'sitemetadata.gender.indistinct');

-- Talent basic info (gender + birth_date con variedad determinística)
INSERT INTO public.talent_basic_info (
  id, created_at, created_by, deleted, modified_at, modified_by,
  stage_name, gender_id, birth_date, talent_profile_id
)
SELECT
  gen_random_uuid(), NOW(), 'SEED_DEMO', false, NOW(), 'SEED_DEMO',
  t.stage_name,
  go.id,
  make_date(
    (EXTRACT(YEAR FROM NOW())::int - 18 - (abs(hashtext(t.email || ':birth_year')) % 42)),
    (1 + (abs(hashtext(t.email || ':birth_month')) % 12)),
    (1 + (abs(hashtext(t.email || ':birth_day')) % 28))
  ),
  tp.id
FROM tmp_seed_user_ids t
JOIN public.talent_profile tp ON tp.user_id = t.user_id
LEFT JOIN public.talent_basic_info tbi ON tbi.talent_profile_id = tp.id
JOIN tmp_gender_pool gp ON gp.idx = ((abs(hashtext(t.email || ':gender')) % 6) + 1)
JOIN public.gender_option go ON go.string_code = gp.string_code
WHERE tbi.id IS NULL;

UPDATE public.talent_basic_info tbi
SET stage_name = t.stage_name,
    gender_id = go.id,
    birth_date = make_date(
      (EXTRACT(YEAR FROM NOW())::int - 18 - (abs(hashtext(t.email || ':birth_year')) % 42)),
      (1 + (abs(hashtext(t.email || ':birth_month')) % 12)),
      (1 + (abs(hashtext(t.email || ':birth_day')) % 28))
    ),
    modified_at = NOW(),
    modified_by = 'SEED_DEMO'
FROM public.talent_profile tp
JOIN tmp_seed_user_ids t ON t.user_id = tp.user_id
JOIN tmp_gender_pool gp ON gp.idx = ((abs(hashtext(t.email || ':gender')) % 6) + 1)
JOIN public.gender_option go ON go.string_code = gp.string_code
WHERE tbi.talent_profile_id = tp.id;

-- Talent contact
INSERT INTO public.talent_contact (
  id, created_at, created_by, deleted, modified_at, modified_by,
  email, phone_number, talent_profile_id
)
SELECT
  gen_random_uuid(), NOW(), 'SEED_DEMO', false, NOW(), 'SEED_DEMO',
  t.email,
  '+549110000' || LPAD((row_number() OVER (ORDER BY t.email))::text, 4, '0'),
  tp.id
FROM tmp_seed_user_ids t
JOIN public.talent_profile tp ON tp.user_id = t.user_id
LEFT JOIN public.talent_contact tc ON tc.talent_profile_id = tp.id
WHERE tc.id IS NULL;

UPDATE public.talent_contact tc
SET email = t.email,
    modified_at = NOW(),
    modified_by = 'SEED_DEMO'
FROM public.talent_profile tp
JOIN tmp_seed_user_ids t ON t.user_id = tp.user_id
WHERE tc.talent_profile_id = tp.id;

-- Talent media (catálogo/aplicaciones: headshot + full body) -- SIN CAMBIOS respecto al pool original
CREATE TEMP TABLE tmp_headshot_pool (
  idx int PRIMARY KEY,
  url text NOT NULL
) ON COMMIT DROP;

INSERT INTO tmp_headshot_pool (idx, url) VALUES
  (1,  'https://images.pexels.com/photos/30120612/pexels-photo-30120612.jpeg?cs=srgb&dl=pexels-hao-peng-2148478861-30120612.jpg&fm=jpg'),
  (2,  'https://images.pexels.com/photos/16958117/pexels-photo-16958117.jpeg?cs=srgb&dl=pexels-luiz-woellner-fotografia-557028708-16958117.jpg&fm=jpg'),
  (3,  'https://images.pexels.com/photos/13259277/pexels-photo-13259277.jpeg?cs=srgb&dl=pexels-connorscottmcmanus-13259277.jpg&fm=jpg'),
  (4,  'https://images.pexels.com/photos/8870738/pexels-photo-8870738.jpeg?cs=srgb&dl=pexels-vikkirillova-8870738.jpg&fm=jpg'),
  (5,  'https://images.pexels.com/photos/5311135/pexels-photo-5311135.jpeg?cs=srgb&dl=pexels-juan-vargas-1955119-5311135.jpg&fm=jpg'),
  (6,  'https://images.pexels.com/photos/32721688/pexels-photo-32721688.jpeg?cs=srgb&dl=pexels-shootsaga-32721688.jpg&fm=jpg'),
  (7,  'https://images.pexels.com/photos/30930814/pexels-photo-30930814.jpeg?cs=srgb&dl=pexels-darkshadephotos-30930814.jpg&fm=jpg'),
  (8,  'https://images.pexels.com/photos/4869348/pexels-photo-4869348.jpeg?cs=srgb&dl=pexels-skyler-ewing-266953-4869348.jpg&fm=jpg'),
  (9,  'https://images.pexels.com/photos/22867971/pexels-photo-22867971.jpeg?cs=srgb&dl=pexels-shahinkhalaji-22867971.jpg&fm=jpg'),
  (10, 'https://images.pexels.com/photos/17247995/pexels-photo-17247995.jpeg?cs=srgb&dl=pexels-46792860-17247995.jpg&fm=jpg'),
  (11, 'https://images.pexels.com/photos/3534962/pexels-photo-3534962.jpeg?cs=srgb&dl=pexels-tubarones-3534962.jpg&fm=jpg'),
  (12, 'https://images.pexels.com/photos/3953843/pexels-photo-3953843.jpeg?cs=srgb&dl=pexels-itfeelslikefilm-3953843.jpg&fm=jpg'),
  (13, 'https://images.pexels.com/photos/14589344/pexels-photo-14589344.jpeg?cs=srgb&dl=pexels-amirsaeiddehghan-14589344.jpg&fm=jpg'),
  (14, 'https://images.pexels.com/photos/5608917/pexels-photo-5608917.jpeg?cs=srgb&dl=pexels-aviz-5608917.jpg&fm=jpg'),
  (15, 'https://images.pexels.com/photos/37148308/pexels-photo-37148308.jpeg?cs=srgb&dl=pexels-vincent-santamaria-194760512-37148308.jpg&fm=jpg'),
  (16, 'https://images.pexels.com/photos/7200637/pexels-photo-7200637.jpeg?cs=srgb&dl=pexels-cottonbro-7200637.jpg&fm=jpg'),
  (17, 'https://images.pexels.com/photos/18466015/pexels-photo-18466015.jpeg?cs=srgb&dl=pexels-oluseyi-18466015.jpg&fm=jpg'),
  (18, 'https://images.pexels.com/photos/36200745/pexels-photo-36200745.jpeg?cs=srgb&dl=pexels-y-glmmes-2147904764-36200745.jpg&fm=jpg'),
  (19, 'https://images.pexels.com/photos/5131547/pexels-photo-5131547.jpeg?cs=srgb&dl=pexels-harrisonhaines-5131547.jpg&fm=jpg'),
  (20, 'https://images.pexels.com/photos/33220961/pexels-photo-33220961.jpeg?cs=srgb&dl=pexels-quachtungduong-33220961.jpg&fm=jpg'),
  (21, 'https://images.pexels.com/photos/11091224/pexels-photo-11091224.jpeg?cs=srgb&dl=pexels-rupinder-singh-2744173-11091224.jpg&fm=jpg'),
  (22, 'https://images.pexels.com/photos/10453027/pexels-photo-10453027.jpeg?cs=srgb&dl=pexels-ron-lach-10453027.jpg&fm=jpg'),
  (23, 'https://images.pexels.com/photos/31972438/pexels-photo-31972438.jpeg?cs=srgb&dl=pexels-mayaramombellifotografias-31972438.jpg&fm=jpg'),
  (24, 'https://images.pexels.com/photos/30004323/pexels-photo-30004323.jpeg?cs=srgb&dl=pexels-prolificpeople-30004323.jpg&fm=jpg'),
  (25, 'https://images.pexels.com/photos/30004315/pexels-photo-30004315.jpeg?cs=srgb&dl=pexels-prolificpeople-30004315.jpg&fm=jpg'),
  (26, 'https://images.pexels.com/photos/30004325/pexels-photo-30004325.jpeg?cs=srgb&dl=pexels-prolificpeople-30004325.jpg&fm=jpg'),
  (27, 'https://images.pexels.com/photos/37148339/pexels-photo-37148339.jpeg?cs=srgb&dl=pexels-vincent-santamaria-194760512-37148339.jpg&fm=jpg'),
  (28, 'https://images.pexels.com/photos/10919461/pexels-photo-10919461.jpeg?cs=srgb&dl=pexels-mengmedia-10919461.jpg&fm=jpg'),
  (29, 'https://images.pexels.com/photos/32721690/pexels-photo-32721690.jpeg?cs=srgb&dl=pexels-shootsaga-32721690.jpg&fm=jpg'),
  (30, 'https://images.pexels.com/photos/30258585/pexels-photo-30258585.jpeg?cs=srgb&dl=pexels-adara-cox-2148751755-30258585.jpg&fm=jpg'),
  (31, 'https://images.pexels.com/photos/30468636/pexels-photo-30468636.jpeg?cs=srgb&dl=pexels-augustocarneirojr-30468636.jpg&fm=jpg'),
  (32, 'https://images.pexels.com/photos/29852895/pexels-photo-29852895.jpeg?cs=srgb&dl=pexels-ifeyinkastudios-29852895.jpg&fm=jpg'),
  (33, 'https://images.pexels.com/photos/30496625/pexels-photo-30496625.jpeg?cs=srgb&dl=pexels-kingcyrusstudios-30496625.jpg&fm=jpg'),
  (34, 'https://images.pexels.com/photos/29852852/pexels-photo-29852852.jpeg?cs=srgb&dl=pexels-ifeyinkastudios-29852852.jpg&fm=jpg'),
  (35, 'https://images.pexels.com/photos/35129364/pexels-photo-35129364.jpeg?cs=srgb&dl=pexels-moh-dikko-photography-2151327861-35129364.jpg&fm=jpg'),
  (36, 'https://images.pexels.com/photos/31880922/pexels-photo-31880922.jpeg?cs=srgb&dl=pexels-wasinpirom-31880922.jpg&fm=jpg'),
  (37, 'https://images.pexels.com/photos/26872232/pexels-photo-26872232.jpeg?cs=srgb&dl=pexels-luis-angel-alejos-espinoza-538962425-26872232.jpg&fm=jpg'),
  (38, 'https://images.pexels.com/photos/18032391/pexels-photo-18032391.jpeg?cs=srgb&dl=pexels-salvador-olague-682304070-18032391.jpg&fm=jpg'),
  (39, 'https://images.pexels.com/photos/31869537/pexels-photo-31869537.jpeg?cs=srgb&dl=pexels-finn-gruber-2147533269-31869537.jpg&fm=jpg'),
  (40, 'https://images.pexels.com/photos/11302135/pexels-photo-11302135.jpeg?cs=srgb&dl=pexels-jayb-11302135.jpg&fm=jpg'),
  (41, 'https://images.pexels.com/photos/33202132/pexels-photo-33202132.jpeg?cs=srgb&dl=pexels-gabriela-brasiliano-515209300-33202132.jpg&fm=jpg'),
  (42, 'https://images.pexels.com/photos/12311581/pexels-photo-12311581.jpeg?cs=srgb&dl=pexels-josepheulo-nyc-12311581.jpg&fm=jpg'),
  (43, 'https://images.pexels.com/photos/11000156/pexels-photo-11000156.jpeg?cs=srgb&dl=pexels-vincent-b-170981268-11000156.jpg&fm=jpg'),
  (44, 'https://images.pexels.com/photos/5906433/pexels-photo-5906433.jpeg?cs=srgb&dl=pexels-luisbecerrafotografo-5906433.jpg&fm=jpg'),
  (45, 'https://images.pexels.com/photos/4183527/pexels-photo-4183527.jpeg?cs=srgb&dl=pexels-docta-ulimwengu-2601920-4183527.jpg&fm=jpg'),
  (46, 'https://images.pexels.com/photos/26728099/pexels-photo-26728099.jpeg?cs=srgb&dl=pexels-hanuman-photo-studio-564865561-26728099.jpg&fm=jpg'),
  (47, 'https://images.pexels.com/photos/14585727/pexels-photo-14585727.jpeg?cs=srgb&dl=pexels-amirsaeiddehghan-14585727.jpg&fm=jpg'),
  (48, 'https://images.pexels.com/photos/15780889/pexels-photo-15780889.jpeg?cs=srgb&dl=pexels-joelsantosfotografias-15780889.jpg&fm=jpg'),
  (49, 'https://images.pexels.com/photos/12616225/pexels-photo-12616225.jpeg?cs=srgb&dl=pexels-fabricio-moraes-cunha-259139555-12616225.jpg&fm=jpg'),
  (50, 'https://images.pexels.com/photos/13331367/pexels-photo-13331367.jpeg?cs=srgb&dl=pexels-marcos-felipe-177641462-13331367.jpg&fm=jpg'),
  (51, 'https://images.pexels.com/photos/10417390/pexels-photo-10417390.jpeg?cs=srgb&dl=pexels-jordan-bergendahl-2628960-10417390.jpg&fm=jpg'),
  (52, 'https://images.pexels.com/photos/32844866/pexels-photo-32844866.jpeg?cs=srgb&dl=pexels-kooldark-32844866.jpg&fm=jpg'),
  (53, 'https://images.pexels.com/photos/26834972/pexels-photo-26834972.jpeg?cs=srgb&dl=pexels-bhandari-law-and-partners-1470175070-26834972.jpg&fm=jpg'),
  (54, 'https://images.pexels.com/photos/8872492/pexels-photo-8872492.jpeg?cs=srgb&dl=pexels-mikhail-nilov-8872492.jpg&fm=jpg'),
  (55, 'https://images.pexels.com/photos/36733301/pexels-photo-36733301.jpeg?cs=srgb&dl=pexels-silverkblack-36733301.jpg&fm=jpg'),
  (56, 'https://images.pexels.com/photos/33539340/pexels-photo-33539340.jpeg?cs=srgb&dl=pexels-lucretius-mooka-2554524-33539340.jpg&fm=jpg'),
  (57, 'https://images.pexels.com/photos/29811345/pexels-photo-29811345.jpeg?cs=srgb&dl=pexels-kevinshrmasc-29811345.jpg&fm=jpg'),
  (58, 'https://images.pexels.com/photos/13111213/pexels-photo-13111213.jpeg?cs=srgb&dl=pexels-sandro-tavares-260503371-13111213.jpg&fm=jpg'),
  (59, 'https://images.pexels.com/photos/29995688/pexels-photo-29995688.jpeg?cs=srgb&dl=pexels-kooldark-29995688.jpg&fm=jpg'),
  (60, 'https://images.pexels.com/photos/1520760/pexels-photo-1520760.jpeg?cs=srgb&dl=pexels-doquyen-1520760.jpg&fm=jpg'),
  (61, 'https://images.pexels.com/photos/30386124/pexels-photo-30386124.jpeg?cs=srgb&dl=pexels-boko-shots-812604874-30386124.jpg&fm=jpg'),
  (62, 'https://images.pexels.com/photos/30975982/pexels-photo-30975982.jpeg?cs=srgb&dl=pexels-hao-peng-2148478861-30975982.jpg&fm=jpg'),
  (63, 'https://images.pexels.com/photos/1181686/pexels-photo-1181686.jpeg?cs=srgb&dl=pexels-divinetechygirl-1181686.jpg&fm=jpg'),
  (64, 'https://images.pexels.com/photos/1188971/pexels-photo-1188971.jpeg?cs=srgb&dl=pexels-krivitskiy-1188971.jpg&fm=jpg'),
  (65, 'https://images.pexels.com/photos/34461415/pexels-photo-34461415.jpeg?cs=srgb&dl=pexels-2mephoto-34461415.jpg&fm=jpg');

CREATE TEMP TABLE tmp_seed_profession_pool (
  idx int PRIMARY KEY,
  string_code text NOT NULL
) ON COMMIT DROP;

INSERT INTO tmp_seed_profession_pool (idx, string_code) VALUES
  (1, 'sitemetadata.profession.actor'),
  (2, 'sitemetadata.profession.dancer'),
  (3, 'sitemetadata.profession.singer'),
  (4, 'sitemetadata.profession.influencer'),
  (5, 'sitemetadata.profession.model'),
  (6, 'sitemetadata.profession.musician'),
  (7, 'sitemetadata.profession.standup'),
  (8, 'sitemetadata.profession.voice_talent');

-- Skill pool ampliado: las 49 skills elegibles del catálogo (excluye spanish_pe/spanish_ve, soft-deleted)
CREATE TEMP TABLE tmp_seed_skill_pool (
  idx int PRIMARY KEY,
  string_code text NOT NULL,
  category_string_code text NOT NULL
) ON COMMIT DROP;

INSERT INTO tmp_seed_skill_pool (idx, string_code, category_string_code) VALUES
  -- sport (13)
  (1,  'sitemetadata.skill.athletics', 'sitemetadata.category.sport'),
  (2,  'sitemetadata.skill.basketball', 'sitemetadata.category.sport'),
  (3,  'sitemetadata.skill.boxing', 'sitemetadata.category.sport'),
  (4,  'sitemetadata.skill.cycling', 'sitemetadata.category.sport'),
  (5,  'sitemetadata.skill.football', 'sitemetadata.category.sport'),
  (6,  'sitemetadata.skill.gymnastics', 'sitemetadata.category.sport'),
  (7,  'sitemetadata.skill.handball', 'sitemetadata.category.sport'),
  (8,  'sitemetadata.skill.hockey', 'sitemetadata.category.sport'),
  (9,  'sitemetadata.skill.swimming', 'sitemetadata.category.sport'),
  (10, 'sitemetadata.skill.padel', 'sitemetadata.category.sport'),
  (11, 'sitemetadata.skill.rugby', 'sitemetadata.category.sport'),
  (12, 'sitemetadata.skill.tennis', 'sitemetadata.category.sport'),
  (13, 'sitemetadata.skill.volleyball', 'sitemetadata.category.sport'),
  -- physical (19)
  (14, 'sitemetadata.skill.acrobatics', 'sitemetadata.category.physical'),
  (15, 'sitemetadata.skill.aerial_acrobatics', 'sitemetadata.category.physical'),
  (16, 'sitemetadata.skill.martial_arts', 'sitemetadata.category.physical'),
  (17, 'sitemetadata.skill.capoeira', 'sitemetadata.category.physical'),
  (18, 'sitemetadata.skill.stage_combat', 'sitemetadata.category.physical'),
  (19, 'sitemetadata.skill.contortion', 'sitemetadata.category.physical'),
  (20, 'sitemetadata.skill.tightrope_slackline', 'sitemetadata.category.physical'),
  (21, 'sitemetadata.skill.horseback_riding', 'sitemetadata.category.physical'),
  (22, 'sitemetadata.skill.climbing', 'sitemetadata.category.physical'),
  (23, 'sitemetadata.skill.stage_fencing', 'sitemetadata.category.physical'),
  (24, 'sitemetadata.skill.juggling', 'sitemetadata.category.physical'),
  (25, 'sitemetadata.skill.pantomime', 'sitemetadata.category.physical'),
  (26, 'sitemetadata.skill.physical_theater', 'sitemetadata.category.physical'),
  (27, 'sitemetadata.skill.parkour', 'sitemetadata.category.physical'),
  (28, 'sitemetadata.skill.skating', 'sitemetadata.category.physical'),
  (29, 'sitemetadata.skill.stunts', 'sitemetadata.category.physical'),
  (30, 'sitemetadata.skill.aerial_skills', 'sitemetadata.category.physical'),
  (31, 'sitemetadata.skill.harness_wirework', 'sitemetadata.category.physical'),
  (32, 'sitemetadata.skill.stilts', 'sitemetadata.category.physical'),
  -- language (8)
  (33, 'sitemetadata.skill.german', 'sitemetadata.category.language'),
  (34, 'sitemetadata.skill.chinese_mandarin', 'sitemetadata.category.language'),
  (35, 'sitemetadata.skill.spanish_arg', 'sitemetadata.category.language'),
  (36, 'sitemetadata.skill.french', 'sitemetadata.category.language'),
  (37, 'sitemetadata.skill.english', 'sitemetadata.category.language'),
  (38, 'sitemetadata.skill.italian', 'sitemetadata.category.language'),
  (39, 'sitemetadata.skill.portuguese_br', 'sitemetadata.category.language'),
  (40, 'sitemetadata.skill.russian', 'sitemetadata.category.language'),
  -- accent (9, incluye spanish_arg duplicado con distinta category_string_code)
  (41, 'sitemetadata.skill.spanish_arg', 'sitemetadata.category.accent'),
  (42, 'sitemetadata.skill.spanish_es', 'sitemetadata.category.accent'),
  (43, 'sitemetadata.skill.spanish_neutral', 'sitemetadata.category.accent'),
  (44, 'sitemetadata.skill.spanish_co', 'sitemetadata.category.accent'),
  (45, 'sitemetadata.skill.spanish_ch', 'sitemetadata.category.accent'),
  (46, 'sitemetadata.skill.spanish_mx', 'sitemetadata.category.accent'),
  (47, 'sitemetadata.skill.english_us', 'sitemetadata.category.accent'),
  (48, 'sitemetadata.skill.english_uk', 'sitemetadata.category.accent');

INSERT INTO public.talent_media (
  id, created_at, created_by, deleted, modified_at, modified_by,
  full_body_image_url, headshot_image_url, introduction_video_url, show_reel_video_url, talent_profile_id
)
SELECT
  gen_random_uuid(), NOW(), 'SEED_DEMO', false, NOW(), 'SEED_DEMO',
  split_part(fbp.url, '?', 1) || '?auto=compress&cs=tinysrgb&fit=max&w=900&h=1400&dpr=1',
  split_part(hp.url, '?', 1) || '?auto=compress&cs=tinysrgb&fit=crop&w=480&h=640&dpr=1',
  NULL,
  NULL,
  m.talent_profile_id
FROM (
  SELECT
    tp.id AS talent_profile_id,
    ((abs(hashtext(t.email || ':headshot')) % 65) + 1) AS headshot_idx,
    ((abs(hashtext(t.email || ':fullbody')) % 65) + 1) AS full_body_idx
  FROM public.talent_profile tp
  JOIN tmp_seed_user_ids t ON t.user_id = tp.user_id
) m
JOIN tmp_headshot_pool hp ON hp.idx = m.headshot_idx
JOIN tmp_headshot_pool fbp ON fbp.idx = m.full_body_idx
LEFT JOIN public.talent_media tm ON tm.talent_profile_id = m.talent_profile_id
WHERE tm.id IS NULL;

UPDATE public.talent_media tm
SET headshot_image_url = split_part(hp.url, '?', 1) || '?auto=compress&cs=tinysrgb&fit=crop&w=480&h=640&dpr=1',
    full_body_image_url = split_part(fbp.url, '?', 1) || '?auto=compress&cs=tinysrgb&fit=max&w=900&h=1400&dpr=1',
    modified_at = NOW(),
    modified_by = 'SEED_DEMO'
FROM (
  SELECT
    tp.id AS talent_profile_id,
    ((abs(hashtext(t.email || ':headshot')) % 65) + 1) AS headshot_idx,
    ((abs(hashtext(t.email || ':fullbody')) % 65) + 1) AS full_body_idx
  FROM public.talent_profile tp
  JOIN tmp_seed_user_ids t ON t.user_id = tp.user_id
) m
JOIN tmp_headshot_pool hp ON hp.idx = m.headshot_idx
JOIN tmp_headshot_pool fbp ON fbp.idx = m.full_body_idx
WHERE tm.talent_profile_id = m.talent_profile_id;

-- Talents NO visibles en catálogo: se les quitan las fotos obligatorias (headshot y/o full body).
-- talent_onboarding_status NULL = se mantiene el COMPLETED del upsert de usuarios.
CREATE TEMP TABLE tmp_not_visible_talents (
  email text PRIMARY KEY,
  keep_headshot boolean NOT NULL,
  keep_full_body boolean NOT NULL,
  talent_onboarding_status text
) ON COMMIT DROP;

INSERT INTO tmp_not_visible_talents (email, keep_headshot, keep_full_body, talent_onboarding_status) VALUES
  ('asd25@asd.com', false, false, 'NOT_STARTED'),
  ('asd26@asd.com', false, false, 'IN_PROGRESS'),
  ('asd27@asd.com', false, false, 'IN_PROGRESS'),
  ('asd28@asd.com', true,  false, NULL),
  ('asd29@asd.com', false, true,  NULL);

UPDATE public.talent_media tm
SET headshot_image_url = CASE WHEN nv.keep_headshot THEN tm.headshot_image_url ELSE NULL END,
    full_body_image_url = CASE WHEN nv.keep_full_body THEN tm.full_body_image_url ELSE NULL END,
    modified_at = NOW(),
    modified_by = 'SEED_DEMO'
FROM public.talent_profile tp
JOIN public.users u ON u.id = tp.user_id
JOIN tmp_not_visible_talents nv ON nv.email = u.email
WHERE tm.talent_profile_id = tp.id;

UPDATE public.users u
SET talent_onboarding_status = nv.talent_onboarding_status
FROM tmp_not_visible_talents nv
WHERE u.email = nv.email
  AND nv.talent_onboarding_status IS NOT NULL;

-- asd25: employer puro (nunca empezó el onboarding de talent)
UPDATE public.users
SET active_mode = 'EMPLOYER',
    employer_onboarding_status = 'IN_PROGRESS'
WHERE email = 'asd25@asd.com';

-- ------------------------------------------------------------
-- 2.5) Personas para emails masivos de Admin: envíos previos, baja y suspensión
-- ------------------------------------------------------------

-- Estado limpio en cada corrida (el upsert de usuarios no toca estas columnas)
UPDATE public.users u
SET suspended = false,
    email_unsubscribe_token = NULL,
    marketing_emails_unsubscribed_at = NULL
FROM tmp_seed_user_ids t
WHERE u.id = t.user_id;

DELETE FROM public.email_deliveries ed
USING tmp_seed_user_ids t
WHERE ed.user_id = t.user_id;

CREATE TEMP TABLE tmp_email_personas (
  email text PRIMARY KEY,
  welcome_sent_days_ago int,
  has_unsubscribe_token boolean NOT NULL,
  unsubscribed boolean NOT NULL,
  suspended boolean NOT NULL
) ON COMMIT DROP;

INSERT INTO tmp_email_personas (email, welcome_sent_days_ago, has_unsubscribe_token, unsubscribed, suspended) VALUES
  ('asd21@asd.com', 3,    true,  false, false),
  ('asd22@asd.com', 25,   true,  false, false),
  ('asd23@asd.com', 40,   true,  true,  false),
  ('asd24@asd.com', NULL, false, false, true),
  ('asd26@asd.com', 5,    false, false, false),
  ('asd10@asd.com', 15,   false, false, false),
  ('asd30@asd.com', NULL, false, true,  false);

INSERT INTO public.email_deliveries (
  id, user_id, email_type, sent_at, created_at, created_by, modified_at, modified_by, deleted
)
SELECT
  gen_random_uuid(),
  u.id,
  'TALENT_WELCOME',
  NOW() - make_interval(days => ep.welcome_sent_days_ago),
  NOW(), 'SEED_DEMO', NOW(), 'SEED_DEMO', false
FROM tmp_email_personas ep
JOIN public.users u ON u.email = ep.email
WHERE ep.welcome_sent_days_ago IS NOT NULL;

UPDATE public.users u
SET email_unsubscribe_token = CASE WHEN ep.has_unsubscribe_token THEN 'seed-unsub-' || split_part(ep.email, '@', 1) END,
    marketing_emails_unsubscribed_at = CASE WHEN ep.unsubscribed THEN NOW() - interval '2 days' END,
    suspended = ep.suspended
FROM tmp_email_personas ep
WHERE u.email = ep.email;

-- Ethnicity / hair_color / eye_color / diet pools
CREATE TEMP TABLE tmp_ethnicity_pool (
  idx int PRIMARY KEY,
  string_code text NOT NULL
) ON COMMIT DROP;

INSERT INTO tmp_ethnicity_pool (idx, string_code) VALUES
  (1, 'sitemetadata.ethnicity.afro_descendant'),
  (2, 'sitemetadata.ethnicity.asian'),
  (3, 'sitemetadata.ethnicity.white_caucasian'),
  (4, 'sitemetadata.ethnicity.indigenous_native'),
  (5, 'sitemetadata.ethnicity.latino_hispanic'),
  (6, 'sitemetadata.ethnicity.middle_east_north_africa'),
  (7, 'sitemetadata.ethnicity.mixed'),
  (8, 'sitemetadata.ethnicity.prefer_not_to_say');

CREATE TEMP TABLE tmp_hair_color_pool (
  idx int PRIMARY KEY,
  string_code text NOT NULL,
  category_string_code text NOT NULL
) ON COMMIT DROP;

INSERT INTO tmp_hair_color_pool (idx, string_code, category_string_code) VALUES
  (1, 'sitemetadata.color.black', 'sitemetadata.category.hair_color'),
  (2, 'sitemetadata.color.dark_brown', 'sitemetadata.category.hair_color'),
  (3, 'sitemetadata.color.light_brown', 'sitemetadata.category.hair_color'),
  (4, 'sitemetadata.color.brown', 'sitemetadata.category.hair_color'),
  (5, 'sitemetadata.color.blonde', 'sitemetadata.category.hair_color'),
  (6, 'sitemetadata.color.dark_blonde', 'sitemetadata.category.hair_color'),
  (7, 'sitemetadata.color.light_blonde', 'sitemetadata.category.hair_color'),
  (8, 'sitemetadata.color.red', 'sitemetadata.category.hair_color'),
  (9, 'sitemetadata.color.gray', 'sitemetadata.category.hair_color'),
  (10, 'sitemetadata.color.white', 'sitemetadata.category.hair_color'),
  (11, 'sitemetadata.color.no_hair', 'sitemetadata.category.hair_color');

CREATE TEMP TABLE tmp_eye_color_pool (
  idx int PRIMARY KEY,
  string_code text NOT NULL,
  category_string_code text NOT NULL
) ON COMMIT DROP;

INSERT INTO tmp_eye_color_pool (idx, string_code, category_string_code) VALUES
  (1, 'sitemetadata.color.amber', 'sitemetadata.category.eye_color'),
  (2, 'sitemetadata.color.hazel', 'sitemetadata.category.eye_color'),
  (3, 'sitemetadata.color.blue', 'sitemetadata.category.eye_color'),
  (4, 'sitemetadata.color.light_blue', 'sitemetadata.category.eye_color'),
  (5, 'sitemetadata.color.gray', 'sitemetadata.category.eye_color'),
  (6, 'sitemetadata.color.brown', 'sitemetadata.category.eye_color'),
  (7, 'sitemetadata.color.black', 'sitemetadata.category.eye_color'),
  (8, 'sitemetadata.color.green', 'sitemetadata.category.eye_color'),
  (9, 'sitemetadata.color.heterochromia', 'sitemetadata.category.eye_color');

CREATE TEMP TABLE tmp_diet_pool (
  idx int PRIMARY KEY,
  string_code text NOT NULL
) ON COMMIT DROP;

INSERT INTO tmp_diet_pool (idx, string_code) VALUES
  (1, 'sitemetadata.diet.omnivore'),
  (2, 'sitemetadata.diet.flexitarian'),
  (3, 'sitemetadata.diet.vegetarian'),
  (4, 'sitemetadata.diet.lacto_ovo_vegetarian'),
  (5, 'sitemetadata.diet.vegan'),
  (6, 'sitemetadata.diet.pescatarian'),
  (7, 'sitemetadata.diet.ketogenic'),
  (8, 'sitemetadata.diet.gluten_free'),
  (9, 'sitemetadata.diet.lactose_free'),
  (10, 'sitemetadata.diet.kosher'),
  (11, 'sitemetadata.diet.halal');

-- Talent characteristics: variedad completa (altura, peso, medidas, talles, etnia, color pelo/ojos, dieta, tattoo/passport/dl)
INSERT INTO public.talent_characteristics (
  id, created_at, created_by, deleted, modified_at, modified_by,
  height_cm, weight_kg, chest_cm, waist_cm, hip_cm,
  shirt_size, pant_size, dress_size, shoe_size,
  ethnicity_id, hair_color_id, eye_color_id, diet_option_id,
  tattoo, passport, driving_license, talent_profile_id
)
SELECT
  gen_random_uuid(), NOW(), 'SEED_DEMO', false, NOW(), 'SEED_DEMO',
  150 + (abs(hashtext(t.email || ':height')) % 51),
  48 + (abs(hashtext(t.email || ':weight')) % 63),
  (80 + (abs(hashtext(t.email || ':chest')) % 41))::text,
  (60 + (abs(hashtext(t.email || ':waist')) % 41))::text,
  (80 + (abs(hashtext(t.email || ':hip')) % 41))::text,
  (ARRAY['XS','S','M','L','XL','XXL'])[(abs(hashtext(t.email || ':shirt')) % 6) + 1],
  (ARRAY['36','38','40','42','44','46','48'])[(abs(hashtext(t.email || ':pant')) % 7) + 1],
  (ARRAY['34','36','38','40','42','44'])[(abs(hashtext(t.email || ':dress')) % 6) + 1],
  (ARRAY['35','36','37','38','39','40','41','42','43','44','45'])[(abs(hashtext(t.email || ':shoe')) % 11) + 1],
  eth.id,
  hc.id,
  ec.id,
  diet.id,
  ((abs(hashtext(t.email || ':tattoo')) % 100) < 35),
  ((abs(hashtext(t.email || ':passport')) % 100) < 55),
  ((abs(hashtext(t.email || ':driving_license')) % 100) < 60),
  tp.id
FROM public.talent_profile tp
JOIN tmp_seed_user_ids t ON t.user_id = tp.user_id
LEFT JOIN public.talent_characteristics tc ON tc.talent_profile_id = tp.id
JOIN tmp_ethnicity_pool eth_p ON eth_p.idx = ((abs(hashtext(t.email || ':ethnicity')) % 8) + 1)
JOIN public.ethnicity_option eth ON eth.string_code = eth_p.string_code
JOIN tmp_hair_color_pool hc_p ON hc_p.idx = ((abs(hashtext(t.email || ':hair')) % 11) + 1)
JOIN public.color_option hc ON hc.string_code = hc_p.string_code AND hc.category_string_code = hc_p.category_string_code
JOIN tmp_eye_color_pool ec_p ON ec_p.idx = ((abs(hashtext(t.email || ':eye')) % 9) + 1)
JOIN public.color_option ec ON ec.string_code = ec_p.string_code AND ec.category_string_code = ec_p.category_string_code
JOIN tmp_diet_pool diet_p ON diet_p.idx = ((abs(hashtext(t.email || ':diet')) % 11) + 1)
JOIN public.diet_option diet ON diet.string_code = diet_p.string_code
WHERE tc.id IS NULL;

UPDATE public.talent_characteristics tc
SET height_cm = 150 + (abs(hashtext(t.email || ':height')) % 51),
    weight_kg = 48 + (abs(hashtext(t.email || ':weight')) % 63),
    chest_cm = (80 + (abs(hashtext(t.email || ':chest')) % 41))::text,
    waist_cm = (60 + (abs(hashtext(t.email || ':waist')) % 41))::text,
    hip_cm = (80 + (abs(hashtext(t.email || ':hip')) % 41))::text,
    shirt_size = (ARRAY['XS','S','M','L','XL','XXL'])[(abs(hashtext(t.email || ':shirt')) % 6) + 1],
    pant_size = (ARRAY['36','38','40','42','44','46','48'])[(abs(hashtext(t.email || ':pant')) % 7) + 1],
    dress_size = (ARRAY['34','36','38','40','42','44'])[(abs(hashtext(t.email || ':dress')) % 6) + 1],
    shoe_size = (ARRAY['35','36','37','38','39','40','41','42','43','44','45'])[(abs(hashtext(t.email || ':shoe')) % 11) + 1],
    ethnicity_id = eth.id,
    hair_color_id = hc.id,
    eye_color_id = ec.id,
    diet_option_id = diet.id,
    tattoo = ((abs(hashtext(t.email || ':tattoo')) % 100) < 35),
    passport = ((abs(hashtext(t.email || ':passport')) % 100) < 55),
    driving_license = ((abs(hashtext(t.email || ':driving_license')) % 100) < 60),
    modified_at = NOW(),
    modified_by = 'SEED_DEMO'
FROM public.talent_profile tp
JOIN tmp_seed_user_ids t ON t.user_id = tp.user_id
JOIN tmp_ethnicity_pool eth_p ON eth_p.idx = ((abs(hashtext(t.email || ':ethnicity')) % 8) + 1)
JOIN public.ethnicity_option eth ON eth.string_code = eth_p.string_code
JOIN tmp_hair_color_pool hc_p ON hc_p.idx = ((abs(hashtext(t.email || ':hair')) % 11) + 1)
JOIN public.color_option hc ON hc.string_code = hc_p.string_code AND hc.category_string_code = hc_p.category_string_code
JOIN tmp_eye_color_pool ec_p ON ec_p.idx = ((abs(hashtext(t.email || ':eye')) % 9) + 1)
JOIN public.color_option ec ON ec.string_code = ec_p.string_code AND ec.category_string_code = ec_p.category_string_code
JOIN tmp_diet_pool diet_p ON diet_p.idx = ((abs(hashtext(t.email || ':diet')) % 11) + 1)
JOIN public.diet_option diet ON diet.string_code = diet_p.string_code
WHERE tc.talent_profile_id = tp.id;

-- Relation profession por talent
DELETE FROM public.talent_basic_info_profession tbip
USING public.talent_basic_info tbi
JOIN public.talent_profile tp ON tp.id = tbi.talent_profile_id
JOIN tmp_seed_user_ids t ON t.user_id = tp.user_id
WHERE tbip.talent_basic_info_id = tbi.id;

INSERT INTO public.talent_basic_info_profession (talent_basic_info_id, profession_id)
SELECT
  talent_professions.talent_basic_info_id,
  p.id
FROM (
  SELECT
    tbi.id AS talent_basic_info_id,
    profession_code
  FROM public.talent_basic_info tbi
  JOIN public.talent_profile tp ON tp.id = tbi.talent_profile_id
  JOIN tmp_seed_user_ids t ON t.user_id = tp.user_id
  CROSS JOIN LATERAL (
    SELECT profession_code
    FROM (
      SELECT spp1.string_code AS profession_code
      FROM tmp_seed_profession_pool spp1
      WHERE spp1.idx = ((abs(hashtext(t.email || ':profession:1')) % 8) + 1)

      UNION ALL

      SELECT spp2.string_code AS profession_code
      FROM tmp_seed_profession_pool spp2
      WHERE (abs(hashtext(t.email || ':profession:count')) % 100) < 45
        AND spp2.idx = ((abs(hashtext(t.email || ':profession:2')) % 8) + 1)
        AND spp2.string_code <> (
          SELECT spp_first.string_code
          FROM tmp_seed_profession_pool spp_first
          WHERE spp_first.idx = ((abs(hashtext(t.email || ':profession:1')) % 8) + 1)
        )
    ) chosen_professions
  ) talent_professions
) talent_professions
JOIN public.professions p ON p.string_code = talent_professions.profession_code
ON CONFLICT (talent_basic_info_id, profession_id) DO NOTHING;

-- Relation skill por talent (3 garantizadas + 2 con gate, pool ampliado a 48 skills)
DELETE FROM public.talent_skill ts
USING public.talent_profile tp
JOIN tmp_seed_user_ids t ON t.user_id = tp.user_id
WHERE ts.talent_profile_id = tp.id;

INSERT INTO public.talent_skill (talent_profile_id, skill_id)
SELECT DISTINCT
  talent_skills.talent_profile_id,
  s.id
FROM (
  SELECT
    tp.id AS talent_profile_id,
    skill_code
  FROM public.talent_profile tp
  JOIN tmp_seed_user_ids t ON t.user_id = tp.user_id
  CROSS JOIN LATERAL (
    SELECT DISTINCT skill_code
    FROM (
      SELECT ssp1.string_code AS skill_code
      FROM tmp_seed_skill_pool ssp1
      WHERE ssp1.idx = ((abs(hashtext(t.email || ':skill:1')) % 48) + 1)

      UNION ALL

      SELECT ssp2.string_code AS skill_code
      FROM tmp_seed_skill_pool ssp2
      WHERE ssp2.idx = ((abs(hashtext(t.email || ':skill:2')) % 48) + 1)

      UNION ALL

      SELECT ssp3.string_code AS skill_code
      FROM tmp_seed_skill_pool ssp3
      WHERE ssp3.idx = ((abs(hashtext(t.email || ':skill:3')) % 48) + 1)

      UNION ALL

      SELECT ssp4.string_code AS skill_code
      FROM tmp_seed_skill_pool ssp4
      WHERE (abs(hashtext(t.email || ':skill:count4')) % 100) < 40
        AND ssp4.idx = ((abs(hashtext(t.email || ':skill:4')) % 48) + 1)

      UNION ALL

      SELECT ssp5.string_code AS skill_code
      FROM tmp_seed_skill_pool ssp5
      WHERE (abs(hashtext(t.email || ':skill:count5')) % 100) < 25
        AND ssp5.idx = ((abs(hashtext(t.email || ':skill:5')) % 48) + 1)
    ) chosen_skills
  ) talent_skills
) talent_skills
JOIN public.skills s ON s.string_code = talent_skills.skill_code
ON CONFLICT (talent_profile_id, skill_id) DO NOTHING;

-- Education pool (institutions + course names, 6 registros por talent para validar scroll del InfoCarousel)
CREATE TEMP TABLE tmp_education_institution_pool (
  idx int PRIMARY KEY,
  institution text NOT NULL
) ON COMMIT DROP;

INSERT INTO tmp_education_institution_pool (idx, institution) VALUES
  (1, 'Escuela Municipal de Arte Dramático'),
  (2, 'Conservatorio Nacional de Música'),
  (3, 'Universidad del Cine'),
  (4, 'Estudio Corporal Buenos Aires'),
  (5, 'Taller de Actuación Timbre 4'),
  (6, 'Escuela de Danza Contemporánea del Sur'),
  (7, 'Instituto Superior de Artes Escénicas'),
  (8, 'Academia Vocal Río de la Plata'),
  (9, 'Estudio de Cine y Televisión Lumière'),
  (10, 'Taller Integral de Comedia Musical');

CREATE TEMP TABLE tmp_education_course_pool (
  idx int PRIMARY KEY,
  course_name text NOT NULL
) ON COMMIT DROP;

INSERT INTO tmp_education_course_pool (idx, course_name) VALUES
  (1, 'Actuación para Cámara'),
  (2, 'Canto Lírico'),
  (3, 'Danza Contemporánea'),
  (4, 'Dirección de Actores'),
  (5, 'Improvisación Teatral'),
  (6, 'Doblaje y Locución'),
  (7, 'Técnica Vocal Aplicada'),
  (8, 'Comedia Musical'),
  (9, 'Expresión Corporal'),
  (10, 'Interpretación Clásica');

-- Relation education por talent (6 garantizadas, idempotente)
DELETE FROM public.talent_education te
USING public.talent_profile tp
JOIN tmp_seed_user_ids t ON t.user_id = tp.user_id
WHERE te.talent_profile_id = tp.id;

INSERT INTO public.talent_education (
  id, created_at, created_by, deleted, modified_at, modified_by,
  institution, course_name, graduation_year, talent_profile_id
)
SELECT
  gen_random_uuid(), NOW(), 'SEED_DEMO', false, NOW(), 'SEED_DEMO',
  ip.institution,
  cp.course_name,
  (2010 + ((abs(hashtext(t.email || ':education:' || gs.i || ':year')) % 15)))::text,
  tp.id
FROM public.talent_profile tp
JOIN tmp_seed_user_ids t ON t.user_id = tp.user_id
CROSS JOIN generate_series(1, 6) AS gs(i)
JOIN tmp_education_institution_pool ip
  ON ip.idx = ((abs(hashtext(t.email || ':education:' || gs.i || ':institution')) % 10) + 1)
JOIN tmp_education_course_pool cp
  ON cp.idx = ((abs(hashtext(t.email || ':education:' || gs.i || ':course')) % 10) + 1);

-- Credits pool (nombres de proyecto/productora, 6 registros por talent para validar scroll del InfoCarousel)
CREATE TEMP TABLE tmp_credit_production_type_pool (
  idx int PRIMARY KEY,
  string_code text NOT NULL
) ON COMMIT DROP;

INSERT INTO tmp_credit_production_type_pool (idx, string_code) VALUES
  (1, 'sitemetadata.production_type.theatre'),
  (2, 'sitemetadata.production_type.television_streaming'),
  (3, 'sitemetadata.production_type.film'),
  (4, 'sitemetadata.production_type.commercial');

CREATE TEMP TABLE tmp_credit_project_pool (
  idx int PRIMARY KEY,
  project_name text NOT NULL
) ON COMMIT DROP;

INSERT INTO tmp_credit_project_pool (idx, project_name) VALUES
  (1, 'Campaña Urbana: Voces de Ciudad'),
  (2, 'Microserie Vertical: Medianoche 3AM'),
  (3, 'Cortometraje: Piel de Papel'),
  (4, 'Documental: Ríos del Sur'),
  (5, 'Serie Web: Estación Sur'),
  (6, 'Obra: El Jardín de los Ausentes'),
  (7, 'Spot Institucional: Raíces'),
  (8, 'Largometraje: Horizonte Lejano'),
  (9, 'Miniserie: Puerto Nuevo'),
  (10, 'Cortometraje: Últimas Luces');

CREATE TEMP TABLE tmp_credit_producer_pool (
  idx int PRIMARY KEY,
  producer_name text NOT NULL
) ON COMMIT DROP;

INSERT INTO tmp_credit_producer_pool (idx, producer_name) VALUES
  (1, 'ASD Studios'),
  (2, 'Agencia Vértice Talentos'),
  (3, 'Sur Content Producciones'),
  (4, 'Estudio Manantial'),
  (5, 'Producciones Cauce'),
  (6, 'Cine del Litoral');

CREATE TEMP TABLE tmp_credit_role_pool (
  idx int PRIMARY KEY,
  role_name text NOT NULL
) ON COMMIT DROP;

INSERT INTO tmp_credit_role_pool (idx, role_name) VALUES
  (1, 'Protagonista'),
  (2, 'Co-protagonista'),
  (3, 'Rol de reparto'),
  (4, 'Rol secundario'),
  (5, 'Extra destacado'),
  (6, 'Voz en off');

-- Relation credit por talent (6 garantizadas, idempotente)
DELETE FROM public.talent_credit tc
USING public.talent_profile tp
JOIN tmp_seed_user_ids t ON t.user_id = tp.user_id
WHERE tc.talent_profile_id = tp.id;

INSERT INTO public.talent_credit (
  id, created_at, created_by, deleted, modified_at, modified_by,
  production_type_id, project_name, producer_name, role, year, talent_profile_id
)
SELECT
  gen_random_uuid(), NOW(), 'SEED_DEMO', false, NOW(), 'SEED_DEMO',
  pt.id,
  pp.project_name,
  prp.producer_name,
  rp.role_name,
  (2010 + ((abs(hashtext(t.email || ':credit:' || gs.i || ':year')) % 15)))::text,
  tp.id
FROM public.talent_profile tp
JOIN tmp_seed_user_ids t ON t.user_id = tp.user_id
CROSS JOIN generate_series(1, 6) AS gs(i)
JOIN tmp_credit_production_type_pool ptp
  ON ptp.idx = ((abs(hashtext(t.email || ':credit:' || gs.i || ':production_type')) % 4) + 1)
JOIN public.production_type pt ON pt.string_code = ptp.string_code
JOIN tmp_credit_project_pool pp
  ON pp.idx = ((abs(hashtext(t.email || ':credit:' || gs.i || ':project')) % 10) + 1)
JOIN tmp_credit_producer_pool prp
  ON prp.idx = ((abs(hashtext(t.email || ':credit:' || gs.i || ':producer')) % 6) + 1)
JOIN tmp_credit_role_pool rp
  ON rp.idx = ((abs(hashtext(t.email || ':credit:' || gs.i || ':role')) % 6) + 1);

-- Employer basic info: 3 personas con datos reales, resto queda con stub mínimo.
-- Sin logo (image_url NULL, opcional desde AI-66): el seed no depende de ningún proyecto de Supabase Storage;
-- el UPDATE de abajo limpia el logo de corridas anteriores que apuntaban al proyecto Supabase viejo.
INSERT INTO public.employer_basic_info (
  id, created_at, created_by, deleted, modified_at, modified_by,
  company_name, tax_number, company_type_id, company_email, image_url, address, website_url, about, employer_profile_id
)
SELECT
  gen_random_uuid(), NOW(), 'SEED_DEMO', false, NOW(), 'SEED_DEMO',
  ep_persona.company_name,
  ep_persona.tax_number,
  cto.id,
  t.email,
  NULL,
  ep_persona.address,
  ep_persona.website_url,
  ep_persona.about,
  ep.id
FROM public.employer_profile ep
JOIN tmp_seed_user_ids t ON t.user_id = ep.user_id
LEFT JOIN public.employer_basic_info ebi ON ebi.employer_profile_id = ep.id
LEFT JOIN tmp_employer_personas ep_persona ON ep_persona.email = t.email
JOIN public.company_type_option cto
  ON cto.string_code = COALESCE(ep_persona.company_type_code, 'sitemetadata.company_type.company')
WHERE ebi.id IS NULL;

UPDATE public.employer_basic_info ebi
SET company_name = COALESCE(ep_persona.company_name, ebi.company_name),
    tax_number = COALESCE(ep_persona.tax_number, ebi.tax_number),
    company_type_id = COALESCE(cto.id, ebi.company_type_id),
    company_email = t.email,
    image_url = CASE WHEN ebi.image_url LIKE '%qmtzkcmnmhvmaerqhaex.supabase.co%' THEN NULL ELSE ebi.image_url END,
    address = COALESCE(ep_persona.address, ebi.address),
    website_url = COALESCE(ep_persona.website_url, ebi.website_url),
    about = COALESCE(ep_persona.about, ebi.about),
    modified_at = NOW(),
    modified_by = 'SEED_DEMO'
FROM public.employer_profile ep
JOIN tmp_seed_user_ids t ON t.user_id = ep.user_id
LEFT JOIN tmp_employer_personas ep_persona ON ep_persona.email = t.email
LEFT JOIN public.company_type_option cto ON cto.string_code = ep_persona.company_type_code
WHERE ebi.employer_profile_id = ep.id;

-- ------------------------------------------------------------
-- 3) Castings demo de los 3 employers (asd@asd.com: 18 castings; asd10/asd20: 2 c/u), 5 roles c/u
-- ------------------------------------------------------------

CREATE TEMP TABLE tmp_casting_employers ON COMMIT DROP AS
SELECT p.email, ep.id AS employer_profile_id
FROM tmp_employer_personas p
JOIN public.users u ON u.email = p.email
JOIN public.employer_profile ep ON ep.user_id = u.id;

-- Limpieza de castings previos de los 3 employers (idempotente)
DELETE FROM public.casting_application ca
WHERE ca.casting_role_id IN (
  SELECT cr.id
  FROM public.casting_role cr
  JOIN public.casting c ON c.id = cr.casting_id
  WHERE c.employer_profile_id IN (SELECT employer_profile_id FROM tmp_casting_employers)
);

-- Una proposal reclamada deja su casting a nombre del employer que la reclamó; proposals.casting_id
-- referencia casting, así que esas proposals se borran antes (proposal_attachments cae por CASCADE).
DELETE FROM public.proposals
WHERE casting_id IN (
  SELECT c.id
  FROM public.casting c
  WHERE c.employer_profile_id IN (SELECT employer_profile_id FROM tmp_casting_employers)
);

DELETE FROM public.casting
WHERE employer_profile_id IN (SELECT employer_profile_id FROM tmp_casting_employers);

CREATE TEMP TABLE tmp_casting_seed (
  casting_seq int PRIMARY KEY,
  employer_email text NOT NULL,
  title text NOT NULL,
  project_type_code text NOT NULL,
  modality_code text NOT NULL,
  status_code text NOT NULL,
  payment_model text NOT NULL,
  location_text text,
  has_wardrobe_fitting boolean NOT NULL,
  wardrobe_fitting_text text,
  description text
) ON COMMIT DROP;

INSERT INTO tmp_casting_seed (
  casting_seq, employer_email, title, project_type_code, modality_code, status_code, payment_model,
  location_text, has_wardrobe_fitting, wardrobe_fitting_text, description
) VALUES
(1, 'asd@asd.com',   'Campaña Urbana: Voces de Ciudad',       'sitemetadata.project_type.commercial',      'sitemetadata.casting_modality.on_site',     'sitemetadata.casting_status.published', 'paid',   'Buenos Aires', true,  'Prueba de vestuario dos días antes del rodaje.',       'Casting completo con datos extendidos para validar dashboard, details y employer card.'),
(2, 'asd@asd.com',   'Microserie Vertical: Medianoche 3AM',    'sitemetadata.project_type.digital_content', 'sitemetadata.casting_modality.autocasting', 'sitemetadata.casting_status.draft',     'unpaid', NULL,           false, NULL,                                                    NULL),
(3, 'asd10@asd.com', 'Cortometraje: Piel de Papel',             'sitemetadata.project_type.short_film',      'sitemetadata.casting_modality.autocasting', 'sitemetadata.casting_status.published', 'unpaid', NULL,           false, NULL,                                                    'Casting con convocatoria abierta gestionada por agencia de talentos.'),
(4, 'asd10@asd.com', 'Convocatoria Abierta: Nuevos Rostros',   'sitemetadata.project_type.commercial',      'sitemetadata.casting_modality.on_site',     'sitemetadata.casting_status.draft',     'paid',   'Rosario',      true,  'Vestuario provisto por la agencia el día del casting.', NULL),
(5, 'asd20@asd.com', 'Documental: Ríos del Sur',                'sitemetadata.project_type.documentary',     'sitemetadata.casting_modality.on_site',     'sitemetadata.casting_status.published', 'paid',   'Córdoba',      true,  'Vestuario coordinado por producción en locación.',      'Casting completo con locación presencial y datos extendidos del employer.'),
(6, 'asd20@asd.com', 'Serie Web: Estación Sur',                 'sitemetadata.project_type.digital_content', 'sitemetadata.casting_modality.autocasting', 'sitemetadata.casting_status.draft',     'unpaid', NULL,           false, NULL,                                                    NULL),
-- asd@asd.com: 16 castings adicionales (seq 7-22) para llegar a 18 total con status variado
-- (13 published, 2 draft — uno completo y uno incompleto vía casting_seq IN (2,4,6,8,12) —,
-- 1 paused, 1 closed, 1 archived), garantizando >=15 castings PUBLISHED distintos en todo
-- el seed para validar aplicaciones de talent a múltiples castings.
(7,  'asd@asd.com',  'Cortometraje: Últimas Luces',            'sitemetadata.project_type.short_film',      'sitemetadata.casting_modality.on_site',     'sitemetadata.casting_status.published', 'paid',   'Buenos Aires', true,  'Vestuario a coordinar la semana previa al rodaje.',    'Casting publicado de ASD Studios, con roles y remuneración completos.'),
(8,  'asd@asd.com',  'Spot Institucional: Raíces',             'sitemetadata.project_type.commercial',      'sitemetadata.casting_modality.on_site',     'sitemetadata.casting_status.draft',     'paid',   NULL,           false, NULL,                                                    NULL),
(9,  'asd@asd.com',  'Documental Corto: Oficios de Barrio',    'sitemetadata.project_type.documentary',     'sitemetadata.casting_modality.on_site',     'sitemetadata.casting_status.paused',    'unpaid', 'Buenos Aires', false, NULL,                                                    'Casting pausado temporalmente mientras se reprograma la locación.'),
(10, 'asd@asd.com',  'Serie Digital: Loop Infinito',           'sitemetadata.project_type.digital_content', 'sitemetadata.casting_modality.autocasting', 'sitemetadata.casting_status.closed',    'paid',   NULL,           false, NULL,                                                    'Casting cerrado, convocatoria completa y roles cubiertos.'),
(11, 'asd@asd.com',  'Campaña Retro: Verano 2019',             'sitemetadata.project_type.commercial',      'sitemetadata.casting_modality.on_site',     'sitemetadata.casting_status.archived',  'paid',   'Mar del Plata', true,  'Vestuario de época provisto por vestuarista.',         'Casting archivado, se mantiene como referencia histórica.'),
(12, 'asd@asd.com',  'Podcast en Video: Voces Nocturnas',      'sitemetadata.project_type.digital_content', 'sitemetadata.casting_modality.autocasting', 'sitemetadata.casting_status.published', 'unpaid', NULL,           false, NULL,                                                    'Casting publicado, podcast en video con episodios quincenales.'),
(13, 'asd@asd.com',  'Videoclip Independiente: Marea',         'sitemetadata.project_type.music_video',     'sitemetadata.casting_modality.on_site',     'sitemetadata.casting_status.published', 'paid',   'Buenos Aires', true,  'Vestuario a definir junto a la dirección de arte.',    'Casting publicado, videoclip independiente con rodaje confirmado.'),
(14, 'asd@asd.com',  'Cápsulas Educativas: Aprender Jugando',  'sitemetadata.project_type.other',           'sitemetadata.casting_modality.autocasting', 'sitemetadata.casting_status.published', 'unpaid', NULL,           false, NULL,                                                    'Casting publicado de ASD Studios, convocatoria abierta sin remuneración.'),
(15, 'asd@asd.com',  'Sitcom Semanal: Vecinos del 4B',         'sitemetadata.project_type.digital_content', 'sitemetadata.casting_modality.on_site',     'sitemetadata.casting_status.published', 'paid',   'Buenos Aires', true,  'Vestuario provisto por vestuarista de producción.',    'Casting publicado, sitcom semanal para plataforma digital.'),
(16, 'asd@asd.com',  'Comercial de Lanzamiento: Nueva Era',    'sitemetadata.project_type.commercial',      'sitemetadata.casting_modality.on_site',     'sitemetadata.casting_status.published', 'paid',   'Buenos Aires', true,  'Vestuario a coordinar con dirección de arte.',         'Casting publicado, comercial de lanzamiento de producto.'),
(17, 'asd@asd.com',  'Largometraje Independiente: Umbral',     'sitemetadata.project_type.feature_film',    'sitemetadata.casting_modality.on_site',     'sitemetadata.casting_status.published', 'unpaid', 'Buenos Aires', true,  'Vestuario de época provisto por vestuarista.',         'Casting publicado, largometraje independiente en preproducción.'),
(18, 'asd@asd.com',  'Obra de Teatro: El Último Ensayo',       'sitemetadata.project_type.theatre_play',    'sitemetadata.casting_modality.on_site',     'sitemetadata.casting_status.published', 'unpaid', 'Buenos Aires', false, NULL,                                                    'Casting publicado, temporada teatral con funciones los fines de semana.'),
(19, 'asd@asd.com',  'Musical Independiente: Coro de Otoño',   'sitemetadata.project_type.musical',          'sitemetadata.casting_modality.on_site',     'sitemetadata.casting_status.published', 'unpaid', 'Buenos Aires', true,  'Vestuario provisto por producción.',                   'Casting publicado, musical independiente con ensayos semanales.'),
(20, 'asd@asd.com',  'Proyecto Estudiantil: Primer Corte',     'sitemetadata.project_type.student_project', 'sitemetadata.casting_modality.autocasting', 'sitemetadata.casting_status.published', 'unpaid', NULL,           false, NULL,                                                    'Casting publicado, proyecto estudiantil de cortometraje.'),
(21, 'asd@asd.com',  'Radioteatro Filmado: Frecuencia Muda',   'sitemetadata.project_type.digital_content', 'sitemetadata.casting_modality.autocasting', 'sitemetadata.casting_status.published', 'unpaid', NULL,           false, NULL,                                                    'Casting publicado, radioteatro filmado para redes sociales.'),
(22, 'asd@asd.com',  'Reality Digital: Casa Compartida',       'sitemetadata.project_type.digital_content', 'sitemetadata.casting_modality.on_site',     'sitemetadata.casting_status.published', 'paid',   'Buenos Aires', true,  'Vestuario personal, sin requerimientos especiales.',   'Casting publicado, reality digital para plataforma streaming.');

-- Castings
INSERT INTO public.casting (
  id, created_at, created_by, deleted, modified_at, modified_by,
  employer_profile_id, default_code, casting_status_option_id,
  title, project_type_option_id, casting_modality_option_id, location_text,
  application_deadline, has_wardrobe_fitting, wardrobe_fitting_text,
  shooting_start_date, shooting_end_date, description
)
SELECT
  gen_random_uuid(), NOW(), 'SEED_DEMO', false, NOW(), 'SEED_DEMO',
  ce.employer_profile_id,
  format('C-DEMO-%s', LPAD(cs.casting_seq::text, 2, '0')),
  cso.id,
  cs.title,
  pto.id,
  cmo.id,
  cs.location_text,
  CASE
    WHEN cs.casting_seq = 1 THEN (NOW() + INTERVAL '1 day')::date
    ELSE (NOW() + ((10 + (abs(hashtext(cs.title)) % 6))::text || ' days')::interval)::date
  END,
  cs.has_wardrobe_fitting,
  cs.wardrobe_fitting_text,
  (NOW() + ((20 + cs.casting_seq)::text || ' days')::interval)::date,
  (NOW() + ((25 + cs.casting_seq)::text || ' days')::interval)::date,
  cs.description
FROM tmp_casting_seed cs
JOIN tmp_casting_employers ce ON ce.email = cs.employer_email
JOIN public.casting_status_option cso ON cso.string_code = cs.status_code
JOIN public.project_type_option pto ON pto.string_code = cs.project_type_code
JOIN public.casting_modality_option cmo ON cmo.string_code = cs.modality_code;

-- Roles seed (30 nombres: 25 originales + 5 nuevos)
CREATE TEMP TABLE tmp_role_seed (
  casting_seq int NOT NULL,
  role_pos int NOT NULL,
  role_name text NOT NULL,
  role_type_code text NOT NULL,
  age_min smallint NOT NULL,
  age_max smallint NOT NULL,
  requires_audio boolean NOT NULL,
  requires_video boolean NOT NULL,
  pay_rate_code text NOT NULL,
  currency_code text,
  amount numeric(12,2),
  remuneration_notes text,
  role_description text,
  requirement_description text,
  tattoo boolean,
  passport boolean,
  driving_license boolean,
  include_skill boolean NOT NULL,
  include_ethnicity boolean NOT NULL,
  PRIMARY KEY (casting_seq, role_pos)
) ON COMMIT DROP;

INSERT INTO tmp_role_seed (
  casting_seq, role_pos, role_name, role_type_code, age_min, age_max,
  requires_audio, requires_video, pay_rate_code, currency_code, amount, remuneration_notes,
  role_description, requirement_description, tattoo, passport, driving_license, include_skill, include_ethnicity
)
SELECT
  c.casting_seq,
  r.role_pos,
  role_names[((c.casting_seq - 1) * 5 + r.role_pos)],
  (ARRAY[
    'sitemetadata.role_type.lead',
    'sitemetadata.role_type.secondary',
    'sitemetadata.role_type.extra',
    'sitemetadata.role_type.voice',
    'sitemetadata.role_type.host',
    'sitemetadata.role_type.creator',
    'sitemetadata.role_type.guest',
    'sitemetadata.role_type.other'
  ])[(abs(hashtext(c.casting_seq::text || ':' || r.role_pos::text || ':role_type')) % 8) + 1],
  (18 + r.role_pos + c.casting_seq)::smallint,
  (30 + r.role_pos * 3 + c.casting_seq)::smallint,
  (r.role_pos IN (2, 4)),
  (r.role_pos IN (1, 5)),
  CASE
    WHEN c.payment_model = 'unpaid' THEN 'sitemetadata.pay_rate_type.unpaid'
    ELSE (ARRAY[
      'sitemetadata.pay_rate_type.fixed',
      'sitemetadata.pay_rate_type.per_hour',
      'sitemetadata.pay_rate_type.per_day',
      'sitemetadata.pay_rate_type.per_week',
      'sitemetadata.pay_rate_type.to_be_agreed',
      'sitemetadata.pay_rate_type.collaborative'
    ])[(abs(hashtext(c.casting_seq::text || ':' || r.role_pos::text || ':pay_rate')) % 6) + 1]
  END,
  CASE
    WHEN c.payment_model = 'unpaid' THEN 'sitemetadata.currency.ars'
    WHEN (ARRAY[
      'sitemetadata.pay_rate_type.fixed',
      'sitemetadata.pay_rate_type.per_hour',
      'sitemetadata.pay_rate_type.per_day',
      'sitemetadata.pay_rate_type.per_week',
      'sitemetadata.pay_rate_type.to_be_agreed',
      'sitemetadata.pay_rate_type.collaborative'
    ])[(abs(hashtext(c.casting_seq::text || ':' || r.role_pos::text || ':pay_rate')) % 6) + 1] = 'sitemetadata.pay_rate_type.to_be_agreed' THEN 'sitemetadata.currency.ars'
    WHEN c.casting_seq % 2 = 0 THEN 'sitemetadata.currency.usd'
    ELSE 'sitemetadata.currency.ars'
  END,
  CASE
    WHEN c.payment_model = 'unpaid' THEN NULL
    WHEN (ARRAY[
      'sitemetadata.pay_rate_type.fixed',
      'sitemetadata.pay_rate_type.per_hour',
      'sitemetadata.pay_rate_type.per_day',
      'sitemetadata.pay_rate_type.per_week',
      'sitemetadata.pay_rate_type.to_be_agreed',
      'sitemetadata.pay_rate_type.collaborative'
    ])[(abs(hashtext(c.casting_seq::text || ':' || r.role_pos::text || ':pay_rate')) % 6) + 1] = 'sitemetadata.pay_rate_type.to_be_agreed' THEN NULL
    ELSE (35000 + (c.casting_seq * 5000) + (r.role_pos * 3500))::numeric
  END,
  CASE
    WHEN c.payment_model = 'unpaid'
      THEN CASE WHEN c.casting_seq IN (2, 4, 6, 8) AND r.role_pos >= 3 THEN NULL ELSE 'Rol no remunerado con material final para reel.' END
    ELSE CASE WHEN c.casting_seq IN (2, 4, 6, 8) AND r.role_pos >= 3 THEN NULL ELSE 'Remuneración variable según rol y disponibilidad.' END
  END,
  CASE
    WHEN c.casting_seq IN (2, 4, 6, 8) AND r.role_pos >= 3 THEN NULL
    ELSE 'Rol generado por seed para pruebas de filtros, cards y applicants.'
  END,
  CASE
    WHEN r.role_pos IN (1, 2) THEN 'Enviar material de referencia según requerimientos del rol.'
    WHEN r.role_pos IN (4, 5) THEN 'Material adicional valorado, no excluyente.'
    ELSE NULL
  END,
  CASE
    WHEN c.casting_seq IN (2, 4, 6, 8) AND r.role_pos >= 3 THEN NULL
    ELSE (r.role_pos % 3 = 0)
  END,
  CASE
    WHEN c.casting_seq IN (2, 4, 6, 8) AND r.role_pos >= 3 THEN NULL
    ELSE (r.role_pos % 2 = 0)
  END,
  CASE
    WHEN c.casting_seq IN (2, 4, 6, 8) AND r.role_pos >= 3 THEN NULL
    ELSE (r.role_pos % 4 = 0)
  END,
  NOT (c.casting_seq IN (2, 4, 6, 8) AND r.role_pos >= 3),
  ((abs(hashtext(c.casting_seq::text || ':' || r.role_pos::text || ':include_ethnicity')) % 100) < 60)
FROM tmp_casting_seed c
CROSS JOIN generate_series(1, 5) AS r(role_pos)
CROSS JOIN LATERAL (
  SELECT ARRAY[
    'Luna Arce','Gael Moreno','Mara Solís','Bruno Fariña','Selene Prado',
    'Ivo Salvat','Ciro Alvear','Aitana Bosch','Nina Caro','Tiziano Valdés',
    'Vera Cifuentes','Dante Roldán','Uma Ferrer','Elio Varela','Nora Ledesma',
    'Thiago Montal','Alma Quiroga','Renzo Soria','Mila Céspedes','Axel Verona',
    'Iris Calderón','Noam Lucero','Bianca Meza','Tomás Repetto','Ambar Duarte',
    'Simón Achával','Delfina Roca','Nahuel Yrigoyen','Catalina Bustos','Lautaro Peralta',
    -- casting_seq 7-22 (asd@asd.com, 16 castings adicionales x 5 roles = 80 nombres)
    'Julieta Fontán','Bautista Escudero','Rocío Amengual','Franco Villagra','Milagros Toledo',
    'Emiliano Guzmán','Guadalupe Sosa','Agustín Paredes','Valentina Rojas','Ezequiel Bravo',
    'Antonella Vega','Maximiliano Correa','Abril Zambrano','Joaquín Espinoza','Sofía Bermúdez',
    'Benicio Cardozo','Martina Chávez','Facundo Olmedo','Josefina Guerrero','Santino Aráoz',
    'Constanza Miño','Bautista Farías','Malena Ibáñez','Ramiro Suárez','Pilar Escalante',
    'Ignacio Benítez','Camila Zabala','Genaro Villalba','Micaela Ontiveros','Máximo Cáceres',
    'Emma Pereyra','Lorenzo Godoy','Zoe Andrade','Bruno Segovia','Alfonsina Portillo',
    'Valentino Medina','Sara Colque','Federico Núñez','Trinidad Barrios','Baltasar Quiroz',
    'Delfina Aguirre','Nicanor Bazán','Amanda Riquelme','Gastón Peña','Milena Choque',
    'Cristóbal Funes','Yamila Orellana','Aarón Villafañe','Brisa Nieva','Wenceslao Toro',
    'Fátima Robledo','Ulises Marín','Perla Sarmiento','Damián Escobedo','Aylén Quispe',
    'Rodolfo Cabaña','Ludmila Gaitán','Bautista Reinoso','Yésica Torino','Elías Bordón',
    'Antonia Yapura','Kevin Zurita','Naiara Del Valle','Ariel Pintos','Amelia Choque',
    'Gonzalo Manzur','Priscila Núñez','Braian Herrero','Belén Contreras','Fermín Chamorro',
    'Yasmín Aráuz','Cirilo Ovando','Anabel Rearte','Tobías Guanuco','Selena Balcarce',
    'Wilson Cari','Milagro Espeche','Custodio Rea','Aldana Frías','Baltasar Ledesma'
  ] AS role_names
) rn;

-- Gender / ethnicity pool para roles (reutiliza tmp_gender_pool / tmp_ethnicity_pool ya creados)

-- Insert roles
INSERT INTO public.casting_role (
  id, casting_id, role_name, role_type_option_id, gender_option_id, ethnicity_id,
  age_min, age_max, description,
  pay_rate_type_option_id, currency_option_id, amount, remuneration_notes,
  requires_audio, requires_video, requirement_description,
  tattoo, passport, driving_license,
  created_at, created_by, modified_at, modified_by, deleted
)
SELECT
  gen_random_uuid(),
  c.id,
  rs.role_name,
  rto.id,
  go.id,
  eth.id,
  rs.age_min,
  rs.age_max,
  rs.role_description,
  pr.id,
  co.id,
  rs.amount,
  rs.remuneration_notes,
  rs.requires_audio,
  rs.requires_video,
  rs.requirement_description,
  rs.tattoo,
  rs.passport,
  rs.driving_license,
  NOW(), 'SEED_DEMO', NOW(), 'SEED_DEMO', false
FROM tmp_role_seed rs
JOIN public.casting c ON c.default_code = format('C-DEMO-%s', LPAD(rs.casting_seq::text, 2, '0'))
JOIN public.role_type_option rto ON rto.string_code = rs.role_type_code
JOIN tmp_gender_pool gp ON gp.idx = ((abs(hashtext(rs.casting_seq::text || ':' || rs.role_pos::text || ':role_gender')) % 6) + 1)
JOIN public.gender_option go ON go.string_code = gp.string_code
LEFT JOIN tmp_ethnicity_pool eth_pool ON eth_pool.idx = ((abs(hashtext(rs.casting_seq::text || ':' || rs.role_pos::text || ':role_ethnicity')) % 8) + 1)
LEFT JOIN public.ethnicity_option eth ON rs.include_ethnicity AND eth.string_code = eth_pool.string_code
JOIN public.pay_rate_type_option pr ON pr.string_code = rs.pay_rate_code
LEFT JOIN LATERAL (
  SELECT id FROM public.currency_option
  WHERE rs.currency_code IS NOT NULL AND string_code = rs.currency_code
  ORDER BY created_at NULLS LAST
  LIMIT 1
) co ON true;

CREATE TEMP TABLE tmp_created_roles ON COMMIT DROP AS
SELECT
  rs.casting_seq,
  rs.role_pos,
  cr.id AS casting_role_id,
  cs.status_code,
  rs.requires_audio,
  rs.requires_video,
  rs.pay_rate_code,
  rs.currency_code,
  rs.amount,
  rs.remuneration_notes
FROM tmp_role_seed rs
JOIN public.casting c ON c.default_code = format('C-DEMO-%s', LPAD(rs.casting_seq::text, 2, '0'))
JOIN public.casting_role cr ON cr.casting_id = c.id AND cr.role_name = rs.role_name
JOIN tmp_casting_seed cs ON cs.casting_seq = rs.casting_seq;

-- Profession + skill para cada role
DELETE FROM public.casting_role_profession crp
USING tmp_created_roles r
WHERE crp.casting_role_id = r.casting_role_id;

INSERT INTO public.casting_role_profession (casting_role_id, profession_id)
SELECT
  role_professions.casting_role_id,
  p.id
FROM (
  SELECT
    r.casting_role_id,
    profession_code
  FROM tmp_created_roles r
  JOIN tmp_role_seed rs
    ON rs.casting_seq = r.casting_seq
   AND rs.role_pos = r.role_pos
  CROSS JOIN LATERAL (
    SELECT profession_code
    FROM (
      SELECT CASE rs.role_type_code
        WHEN 'sitemetadata.role_type.voice' THEN
          CASE ((abs(hashtext(r.casting_role_id::text || ':role:voice:1')) % 3) + 1)
            WHEN 1 THEN 'sitemetadata.profession.voice_talent'
            WHEN 2 THEN 'sitemetadata.profession.singer'
            ELSE 'sitemetadata.profession.actor'
          END
        WHEN 'sitemetadata.role_type.host' THEN
          CASE ((abs(hashtext(r.casting_role_id::text || ':role:host:1')) % 3) + 1)
            WHEN 1 THEN 'sitemetadata.profession.influencer'
            WHEN 2 THEN 'sitemetadata.profession.actor'
            ELSE 'sitemetadata.profession.singer'
          END
        WHEN 'sitemetadata.role_type.extra' THEN
          CASE ((abs(hashtext(r.casting_role_id::text || ':role:extra:1')) % 3) + 1)
            WHEN 1 THEN 'sitemetadata.profession.actor'
            WHEN 2 THEN 'sitemetadata.profession.model'
            ELSE 'sitemetadata.profession.dancer'
          END
        ELSE
          CASE ((abs(hashtext(r.casting_role_id::text || ':role:default:1')) % 4) + 1)
            WHEN 1 THEN 'sitemetadata.profession.actor'
            WHEN 2 THEN 'sitemetadata.profession.model'
            WHEN 3 THEN 'sitemetadata.profession.singer'
            ELSE 'sitemetadata.profession.dancer'
          END
      END AS profession_code

      UNION ALL

      SELECT CASE rs.role_type_code
        WHEN 'sitemetadata.role_type.voice' THEN 'sitemetadata.profession.actor'
        WHEN 'sitemetadata.role_type.host' THEN 'sitemetadata.profession.influencer'
        WHEN 'sitemetadata.role_type.extra' THEN 'sitemetadata.profession.model'
        ELSE 'sitemetadata.profession.actor'
      END
      WHERE (abs(hashtext(r.casting_role_id::text || ':role:profession:count')) % 100) < 30
    ) chosen_role_professions
  ) role_professions
) role_professions
JOIN public.professions p ON p.string_code = role_professions.profession_code
ON CONFLICT (casting_role_id, profession_id) DO NOTHING;

DELETE FROM public.casting_role_skill crs
USING tmp_created_roles r
WHERE crs.casting_role_id = r.casting_role_id;

INSERT INTO public.casting_role_skill (casting_role_id, skill_id)
SELECT
  role_skills.casting_role_id,
  s.id
FROM (
  SELECT
    r.casting_role_id,
    skill_code
  FROM tmp_created_roles r
  JOIN tmp_role_seed rs
    ON rs.casting_seq = r.casting_seq
   AND rs.role_pos = r.role_pos
  CROSS JOIN LATERAL (
    SELECT DISTINCT skill_code
    FROM (
      SELECT CASE rs.role_type_code
        WHEN 'sitemetadata.role_type.voice' THEN
          CASE ((abs(hashtext(r.casting_role_id::text || ':role:skill:1')) % 4) + 1)
            WHEN 1 THEN 'sitemetadata.skill.english'
            WHEN 2 THEN 'sitemetadata.skill.spanish_neutral'
            WHEN 3 THEN 'sitemetadata.skill.italian'
            ELSE 'sitemetadata.skill.portuguese_br'
          END
        WHEN 'sitemetadata.role_type.host' THEN
          CASE ((abs(hashtext(r.casting_role_id::text || ':role:skill:1')) % 4) + 1)
            WHEN 1 THEN 'sitemetadata.skill.english'
            WHEN 2 THEN 'sitemetadata.skill.french'
            WHEN 3 THEN 'sitemetadata.skill.english_us'
            ELSE 'sitemetadata.skill.spanish_neutral'
          END
        WHEN 'sitemetadata.role_type.extra' THEN
          CASE ((abs(hashtext(r.casting_role_id::text || ':role:skill:1')) % 5) + 1)
            WHEN 1 THEN 'sitemetadata.skill.football'
            WHEN 2 THEN 'sitemetadata.skill.swimming'
            WHEN 3 THEN 'sitemetadata.skill.basketball'
            WHEN 4 THEN 'sitemetadata.skill.skating'
            ELSE 'sitemetadata.skill.volleyball'
          END
        ELSE
          CASE ((abs(hashtext(r.casting_role_id::text || ':role:skill:1')) % 6) + 1)
            WHEN 1 THEN 'sitemetadata.skill.english'
            WHEN 2 THEN 'sitemetadata.skill.stage_combat'
            WHEN 3 THEN 'sitemetadata.skill.martial_arts'
            WHEN 4 THEN 'sitemetadata.skill.acrobatics'
            WHEN 5 THEN 'sitemetadata.skill.tennis'
            ELSE 'sitemetadata.skill.horseback_riding'
          END
      END AS skill_code

      UNION ALL

      SELECT CASE rs.role_type_code
        WHEN 'sitemetadata.role_type.voice' THEN 'sitemetadata.skill.english_uk'
        WHEN 'sitemetadata.role_type.host' THEN 'sitemetadata.skill.portuguese_br'
        WHEN 'sitemetadata.role_type.extra' THEN 'sitemetadata.skill.padel'
        ELSE 'sitemetadata.skill.french'
      END
      WHERE rs.include_skill
        AND (abs(hashtext(r.casting_role_id::text || ':role:skill:count')) % 100) < 45
    ) chosen_role_skills
  ) role_skills
  WHERE rs.include_skill
) role_skills
JOIN public.skills s ON s.string_code = role_skills.skill_code
ON CONFLICT (casting_role_id, skill_id) DO NOTHING;

-- ------------------------------------------------------------
-- 3.5) Eventos demo (módulo Events, AI-92). Owner = user (cualquier modo), no profile.
--    37 eventos para probar el orden del catálogo público (solo end_date >= hoy, nunca eventos pasados):
--      * 8 terminados (no existen para nadie: ni en el catálogo ni por slug, que responde 404; el Admin
--        los lista hasta que se usa "Eliminar eventos terminados", que los marca deleted = true),
--        7 en curso (start <= hoy <= end) y 22 futuros.
--      * Orden esperado del catálogo: primero lo que está en curso o empieza hoy, por fin más cercano
--        ("última oportunidad"); después los futuros por fecha de inicio. Empates: fin más cercano y, si
--        siguen empatados, el creado más recientemente.
--          1 Ensayo abierto (fin hoy, creado hace 5h)      2 Maratón (fin hoy, creado hace 300h)
--          3 Medea (fin mañana)   4 Ciclo de cine (fin +3)   5 Muestra abierta (fin +5)
--          6 Festival (fin +6)    7 Bernarda Alba (fin +40)
--          8 Noche de improvisación (+1)
--          9 Lectura (+2, creada hace 2h)  10 Workshop (+2, creado hace 100h)  11 Seminario (+2 a +4)
--          12 Documental (+5) ... Gala (+30, fin +30) antes que Residencia (+30, fin +75) ... Casting musical (+90)
--    "Mis Eventos": los 9 eventos que empiezan después de +90 (8 de asd@asd.com y 1 de asd25) existen para
--    probar la lista propia sin alterar el orden documentado arriba. asd@asd.com queda con 11 eventos visibles
--    (más que una página en desktop y en mobile) y 1 terminado que tampoco ve; asd25 (employer puro, nunca usó
--    el modo talent) ve el suyo igual; asd5 no tiene eventos.
--    Las fechas se calculan desde "hoy" en la zona de negocio (v_today, igual que CastingDeadlines) y
--    created_at desde NOW(): cada ejecución las corre, así nunca quedan datos viejos ni inconsistentes.
--    Slugs E-DEMO-NN estables entre ejecuciones (dependen del orden de la lista, no de la fecha).
--    Cada evento tiene un tipo (sitemetadata.event_type, buscado por string_code) y entre todos cubren los 11.
--    Mezcla de acceso FREE / FREE_WITH_RESERVATION / PAY_AT_DOOR / ONLINE; los dos con reserva usan link https://
--    (ticket_url) o teléfono (reservation_phone, V66), nunca ambos, y de dates_info / description
--    presentes y ausentes (ambos son opcionales).
--    image_url = placeholder del tipo (event_type_option.placeholder_image_url, V65), igual que un evento
--    creado sin imagen propia.
-- ------------------------------------------------------------
DELETE FROM public.events e
USING tmp_seed_user_ids u
WHERE e.user_id = u.user_id;

INSERT INTO public.events (
  id, user_id, slug, name, event_type_option_id, entry_access_option_id, ticket_url, reservation_phone, start_date, end_date, dates_info, location, image_url, description,
  created_at, created_by, modified_at, modified_by, deleted
)
SELECT
  gen_random_uuid(), u.user_id,
  format('E-DEMO-%s', LPAD(row_number() OVER (ORDER BY v.start_offset, v.end_offset, v.name)::text, 2, '0')),
  v.name, et.id, ao.id, v.ticket_url, v.reservation_phone,
  v_today + v.start_offset, v_today + v.end_offset, v.dates_info, v.location,
  et.placeholder_image_url,
  v.description,
  NOW() - make_interval(hours => v.created_hours_ago), 'SEED_DEMO', NOW(), 'SEED_DEMO', false
FROM (VALUES
  ('asd1@asd.com', 'Ciclo de cortometrajes independientes', 'film', 'PAY_AT_DOOR', NULL::text, NULL::text, -45, -40, 2400, 'Mar-Dom 21:00hs', 'Cine Gaumont, Buenos Aires', 'Terminó hace semanas: no debe verse en el catálogo por defecto.'),
  ('asd@asd.com', 'Muestra de escenas — Taller de actuación', 'theatre', 'FREE', NULL::text, NULL::text, -6, -1, 500, 'Ver-Dom 19:00hs', 'Teatro del Abasto, Buenos Aires', 'Terminó ayer: tampoco aparece por defecto.'),
  ('asd2@asd.com', 'Festival de cine de verano', 'film', 'ONLINE', 'https://www.instagram.com', NULL::text, -200, -190, 5000, 'Todos los días 21:00hs', 'Anfiteatro Municipal, Mar del Plata', 'Terminó hace meses.'),
  ('asd3@asd.com', 'Seminario intensivo de clown', 'circus', 'PAY_AT_DOOR', NULL::text, NULL::text, -95, -93, 2300, NULL::text, 'Espacio Callejón, Buenos Aires', NULL::text),
  ('asd4@asd.com', 'Audición abierta para coro', 'music', 'FREE', NULL::text, NULL::text, -60, -60, 1500, 'Sáb 10:00hs', 'Teatro Colón, Buenos Aires', 'Audición de un solo día.'),
  ('asd10@asd.com', 'Ciclo de lecturas en voz alta', 'cultural', 'FREE', NULL::text, NULL::text, -21, -14, 600, 'Lun-Dom 18:00hs', 'Biblioteca Nacional, Buenos Aires', NULL::text),
  ('asd20@asd.com', 'Taller de maquillaje para escena', 'workshop', 'ONLINE', 'https://www.instagram.com', NULL::text, -9, -8, 250, 'Sáb-Dom 15:00hs', 'Estudio Sur, Córdoba', 'Dos jornadas prácticas.'),
  ('asd1@asd.com', 'Función única de teatro leído', 'theatre', 'PAY_AT_DOOR', NULL::text, NULL::text, -2, -2, 80, 'Anteayer 20:00hs', 'Sala Hugo del Carril, Rosario', NULL::text),
  ('asd10@asd.com', 'Maratón de casting para publicidad', 'other', 'FREE', NULL::text, NULL::text, -10, 0, 300, 'Todos los días 10:00-18:00hs', 'Estudios Pampa, Buenos Aires', NULL::text),
  ('asd1@asd.com', 'Temporada de "Medea" en el Teatro Cervantes', 'theatre', 'PAY_AT_DOOR', NULL::text, NULL::text, -30, 1, 700, 'Jueves a Domingos 20:30hs', 'Teatro Cervantes, Buenos Aires', 'Última función mañana.'),
  ('asd2@asd.com', 'Ciclo de cine argentino', 'film', 'ONLINE', 'https://www.instagram.com', NULL::text, -3, 3, 50, NULL::text, 'Cine Gaumont, Buenos Aires', 'Entradas anticipadas online.'),
  ('asd20@asd.com', 'Muestra abierta de fin de ciclo', 'art', 'FREE', NULL::text, NULL::text, 0, 5, 10, 'Todos los días 18:00hs', 'Escuela de Actores, Rosario', 'Empieza hoy y dura seis días.'),
  ('asd3@asd.com', 'Festival de teatro independiente', 'theatre', 'ONLINE', 'https://www.instagram.com', NULL::text, -1, 6, 120, 'Todos los días 20:30hs', 'Teatro El Cubo, Buenos Aires', 'Ocho jornadas con obras de elencos independientes.'),
  ('asd@asd.com', 'Temporada de "La Casa de Bernarda Alba"', 'theatre', 'PAY_AT_DOOR', NULL::text, NULL::text, -20, 40, 900, 'Lunes y Martes 20:30hs, Miércoles y Jueves 14:30hs', 'Teatro San Martín, CABA', 'Temporada larga: el evento en curso que más tarda en terminar.'),
  ('asd4@asd.com', 'Ensayo abierto con elenco', 'theatre', 'FREE', NULL::text, NULL::text, 0, 0, 5, 'Hoy 19:00hs', 'Sala Hugo del Carril, Rosario', NULL::text),
  ('asd10@asd.com', 'Noche de improvisación teatral', 'comedy', 'PAY_AT_DOOR', NULL::text, NULL::text, 1, 1, 20, 'Mañana 21:30hs', 'Espacio Callejón, Buenos Aires', 'Show de improvisación con elenco rotativo.'),
  ('asd1@asd.com', 'Workshop de casting frente a cámara', 'workshop', 'ONLINE', 'https://www.instagram.com', NULL::text, 2, 2, 100, 'Sáb 15:00hs', 'Estudio Palermo, Buenos Aires', 'Entrenamiento intensivo de self-tape.'),
  ('asd2@asd.com', 'Lectura dramatizada de guion original', 'cultural', 'FREE_WITH_RESERVATION', 'https://www.instagram.com', NULL::text, 2, 2, 2, 'Sáb 18:00hs', 'Sala Hugo del Carril, Rosario', NULL::text),
  ('asd3@asd.com', 'Seminario de voz y dicción', 'workshop', 'ONLINE', NULL::text, '+54 341 555 0103', 2, 4, 60, 'Sáb a Lun 19:30hs', 'Casa de la Cultura, Rosario', 'Tres encuentros sobre técnica vocal para actores.'),
  ('asd20@asd.com', 'Presentación de documental "Sur"', 'film', 'FREE', NULL::text, NULL::text, 5, 5, 40, NULL::text, 'Cine Teatro Córdoba, Córdoba', 'Proyección y charla con el equipo realizador.'),
  ('asd10@asd.com', 'Feria de representantes y talentos', 'other', 'PAY_AT_DOOR', NULL::text, NULL::text, 7, 8, 200, 'Sáb-Dom 11:00-20:00hs', 'Centro Cultural Konex, Buenos Aires', 'Encuentro entre agencias, castineras y talentos.'),
  ('asd4@asd.com', 'Clase abierta de actuación para cámara', 'workshop', 'FREE_WITH_RESERVATION', NULL::text, '+54 11 5555 0101', 14, 14, 30, 'Mié 18:30hs', 'Estudio Sur, Córdoba', NULL::text),
  ('asd@asd.com', 'Stand-up y microteatro', 'comedy', 'PAY_AT_DOOR', NULL::text, NULL::text, 15, 15, 15, 'Vie 22:00hs', 'Microteatro Palermo, Buenos Aires', 'Doble función: stand-up y microteatro.'),
  ('asd1@asd.com', 'Taller de escritura de monólogos', 'workshop', 'ONLINE', 'https://www.instagram.com', NULL::text, 18, 20, 80, 'Jue-Sáb 17:00hs', 'Espacio Dumont, Córdoba', 'Cómo escribir y defender un monólogo para audiciones.'),
  ('asd2@asd.com', 'Gala de premios del teatro off', 'cultural', 'PAY_AT_DOOR', NULL::text, NULL::text, 30, 30, 25, 'Sáb 21:00hs', 'Teatro Colón, Buenos Aires', 'Entrega de premios con cena show.'),
  ('asd20@asd.com', 'Residencia de dirección de actores', 'workshop', 'ONLINE', 'https://www.instagram.com', NULL::text, 30, 75, 150, NULL::text, 'Escuela de Dirección, Buenos Aires', 'Mismo inicio que la gala, termina mucho después.'),
  ('asd3@asd.com', 'Muestra de fin de año — Escuela de actores', 'dance', 'FREE', NULL::text, NULL::text, 45, 47, 90, 'Vie-Dom 20:00hs', 'Escuela de Actores, Rosario', 'Muestras de egresados de la escuela.'),
  ('asd@asd.com', 'Casting abierto para teatro musical', 'musical', 'PAY_AT_DOOR', NULL::text, NULL::text, 90, 90, 3, 'Sáb 10:00hs', 'Teatro Gran Rex, Buenos Aires', NULL::text),
  ('asd@asd.com', 'Ciclo de jazz en vivo', 'music', 'PAY_AT_DOOR', NULL::text, NULL::text, 100, 102, 12, 'Jue-Sáb 22:00hs', 'Thelonious Club, Buenos Aires', 'Tres noches de jazz con músicos invitados.'),
  ('asd@asd.com', 'Taller de danza contemporánea', 'dance', 'ONLINE', 'https://www.instagram.com', NULL::text, 105, 107, 30, 'Vie-Dom 10:00hs', 'Estudio Ciclo, Buenos Aires', NULL::text),
  ('asd@asd.com', 'Varieté de circo a la gorra', 'circus', 'FREE', NULL::text, NULL::text, 110, 110, 45, NULL::text, 'Plaza Dorrego, Buenos Aires', 'Función al aire libre para toda la familia.'),
  ('asd@asd.com', 'Muestra de fotografía escénica', 'art', 'FREE_WITH_RESERVATION', NULL::text, '+54 11 5555 0102', 115, 130, 70, 'Todos los días 12:00-20:00hs', 'Centro Cultural Recoleta, Buenos Aires', 'Retratos de elencos argentinos.'),
  ('asd@asd.com', 'Estreno de "El Avaro"', 'theatre', 'PAY_AT_DOOR', NULL::text, NULL::text, 120, 150, 90, 'Mié a Dom 20:00hs', 'Teatro Regio, Buenos Aires', NULL::text),
  ('asd25@asd.com', 'Convocatoria abierta de productora', 'other', 'FREE', NULL::text, NULL::text, 120, 121, 48, 'Lun-Mar 10:00-17:00hs', 'Estudios Baires, Don Torcuato', 'Creado por un employer puro: aparece en su "Mis Eventos" aunque nunca usó el modo talent.'),
  ('asd@asd.com', 'Comedia musical infantil', 'musical', 'ONLINE', NULL::text, '+54 11 5555 0104', 125, 140, 110, 'Sáb-Dom 16:00hs', 'Teatro Astral, Buenos Aires', 'Funciones de fin de semana.'),
  ('asd@asd.com', 'Proyección de cortos de egresados', 'film', 'FREE', NULL::text, NULL::text, 135, 135, 130, 'Vie 19:00hs', 'Cine Lorca, Buenos Aires', NULL::text),
  ('asd@asd.com', 'Jornada de stand-up para principiantes', 'comedy', 'PAY_AT_DOOR', NULL::text, NULL::text, 145, 145, 160, NULL::text, 'Paseo La Plaza, Buenos Aires', 'Abierto a quien quiera probar su primer set.')
) AS v(owner_email, name, event_type, entry_access, ticket_url, reservation_phone, start_offset, end_offset, created_hours_ago, dates_info, location, description)
JOIN tmp_seed_user_ids u ON u.email = v.owner_email
JOIN public.event_type_option et ON et.string_code = 'sitemetadata.event_type.' || v.event_type
JOIN public.entry_access_option ao ON ao.string_code = 'sitemetadata.entry_access.' || lower(v.entry_access);

-- ------------------------------------------------------------
-- 4) Aplicaciones talent -> roles de castings PUBLISHED (draft no recibe applicants)
--    objetivo: entre 3 y 15 applicants por role (hasta 16 en los roles donde además aplica
--    asd@asd.com como parte de sus 15 aplicaciones garantizadas, ver más abajo)
-- ------------------------------------------------------------

CREATE TEMP TABLE tmp_applicant_talents ON COMMIT DROP AS
SELECT
  row_number() OVER (ORDER BY u.email) AS rn,
  u.email,
  tp.id AS talent_profile_id
FROM public.users u
JOIN public.talent_profile tp ON tp.user_id = u.id
WHERE u.email ~ '^asd[0-9]+@asd\.com$'
  AND u.email NOT IN (SELECT email FROM tmp_not_visible_talents)
ORDER BY u.email;

CREATE TEMP TABLE tmp_target_roles ON COMMIT DROP AS
SELECT
  row_number() OVER (ORDER BY r.casting_seq, r.role_pos) AS rn,
  r.casting_role_id
FROM tmp_created_roles r
WHERE r.status_code = 'sitemetadata.casting_status.published'
ORDER BY r.casting_seq, r.role_pos;

CREATE TEMP TABLE tmp_role_application_targets ON COMMIT DROP AS
SELECT
  tr.rn,
  tr.casting_role_id,
  (3 + ((tr.rn * 7) % 13))::int AS target_count
FROM tmp_target_roles tr;

CREATE TEMP TABLE tmp_role_applicants ON COMMIT DROP AS
SELECT
  rt.casting_role_id,
  at.talent_profile_id
FROM tmp_role_application_targets rt
JOIN LATERAL generate_series(1, rt.target_count) gs(slot) ON true
JOIN tmp_applicant_talents at
  ON at.rn = (((rt.rn * 17 + gs.slot * 11) % (SELECT COUNT(*) FROM tmp_applicant_talents)) + 1);

-- asd@asd.com (dual-mode: talent + employer) aplica a exactamente 1 role por cada casting
-- PUBLISHED distinto (15+ disponibles tras la expansión de asd@asd.com a 18 castings),
-- garantizando 15 aplicaciones a 15 castings diferentes para pruebas de talent-side.
INSERT INTO tmp_role_applicants (casting_role_id, talent_profile_id)
SELECT r.casting_role_id, tp.id
FROM (
  SELECT DISTINCT ON (r.casting_seq) r.casting_seq, r.casting_role_id
  FROM tmp_created_roles r
  WHERE r.status_code = 'sitemetadata.casting_status.published'
  ORDER BY r.casting_seq, r.role_pos
  LIMIT 15
) r
JOIN public.users u ON u.email = 'asd@asd.com'
JOIN public.talent_profile tp ON tp.user_id = u.id;

-- Application message pool
CREATE TEMP TABLE tmp_application_message_pool (
  idx int PRIMARY KEY,
  message text NOT NULL
) ON COMMIT DROP;

INSERT INTO tmp_application_message_pool (idx, message) VALUES
  (1, 'Me encantaría formar parte de este proyecto, tengo disponibilidad completa para las fechas indicadas.'),
  (2, 'Adjunto mi material de referencia. Cuento con experiencia previa en roles similares.'),
  (3, 'Aplicación demo generada por seed para validar tablero de postulantes.'),
  (4, 'Disponible para pruebas de cámara cuando lo requieran. Muchas gracias por la oportunidad.'),
  (5, 'Vi la convocatoria y me pareció una gran oportunidad para sumar a mi portfolio.'),
  (6, 'Postulación enviada con entusiasmo, quedo atento/a a cualquier consulta adicional.');

CREATE TEMP TABLE tmp_submission_notes_pool (
  idx int PRIMARY KEY,
  notes text NOT NULL
) ON COMMIT DROP;

INSERT INTO tmp_submission_notes_pool (idx, notes) VALUES
  (1, 'Submission demo para pruebas funcionales.'),
  (2, 'Material grabado especialmente para esta convocatoria.'),
  (3, 'Archivo de referencia, disponible material adicional a pedido.'),
  (4, 'Grabación realizada en casa, calidad de audio/video estándar.'),
  (5, 'Reel actualizado, incluye trabajos recientes.');

CREATE TEMP TABLE tmp_created_applications (
  id uuid NOT NULL,
  casting_role_id uuid NOT NULL,
  talent_profile_id uuid NOT NULL
) ON COMMIT DROP;

WITH inserted_apps AS (
  INSERT INTO public.casting_application (
    id, casting_role_id, talent_profile_id, casting_application_status_option_id, message,
    created_at, created_by, modified_at, modified_by, deleted
  )
  SELECT
    gen_random_uuid(),
    ra.casting_role_id,
    ra.talent_profile_id,
    sao.id,
    amp.message,
    NOW(), 'SEED_DEMO', NOW(), 'SEED_DEMO', false
  FROM tmp_role_applicants ra
  JOIN public.casting_application_status_option sao
    ON sao.string_code = 'sitemetadata.application_status.blank'
  JOIN tmp_application_message_pool amp
    ON amp.idx = ((abs(hashtext(ra.talent_profile_id::text || ':' || ra.casting_role_id::text || ':message')) % 6) + 1)
  RETURNING id, casting_role_id, talent_profile_id
)
INSERT INTO tmp_created_applications (id, casting_role_id, talent_profile_id)
SELECT id, casting_role_id, talent_profile_id
FROM inserted_apps;

-- Requirement submissions para cada aplicación (audio/video URL SIN CAMBIOS; notes con variedad)
INSERT INTO public.casting_application_requirement_submission (
  id, application_id, casting_role_id, audio_url, video_url, notes,
  created_at, created_by, modified_at, modified_by, deleted
)
SELECT
  gen_random_uuid(),
  a.id,
  cr.id,
  CASE WHEN cr.requires_audio THEN 'https://www.youtube.com/watch?v=bhagN-pes9Q' ELSE NULL END,
  CASE WHEN cr.requires_video THEN 'https://www.youtube.com/watch?v=bhagN-pes9Q' ELSE NULL END,
  snp.notes,
  NOW(), 'SEED_DEMO', NOW(), 'SEED_DEMO', false
FROM tmp_created_applications a
JOIN public.casting_role cr ON cr.id = a.casting_role_id
JOIN tmp_submission_notes_pool snp
  ON snp.idx = ((abs(hashtext(a.id::text || ':notes')) % 5) + 1);


-- ------------------------------------------------------------
-- 5) Validaciones fuertes post-seed
-- ------------------------------------------------------------
IF (
  SELECT COUNT(*)
  FROM public.events e
  JOIN tmp_seed_user_ids u ON u.user_id = e.user_id
  WHERE e.deleted = false
) <> 37 THEN
  RAISE EXCEPTION 'Seed inválido: cantidad de events seed distinta de 37';
END IF;

IF (
  SELECT COUNT(*) FILTER (WHERE e.end_date < v_today)
  FROM public.events e
  JOIN tmp_seed_user_ids u ON u.user_id = e.user_id
  WHERE e.deleted = false
) <> 8 THEN
  RAISE EXCEPTION 'Seed inválido: events terminados esperados (8) no coinciden';
END IF;

IF (
  SELECT COUNT(*) FILTER (WHERE e.start_date <= v_today AND e.end_date >= v_today)
  FROM public.events e
  JOIN tmp_seed_user_ids u ON u.user_id = e.user_id
  WHERE e.deleted = false
) <> 7 THEN
  RAISE EXCEPTION 'Seed inválido: events en curso esperados (7) no coinciden';
END IF;

IF (
  SELECT COUNT(*) FILTER (WHERE e.start_date > v_today)
  FROM public.events e
  JOIN tmp_seed_user_ids u ON u.user_id = e.user_id
  WHERE e.deleted = false
) <> 22 THEN
  RAISE EXCEPTION 'Seed inválido: events futuros esperados (22) no coinciden';
END IF;

-- "Mis Eventos" (GET /events/mine): mismos filtros de visibilidad que el catálogo, acotados al user.
IF (
  SELECT COUNT(*)
  FROM public.events e
  JOIN public.users u ON u.id = e.user_id
  WHERE u.email = 'asd@asd.com' AND e.deleted = false AND e.end_date >= v_today
) <> 11 THEN
  RAISE EXCEPTION 'Seed inválido: asd@asd.com debe tener 11 events visibles en Mis Eventos (más de una página)';
END IF;

IF (
  SELECT COUNT(*)
  FROM public.events e
  JOIN public.users u ON u.id = e.user_id
  WHERE u.email = 'asd25@asd.com' AND e.deleted = false AND e.end_date >= v_today
) <> 1 THEN
  RAISE EXCEPTION 'Seed inválido: asd25 (employer puro) debe tener 1 event visible en Mis Eventos';
END IF;

IF EXISTS (
  SELECT 1
  FROM public.events e
  JOIN public.users u ON u.id = e.user_id
  WHERE u.email = 'asd5@asd.com'
) THEN
  RAISE EXCEPTION 'Seed inválido: asd5 no debe tener events (estado vacío de Mis Eventos)';
END IF;

-- Cada tipo de evento (sitemetadata.event_type) debe usarse al menos una vez.
IF (
  SELECT COUNT(DISTINCT e.event_type_option_id)
  FROM public.events e
  JOIN tmp_seed_user_ids u ON u.user_id = e.user_id
) <> (SELECT COUNT(*) FROM public.event_type_option WHERE deleted = false) THEN
  RAISE EXCEPTION 'Seed inválido: events seed no cubren todos los tipos de evento';
END IF;

-- Cada evento seed usa el placeholder de su tipo (V65) y todo ticket_url es http(s), como exige la API.
IF EXISTS (
  SELECT 1
  FROM public.events e
  JOIN tmp_seed_user_ids u ON u.user_id = e.user_id
  JOIN public.event_type_option et ON et.id = e.event_type_option_id
  WHERE e.image_url IS DISTINCT FROM et.placeholder_image_url
     OR (e.ticket_url IS NOT NULL AND e.ticket_url !~ '^https?://')
) THEN
  RAISE EXCEPTION 'Seed inválido: events seed deben usar el placeholder de su tipo y ticket_url http(s)';
END IF;

-- dates_info y description son opcionales: el seed debe incluir eventos con y sin ellos.
IF (
  SELECT COUNT(*) FILTER (WHERE e.dates_info IS NULL)
  FROM public.events e
  JOIN tmp_seed_user_ids u ON u.user_id = e.user_id
  WHERE e.deleted = false
) NOT BETWEEN 1 AND 36 THEN
  RAISE EXCEPTION 'Seed inválido: events seed deben mezclar con y sin dates_info';
END IF;

IF (
  SELECT COUNT(*) FILTER (WHERE e.description IS NULL)
  FROM public.events e
  JOIN tmp_seed_user_ids u ON u.user_id = e.user_id
  WHERE e.deleted = false
) NOT BETWEEN 1 AND 36 THEN
  RAISE EXCEPTION 'Seed inválido: events seed deben mezclar con y sin description';
END IF;

-- Gratis con reserva y Pago online llevan exactamente un contacto (ticket_url o reservation_phone); el resto
-- ninguno. La base solo impide los dos juntos (V66): el resto se valida acá para el seed, igual que la API.
IF (
  SELECT COUNT(*)
  FROM public.events e
  JOIN public.entry_access_option ao ON ao.id = e.entry_access_option_id
  JOIN tmp_seed_user_ids u ON u.user_id = e.user_id
  WHERE e.deleted = false
    AND (ao.string_code IN ('sitemetadata.entry_access.free_with_reservation', 'sitemetadata.entry_access.online'))
        <> (e.ticket_url IS NOT NULL OR e.reservation_phone IS NOT NULL)
) <> 0 THEN
  RAISE EXCEPTION 'Seed inválido: solo Gratis con reserva y Pago online llevan link o teléfono de reserva';
END IF;

IF (
  SELECT COUNT(DISTINCT e.entry_access_option_id)
  FROM public.events e
  JOIN tmp_seed_user_ids u ON u.user_id = e.user_id
  WHERE e.deleted = false
) <> (SELECT COUNT(*) FROM public.entry_access_option WHERE deleted = false) THEN
  RAISE EXCEPTION 'Seed inválido: events seed no cubren todos los tipos de acceso';
END IF;

-- Cada acceso con reserva debe tener eventos con link y con teléfono, para probar los dos medios.
IF EXISTS (
  SELECT 1
  FROM public.entry_access_option ao
  WHERE ao.string_code IN ('sitemetadata.entry_access.free_with_reservation', 'sitemetadata.entry_access.online')
    AND NOT EXISTS (
      SELECT 1 FROM public.events e JOIN tmp_seed_user_ids u ON u.user_id = e.user_id
      WHERE e.deleted = false AND e.entry_access_option_id = ao.id AND e.ticket_url IS NOT NULL
    )
     OR ao.string_code IN ('sitemetadata.entry_access.free_with_reservation', 'sitemetadata.entry_access.online')
    AND NOT EXISTS (
      SELECT 1 FROM public.events e JOIN tmp_seed_user_ids u ON u.user_id = e.user_id
      WHERE e.deleted = false AND e.entry_access_option_id = ao.id AND e.reservation_phone IS NOT NULL
    )
) THEN
  RAISE EXCEPTION 'Seed inválido: Gratis con reserva y Pago online deben tener eventos con link y con teléfono';
END IF;

IF (SELECT COUNT(*) FROM public.users WHERE email = 'asd@asd.com') <> 1 THEN
  RAISE EXCEPTION 'Seed inválido: asd@asd.com no quedó en estado esperado';
END IF;

IF (SELECT COUNT(*) FROM public.users WHERE email ~ '^asd[0-9]+@asd\.com$') <> 30 THEN
  RAISE EXCEPTION 'Seed inválido: cantidad de usuarios incrementales distinta de 30';
END IF;

IF (
  SELECT COUNT(*)
  FROM public.employer_basic_info ebi
  JOIN public.employer_profile ep ON ep.id = ebi.employer_profile_id
  JOIN public.users u ON u.id = ep.user_id
  WHERE u.email IN ('asd@asd.com', 'asd10@asd.com', 'asd20@asd.com')
    AND ebi.company_name IS NOT NULL
) <> 3 THEN
  RAISE EXCEPTION 'Seed inválido: no se completaron los 3 employer personas esperados';
END IF;

IF (
  SELECT COUNT(*)
  FROM public.casting c
  WHERE c.employer_profile_id IN (SELECT employer_profile_id FROM tmp_casting_employers)
) <> 22 THEN
  RAISE EXCEPTION 'Seed inválido: cantidad de castings distinta de 22 (18 asd@asd.com + 2 asd10 + 2 asd20)';
END IF;

IF (SELECT COUNT(DISTINCT c.employer_profile_id) FROM public.casting c WHERE c.employer_profile_id IN (SELECT employer_profile_id FROM tmp_casting_employers)) <> 3 THEN
  RAISE EXCEPTION 'Seed inválido: los 22 castings no están distribuidos entre los 3 employers';
END IF;

IF (
  SELECT COUNT(DISTINCT c.casting_status_option_id)
  FROM public.casting c
  WHERE c.employer_profile_id IN (SELECT employer_profile_id FROM tmp_casting_employers)
) < 5 THEN
  RAISE EXCEPTION 'Seed inválido: no están representados los 5 casting_status (draft/published/paused/closed/archived)';
END IF;

IF (
  SELECT COUNT(*)
  FROM public.casting_role cr
  JOIN public.casting c ON c.id = cr.casting_id
  WHERE c.employer_profile_id IN (SELECT employer_profile_id FROM tmp_casting_employers)
) <> 110 THEN
  RAISE EXCEPTION 'Seed inválido: cantidad de roles distinta de 110 (22 castings x 5 roles)';
END IF;

IF EXISTS (
  SELECT 1
  FROM (
    SELECT
      ca.casting_role_id,
      COUNT(*)::int AS applicant_count
    FROM public.casting_application ca
    JOIN public.casting_role cr ON cr.id = ca.casting_role_id
    JOIN public.casting c ON c.id = cr.casting_id
    WHERE c.employer_profile_id IN (SELECT employer_profile_id FROM tmp_casting_employers)
      AND c.casting_status_option_id IN (
        SELECT id FROM public.casting_status_option WHERE string_code = 'sitemetadata.casting_status.published'
      )
    GROUP BY ca.casting_role_id
  ) per_role
  -- Límite superior 16 (no 15): el primer role de cada casting published puede recibir 1
  -- aplicación adicional garantizada de asd@asd.com (talent dual-mode) por encima del target
  -- pseudo-aleatorio de 3..15 ya asignado.
  WHERE per_role.applicant_count < 3 OR per_role.applicant_count > 16
) THEN
  RAISE EXCEPTION 'Seed inválido: existe al menos un role de casting published fuera del rango de applicants (3..16)';
END IF;

IF (
  SELECT COUNT(*)
  FROM public.casting_application ca
  JOIN public.casting_role cr ON cr.id = ca.casting_role_id
  JOIN public.casting c ON c.id = cr.casting_id
  WHERE c.employer_profile_id IN (SELECT employer_profile_id FROM tmp_casting_employers)
    AND c.casting_status_option_id IN (
      SELECT id FROM public.casting_status_option WHERE string_code = 'sitemetadata.casting_status.draft'
    )
) <> 0 THEN
  RAISE EXCEPTION 'Seed inválido: existen aplicaciones para roles de castings draft (no deberían tener applicants)';
END IF;

-- asd@asd.com (talent dual-mode): exactamente 15 aplicaciones, a 15 castings distintos.
IF (
  SELECT COUNT(*)
  FROM public.casting_application ca
  JOIN public.talent_profile tp ON tp.id = ca.talent_profile_id
  JOIN public.users u ON u.id = tp.user_id
  WHERE u.email = 'asd@asd.com'
) <> 15 THEN
  RAISE EXCEPTION 'Seed inválido: asd@asd.com (talent) no quedó con exactamente 15 aplicaciones';
END IF;

IF (
  SELECT COUNT(DISTINCT c.id)
  FROM public.casting_application ca
  JOIN public.casting_role cr ON cr.id = ca.casting_role_id
  JOIN public.casting c ON c.id = cr.casting_id
  JOIN public.talent_profile tp ON tp.id = ca.talent_profile_id
  JOIN public.users u ON u.id = tp.user_id
  WHERE u.email = 'asd@asd.com'
) <> 15 THEN
  RAISE EXCEPTION 'Seed inválido: las 15 aplicaciones de asd@asd.com (talent) no corresponden a 15 castings distintos';
END IF;

IF (
  SELECT COUNT(*)
  FROM public.casting_application ca
  JOIN public.casting_role cr ON cr.id = ca.casting_role_id
  JOIN public.casting c ON c.id = cr.casting_id
  WHERE c.employer_profile_id IN (SELECT employer_profile_id FROM tmp_casting_employers)
) <> (
  -- +15 por las aplicaciones garantizadas de asd@asd.com (talent dual-mode), que no forman
  -- parte del target pseudo-aleatorio por role calculado en tmp_role_application_targets.
  (SELECT COALESCE(SUM(target_count), 0) FROM tmp_role_application_targets) + 15
) THEN
  RAISE EXCEPTION 'Seed inválido: cantidad total de aplicaciones no coincide con el target generado por role + 15 de asd@asd.com';
END IF;

IF (
  SELECT COUNT(*)
  FROM public.legal_acceptances la
  JOIN public.legal_documents ld ON ld.id = la.legal_document_id
  JOIN public.users u ON u.id = la.user_id
  WHERE (u.email = 'asd@asd.com' OR u.email ~ '^asd[0-9]+@asd\.com$')
    AND ld.type IN ('TERMS', 'PRIVACY')
) <> 62 THEN
  RAISE EXCEPTION 'Seed inválido: aceptaciones legales esperadas para usuarios demo (62) no coinciden';
END IF;

IF (
  SELECT COUNT(*)
  FROM public.talent_media tm
  JOIN public.talent_profile tp ON tp.id = tm.talent_profile_id
  JOIN public.users u ON u.id = tp.user_id
  WHERE u.email ~ '^asd[0-9]+@asd\.com$'
    AND (tm.headshot_image_url IS NULL OR tm.full_body_image_url IS NULL)
) <> (SELECT COUNT(*) FROM tmp_not_visible_talents) THEN
  RAISE EXCEPTION 'Seed inválido: talents sin fotos obligatorias distintos de tmp_not_visible_talents (asd25..asd29)';
END IF;

IF (
  SELECT COUNT(*)
  FROM public.email_deliveries ed
  JOIN tmp_seed_user_ids t ON t.user_id = ed.user_id
) <> (SELECT COUNT(*) FROM tmp_email_personas WHERE welcome_sent_days_ago IS NOT NULL)
  OR (SELECT COUNT(*) FROM public.users u JOIN tmp_seed_user_ids t ON t.user_id = u.id WHERE u.marketing_emails_unsubscribed_at IS NOT NULL) <> (SELECT COUNT(*) FROM tmp_email_personas WHERE unsubscribed)
  OR (SELECT COUNT(*) FROM public.users u JOIN tmp_seed_user_ids t ON t.user_id = u.id WHERE u.suspended) <> (SELECT COUNT(*) FROM tmp_email_personas WHERE suspended)
THEN
  RAISE EXCEPTION 'Seed inválido: personas de emails masivos (envíos previos / baja / suspensión) no quedaron como se esperaba';
END IF;

IF EXISTS (
  SELECT 1
  FROM public.casting_application ca
  JOIN public.talent_profile tp ON tp.id = ca.talent_profile_id
  JOIN public.users u ON u.id = tp.user_id
  WHERE u.email IN (SELECT email FROM tmp_not_visible_talents)
) THEN
  RAISE EXCEPTION 'Seed inválido: talents no visibles en catálogo con aplicaciones';
END IF;

IF (
  SELECT COUNT(DISTINCT tbi.gender_id)
  FROM public.talent_basic_info tbi
  JOIN public.talent_profile tp ON tp.id = tbi.talent_profile_id
  JOIN public.users u ON u.id = tp.user_id
  WHERE u.email ~ '^asd[0-9]+@asd\.com$'
) < 4 THEN
  RAISE EXCEPTION 'Seed inválido: variedad de gender insuficiente entre talents seed';
END IF;

IF (
  SELECT COUNT(*)
  FROM public.talent_characteristics tc
  JOIN public.talent_profile tp ON tp.id = tc.talent_profile_id
  JOIN public.users u ON u.id = tp.user_id
  WHERE u.email ~ '^asd[0-9]+@asd\.com$'
    AND (tc.ethnicity_id IS NULL OR tc.hair_color_id IS NULL OR tc.eye_color_id IS NULL OR tc.diet_option_id IS NULL)
) <> 0 THEN
  RAISE EXCEPTION 'Seed inválido: existen talent_characteristics con ethnicity/hair_color/eye_color/diet sin completar';
END IF;

IF (
  SELECT COUNT(*)
  FROM public.talent_education te
  JOIN public.talent_profile tp ON tp.id = te.talent_profile_id
  JOIN public.users u ON u.id = tp.user_id
  WHERE u.email ~ '^asd[0-9]+@asd\.com$'
) <> (30 * 6) THEN
  RAISE EXCEPTION 'Seed inválido: cantidad de talent_education distinta de 180 (30 talents x 6 c/u)';
END IF;

IF (
  SELECT COUNT(*)
  FROM public.talent_credit tc
  JOIN public.talent_profile tp ON tp.id = tc.talent_profile_id
  JOIN public.users u ON u.id = tp.user_id
  WHERE u.email ~ '^asd[0-9]+@asd\.com$'
) <> (30 * 6) THEN
  RAISE EXCEPTION 'Seed inválido: cantidad de talent_credit distinta de 180 (30 talents x 6 c/u)';
END IF;

END;
$proc$;

BEGIN;
CALL public.seed_demo_30_users_3_employers();
COMMIT;

DROP PROCEDURE public.seed_demo_30_users_3_employers();
