-- Creates the schema for the database
-- Applied by ingest on every run; safe to rerun because every statement uses IF NOT EXISTS
CREATE TABLE IF NOT EXISTS players (
    mlbam_id INT PRIMARY KEY,
    first_name VARCHAR(255) NOT NULL,
    last_name VARCHAR(255) NOT NULL,
    bbref_id VARCHAR(255) NULL,
    fangraphs_id INT NULL,
    retrosheet_id VARCHAR(255) NULL,
    first_season SMALLINT NULL,
    last_season SMALLINT NULL
);

CREATE TABLE IF NOT EXISTS pitches (
    game_pk INT NOT NULL,
    at_bat_number INT NOT NULL,
    pitch_number INT NOT NULL,
    game_date DATE NOT NULL,
    game_type VARCHAR(255) NOT NULL,
    pitcher_id INT NOT NULL,
    pitch_type VARCHAR(255) NULL,
    release_speed NUMERIC(4,1) NULL,
    description VARCHAR(255) NOT NULL,
    FOREIGN KEY (pitcher_id) REFERENCES players(mlbam_id),
    CONSTRAINT pitches_pkey PRIMARY KEY (game_pk, at_bat_number, pitch_number)
);

CREATE INDEX IF NOT EXISTS pitches_pitcher_id_idx ON pitches(pitcher_id);

CREATE INDEX IF NOT EXISTS pitches_game_date_idx ON pitches(game_date);