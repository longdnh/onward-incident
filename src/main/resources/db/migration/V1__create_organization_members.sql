-- Read model of Account's memberships (onward-be docs/en/incident-service.md, 4.1 and 4.2). Written only by the
-- membership.changed consumer and the snapshot loader, never by an Incident use case. One row per
-- (organization, user), like Account: a removed member keeps the row with status REMOVED, so a late or
-- duplicated event can be compared against updated_at instead of resurrecting a deleted row.
CREATE TABLE organization_members (
    organization_id uuid NOT NULL,
    user_id uuid NOT NULL,
    membership_id uuid NOT NULL,
    email varchar(254) NOT NULL,
    role varchar(32) NOT NULL,
    status varchar(32) NOT NULL,
    -- Account's updated_at, copied as is: the version of this row. The consumer applies an event only if its
    -- updatedAt is not older than this, which makes duplicates and out-of-order delivery harmless.
    updated_at timestamptz NOT NULL,

    CONSTRAINT pk_organization_members PRIMARY KEY (organization_id, user_id),
    CONSTRAINT uq_organization_members_membership UNIQUE (membership_id),
    CONSTRAINT ck_organization_members_role CHECK (role IN ('OWNER', 'ADMIN', 'MEMBER')),
    CONSTRAINT ck_organization_members_status CHECK (status IN ('ACTIVE', 'REMOVED'))
);
