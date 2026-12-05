-- +goose up

-- TODO: set on delete params
-- TODO: change school domains to references if possible


CREATE TABLE users
(
    user_id       uuid PRIMARY KEY      DEFAULT uuidv7(),
    first_name    TEXT         NOT NULL,
    last_name     TEXT         NOT NULL,
    email         VARCHAR(100) NOT NULL UNIQUE,
    school_domain VARCHAR(100) NOT NULL,
    created_at    timestamptz  NOT NULL DEFAULT NOW()
);

CREATE TABLE clubs
(
    club_id       uuid PRIMARY KEY DEFAULT uuidv7(),
    display_name  VARCHAR(120) NOT NULL,
    school_domain VARCHAR(100) NOT NULL, -- todo: can this be a stable reference?
    description   VARCHAR(500)
);

CREATE TABLE club_users
(
    club_id    uuid REFERENCES clubs (club_id) ON DELETE CASCADE,
    user_id    uuid REFERENCES users (user_id) ON DELETE CASCADE,
    PRIMARY KEY (club_id, user_id),
    updated_at timestamptz NOT NULL DEFAULT NOW()
);

CREATE TYPE event_status AS ENUM ('PLANNED','RESCHEDULED','CANCELED');
CREATE TYPE rsvp_status AS ENUM ('ACCEPTED','DECLINED');
CREATE TYPE event_source AS ENUM ('THE_VIEW','CLUB_SUBMISSION','USER_SUBMISSION');

CREATE TABLE event_categories
(
    id           INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, -- maybe this should be a varchar
    display_name VARCHAR(100) NOT NULL DEFAULT ''
);

CREATE TABLE event_tags -- todo: does this really need to be a table? could we make this an array on an event column?
(
    id       INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    tag_name VARCHAR(100) NOT NULL
);

CREATE TABLE events
(
    event_id               UUID PRIMARY KEY      DEFAULT uuidv7(),
    name                   VARCHAR(255) NOT NULL,
    status                 event_status NOT NULL,
    school_domain          VARCHAR(255) NOT NULL,
    description            VARCHAR(500),
    location_display_name  VARCHAR(100),
    longitude              DECIMAL      NOT NULL,
    latitude               DECIMAL      NOT NULL,
    time_start             timestamptz  NOT NULL DEFAULT NOW(),
    rescheduled_time_start timestamptz           DEFAULT NULL,                                -- maybe this goes in metadata?
    time_end               timestamptz  NOT NULL DEFAULT NOW() + '2 hours',
    category               INT          REFERENCES event_categories (id) ON DELETE SET NULL,
    submitted_by           UUID         REFERENCES users (user_id) ON DELETE SET NULL,        -- even if an event is posted by a club, still record the user that posed it. for events from The View, it will be null
    hosted_by_club         uuid         REFERENCES clubs (club_id) ON DELETE SET NULL,
    hosted_by_user         uuid         REFERENCES users (user_id) ON DELETE SET NULL,
    is_public              BOOLEAN      NOT NULL DEFAULT FALSE,
    metadata               jsonb        NOT NULL DEFAULT '{}',                                -- things for the event detail view, like font, background color
    source                 event_source NOT NULL,
    created_at             timestamptz           DEFAULT NOW() NOT NULL,
    updated_at             timestamptz           DEFAULT NOW() NOT NULL,

    CONSTRAINT chk_hosted_by CHECK ((hosted_by_user IS NULL AND hosted_by_club IS NOT NULL) OR
                                    (hosted_by_user IS NOT NULL AND hosted_by_club IS NULL)), -- todo: fix this. the set nulls will break this i think
    CONSTRAINT chk_valid_start_end_time CHECK (time_end > time_start),
    CONSTRAINT chk_view_posting_no_user CHECK (source <> 'THE_VIEW' OR submitted_by IS NULL)
);

CREATE TABLE rsvps
(
    user_id    uuid REFERENCES users (user_id) ON DELETE CASCADE,
    event_id   uuid REFERENCES events (event_id) ON DELETE CASCADE,
    PRIMARY KEY (event_id, user_id),
    status     rsvp_status NOT NULL,
    created_at timestamptz NOT NULL DEFAULT NOW(),
    updated_at timestamptz NOT NULL DEFAULT NOW()
);

CREATE TABLE user_saved_events
(
    user_id    uuid REFERENCES users (user_id) ON DELETE CASCADE,
    event_id   uuid REFERENCES events (event_id) ON DELETE CASCADE,
    PRIMARY KEY (user_id, event_id),
    created_at TIMESTAMP NOT NULL DEFAULT NOW()
);


-- for notifications
CREATE TABLE user_club_follows
(
    user_id uuid REFERENCES users (user_id) ON DELETE CASCADE,
    club_id uuid REFERENCES clubs (club_id) ON DELETE CASCADE,
    PRIMARY KEY (user_id, club_id)
);

CREATE TABLE user_category_follows
(
    user_id     uuid REFERENCES users (user_id) ON DELETE CASCADE,
    category_id INT REFERENCES event_categories (id) ON DELETE CASCADE,
    PRIMARY KEY (user_id, category_id)
);

-- +goose down
DROP TABLE user_category_follows, user_club_follows, user_saved_events, rsvps, event_tags, event_categories, events, club_users, clubs, user_saved_events, users CASCADE;
DROP TYPE event_status, rsvp_status, event_source CASCADE;

