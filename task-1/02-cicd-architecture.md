
# Task 1 – CI/CD Architecture

## Successful Release Flow

```mermaid
flowchart TD
    A[Developer commits code] --> B[GitHub Repository]
    B --> C[GitHub Actions Trigger]
    C --> D[Checkout Source Code]
    D --> E[Run Unit Tests]
    E --> F{Tests Pass?}

    F -->|No| X[Stop Pipeline and Notify]
    F -->|Yes| G[Build Docker Image]

    G --> H[Tag Image with Commit SHA]
    H --> I[Push Image to Amazon ECR]
    I --> J[Deploy to Staging ECS]
    J --> K[Staging Health Check]

    K --> L{Health Check Pass?}
    L -->|No| X
    L -->|Yes| M[Deploy to Production ECS]

    M --> N[Production Health Check]
    N --> O{Healthy?}

    O -->|Yes| P[Release Successful]
    O -->|No| Q[Rollback to Previous Image]
    Q --> R[Verify Previous Version]
    R --> S[Notify Team]
```

## Rollback Flow

```mermaid
flowchart TD
    A[New Image Deployed] --> B[Health Check Fails]
    B --> C[Stop Release]
    C --> D[Retrieve Previous Known-Good Image Digest]
    D --> E[Update ECS Service to Previous Image]
    E --> F[Wait for ECS Service Stability]
    F --> G[Verify Health Check]
    G --> H{Previous Version Healthy?}
    H -->|Yes| I[Rollback Complete]
    H -->|No| J[Escalate Incident]
```

## Pipeline Stages

1. Source: Developer pushes a commit.
2. Testing: Run automated unit tests.
3. Build: Create a Docker image.
4. Registry: Push immutable image to Amazon ECR.
5. Staging: Deploy new image to staging ECS service.
6. Validation: Perform application health checks.
7. Production: Deploy the validated image.
8. Monitoring: Verify application health.
9. Rollback: Restore the previous known-good image if health checks fail.

## Security

- GitHub Actions uses OIDC to assume an IAM deployment role.
- No permanent AWS access keys are stored in the repository.
- Use immutable image tags and preferably record image digests.
- Restrict production deployment permissions.
- Store secrets in GitHub Actions secrets or AWS Secrets Manager.

## Pseudocode

IF tests fail:
    STOP pipeline

BUILD and PUSH image

DEPLOY image to staging

IF staging health check fails:
    STOP pipeline

DEPLOY image to production

IF production health check fails:
    DEPLOY previous known-good image
    VERIFY rollback
ELSE:
    MARK release successful

## Untested Steps

This is a proposed pipeline design. Actual execution requires:
- AWS account and configured ECS clusters.
- ECR repositories.
- GitHub OIDC IAM role.
- Staging and production environments.
- Application Dockerfile and health endpoint.
- Configured environment variables and deployment permissions.

The YAML workflow is a template and must be validated in a test repository before production use.
