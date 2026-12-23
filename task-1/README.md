
# Placement Portal – AWS Platform Engineering Design

## Overview

This repository contains the proposed AWS deployment,
CI/CD pipeline, PostgreSQL schema and monitoring plan
for a college placement portal.

## Deliverables

| File | Description |
|---|---|
| 01-aws-architecture.md | AWS architecture and network design |
| 02-cicd-architecture.md | Successful release and rollback diagrams |
| 02-cicd-pipeline.yml | Proposed GitHub Actions pipeline |
| 03-applications.sql | PostgreSQL schema and queries |
| 04-monitoring-plan.md | Metrics, alarms and logging strategy |

## Database Backup and Restore Testing

The database restore process will be tested in a
separate test environment.

1. Create a backup of the PostgreSQL database.
2. Create a separate test database.
3. Restore the backup into the test database.
4. Verify that the applications table and its
   constraints exist.
5. Compare record counts and sample records
   against the original database.
6. Execute the query for the latest 20 applications.
7. Attempt to insert a duplicate student ID and job ID
   combination and verify that the unique constraint
   prevents duplication.
8. Record the restoration time and verify that
   the restored database is usable.

Production data will not be overwritten during
restore testing.

## Important Notes

This repository contains design documentation
and proposed configuration templates.

No live AWS infrastructure has been deployed.

The CI/CD workflow contains explicitly identified
pseudocode and requires environment-specific
configuration and testing.

## Security

No credentials, passwords, access keys or
personal student information are included.
