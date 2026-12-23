
# Task 2 – Delivery Queue Architecture

## Current architecture and proposed recovery

```mermaid
flowchart TD
    A[Incoming delivery notifications] --> B[SQS Main Queue]

    B --> C[Lambda Workers]

    C --> D[Partner API]

    D -->|Success| E[Notification processed]

    D -->|HTTP 429| F[Current handler catches error]

    F --> G[Immediately sends another copy to SQS]

    G --> B

    F --> H[Returns success for original message]

    H --> I[Original message treated as successful]

    subgraph Proposed Recovery
        J[Lambda receives message]
        K[Partner API call]
        L{Response status?}

        J --> K
        K --> L

        L -->|2xx| M[Mark message successful]

        L -->|429| N[Respect Retry-After or exponential backoff + jitter]

        N --> O{Retry limit reached?}

        O -->|No| P[Controlled delayed retry]

        P --> J

        O -->|Yes| Q[Dead-Letter Queue]

        L -->|Permanent error| Q
    end

    B -.-> J

    Q --> R[DLQ investigation]

    R --> S[Approved replay after correction]

    S --> B

    T[CloudWatch Dashboard and Alerts] --> U[On-call Engineer]

    C -.-> T
    B -.-> T
    D -.-> T
    Q -.-> T
```

## Assumptions to verify

1. The 50 requests/second partner limit applies to this retailer's API account.
2. Each worker processes approximately one message per second.
3. The actual SQS queue type and event source mapping configuration are not provided.
4. Partner idempotency-key support is unverified.
5. The proposed controlled retry path requires implementation and testing.
6. DLQ redrive configuration and retry limits must be inspected.
7. Alert delivery to the on-call engineer must be verified.
