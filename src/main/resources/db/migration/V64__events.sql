-- Events module (AI-92): events owned by a user (any mode), shown in a public catalog.
-- Entry access and event type are sitemetadata (DB-driven options, like proposal_type_option).
-- The "ticket_url only for ONLINE access" rule cannot be expressed against another table: it is enforced
-- by the Event entity validation (ck_events_ticket_url_not_blank only rejects blank values).

CREATE TABLE entry_access_option (
  id                   uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  string_code          varchar(255) NOT NULL,
  category_string_code varchar(255) NOT NULL,
  created_at           timestamp NOT NULL DEFAULT now(),
  created_by           varchar(255) NOT NULL DEFAULT 'SYSTEM',
  modified_at          timestamp NOT NULL DEFAULT now(),
  modified_by          varchar(255) NOT NULL DEFAULT 'SYSTEM',
  deleted              boolean NOT NULL DEFAULT false
);

CREATE UNIQUE INDEX ux_entry_access_option_string_code
  ON entry_access_option (string_code);

CREATE INDEX idx_entry_access_option_category
  ON entry_access_option (category_string_code);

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
  (gen_random_uuid(), 'sitemetadata.entry_access.free',        'sitemetadata.entry_access', NOW(), 'SYSTEM', NOW(), 'SYSTEM', false),
  (gen_random_uuid(), 'sitemetadata.entry_access.pay_at_door', 'sitemetadata.entry_access', NOW(), 'SYSTEM', NOW(), 'SYSTEM', false),
  (gen_random_uuid(), 'sitemetadata.entry_access.online',      'sitemetadata.entry_access', NOW(), 'SYSTEM', NOW(), 'SYSTEM', false);

CREATE TABLE event_type_option (
  id                   uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  string_code          varchar(255) NOT NULL,
  category_string_code varchar(255) NOT NULL,
  created_at           timestamp NOT NULL DEFAULT now(),
  created_by           varchar(255) NOT NULL DEFAULT 'SYSTEM',
  modified_at          timestamp NOT NULL DEFAULT now(),
  modified_by          varchar(255) NOT NULL DEFAULT 'SYSTEM',
  deleted              boolean NOT NULL DEFAULT false
);

CREATE UNIQUE INDEX ux_event_type_option_string_code
  ON event_type_option (string_code);

CREATE INDEX idx_event_type_option_category
  ON event_type_option (category_string_code);

-- created_at is staggered because the options are listed by creation order ("other" last).
INSERT INTO event_type_option (
  id,
  string_code,
  category_string_code,
  created_at,
  created_by,
  modified_at,
  modified_by,
  deleted
)
SELECT gen_random_uuid(), 'sitemetadata.event_type.' || t.code, 'sitemetadata.event_type',
       NOW() + make_interval(secs => t.position), 'SYSTEM', NOW(), 'SYSTEM', false
FROM (VALUES
  (1, 'theatre'),
  (2, 'music'),
  (3, 'comedy'),
  (4, 'dance'),
  (5, 'film'),
  (6, 'musical'),
  (7, 'art'),
  (8, 'workshop'),
  (9, 'cultural'),
  (10, 'circus'),
  (11, 'other')
) AS t(position, code);

CREATE TABLE events (
  id                     uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id                uuid NOT NULL REFERENCES users (id),
  slug                   varchar(32) NOT NULL,
  name                   varchar(120) NOT NULL,
  image_url              text NOT NULL,
  event_type_option_id   uuid NOT NULL,
  entry_access_option_id uuid NOT NULL,
  ticket_url             text NULL,
  start_date             date NOT NULL,
  end_date               date NOT NULL,
  dates_info             varchar(500) NULL,
  location               varchar(255) NOT NULL,
  description            text NULL,
  created_at             timestamp NULL DEFAULT now(),
  created_by             varchar(255) NULL,
  modified_at            timestamp NULL DEFAULT now(),
  modified_by            varchar(255) NULL,
  deleted                boolean NOT NULL DEFAULT false,
  CONSTRAINT fk_events_event_type_option FOREIGN KEY (event_type_option_id) REFERENCES event_type_option (id),
  CONSTRAINT fk_events_entry_access_option FOREIGN KEY (entry_access_option_id) REFERENCES entry_access_option (id),
  CONSTRAINT ck_events_date_range CHECK (end_date >= start_date),
  CONSTRAINT ck_events_name_not_blank CHECK (btrim(name) <> ''),
  CONSTRAINT ck_events_image_url_not_blank CHECK (btrim(image_url) <> ''),
  CONSTRAINT ck_events_location_not_blank CHECK (btrim(location) <> ''),
  CONSTRAINT ck_events_ticket_url_not_blank CHECK (ticket_url IS NULL OR btrim(ticket_url) <> '')
);

CREATE UNIQUE INDEX ux_events_slug
  ON events (slug);

CREATE INDEX idx_events_user_id
  ON events (user_id);

CREATE INDEX idx_events_event_type_option_id
  ON events (event_type_option_id);

CREATE INDEX idx_events_dates
  ON events (end_date, start_date)
  WHERE deleted = false;
