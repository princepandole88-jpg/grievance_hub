BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "grievance" (
    "id" bigserial PRIMARY KEY,
    "title" text NOT NULL,
    "description" text NOT NULL,
    "category" text NOT NULL,
    "level" text NOT NULL,
    "status" text NOT NULL,
    "studentName" text NOT NULL,
    "studentRollNo" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL,
    "updatedAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "grievance_status_idx" ON "grievance" USING btree ("status");
CREATE INDEX "grievance_level_idx" ON "grievance" USING btree ("level");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "grievance_note" (
    "id" bigserial PRIMARY KEY,
    "grievanceId" bigint NOT NULL,
    "authorName" text NOT NULL,
    "authorRole" text NOT NULL,
    "note" text NOT NULL,
    "actionType" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "grievance_note_grievance_idx" ON "grievance_note" USING btree ("grievanceId");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "grievance_note"
    ADD CONSTRAINT "grievance_note_fk_0"
    FOREIGN KEY("grievanceId")
    REFERENCES "grievance"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR grievance_hub
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('grievance_hub', '20261225182041955', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261225182041955', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();


COMMIT;
