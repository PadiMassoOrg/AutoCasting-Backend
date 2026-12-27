-- Default image of each event type, used when an event has no uploaded image (AI-92).
-- Five shared images live in profile-media-public/autocasting/events/ for every environment; several types reuse one.

ALTER TABLE event_type_option
  ADD COLUMN placeholder_image_url text;

UPDATE event_type_option o
SET placeholder_image_url =
      'https://savubzaypraqdehudynb.supabase.co/storage/v1/object/public/profile-media-public/autocasting/events/' || m.file || '.webp',
    modified_at = now()
FROM (VALUES
  ('theatre',  'stage'),
  ('music',    'guitar'),
  ('comedy',   'microphone'),
  ('dance',    'stage'),
  ('film',     'cinema'),
  ('musical',  'stage'),
  ('art',      'book'),
  ('workshop', 'book'),
  ('cultural', 'book'),
  ('circus',   'stage'),
  ('other',    'microphone')
) AS m(code, file)
WHERE o.string_code = 'sitemetadata.event_type.' || m.code;

ALTER TABLE event_type_option
  ALTER COLUMN placeholder_image_url SET NOT NULL;
