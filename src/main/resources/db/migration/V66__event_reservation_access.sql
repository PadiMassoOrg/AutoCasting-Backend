-- Events (AI-92): "free with reservation" access, and reservations by phone besides the web link.
-- Free with reservation and online payment need one contact: ticket_url (web) or reservation_phone (phone/WhatsApp).
-- That rule depends on entry_access_option, so it is enforced by the Event entity validation; the database only
-- keeps the two contacts from being set together.

INSERT INTO entry_access_option (
  id,
  string_code,
  category_string_code,
  created_at,
  created_by,
  modified_at,
  modified_by,
  deleted
)
VALUES
  (gen_random_uuid(), 'sitemetadata.entry_access.free_with_reservation', 'sitemetadata.entry_access', NOW(), 'SYSTEM', NOW(), 'SYSTEM', false);

-- created_at is staggered because the options are listed by creation order: free, free with reservation,
-- pay at door, online.
UPDATE entry_access_option o
SET created_at = NOW() + make_interval(secs => m.position),
    modified_at = NOW()
FROM (VALUES
  (1, 'free'),
  (2, 'free_with_reservation'),
  (3, 'pay_at_door'),
  (4, 'online')
) AS m(position, code)
WHERE o.string_code = 'sitemetadata.entry_access.' || m.code;

ALTER TABLE events
  ADD COLUMN reservation_phone varchar(30) NULL,
  ADD CONSTRAINT ck_events_reservation_phone_not_blank CHECK (reservation_phone IS NULL OR btrim(reservation_phone) <> ''),
  ADD CONSTRAINT ck_events_single_reservation_contact CHECK (ticket_url IS NULL OR reservation_phone IS NULL);
