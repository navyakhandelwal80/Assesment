
# Task 1 – AWS Deployment Architecture

## 1. Objective

Design a highly available and scalable AWS architecture for a college placement portal.

Requirements:
- Normal load: 20 requests/second.
- Peak load: 200 requests/second for 30 minutes.
- p95 latency below 800 ms.
- HTTP 5xx error rate below 1%.
- PostgreSQL database.
- Availability through a single Availability Zone failure.

## 2. Architecture Flow

```mermaid
flowchart TD
    U[Students] -->|HTTPS 443| R53[Route 53 DNS]
    R53 --> ALB[Application Load Balancer]

    subgraph VPC[AWS VPC]
      subgraph PUB[Public Subnets]
        ALB
        NAT1[NAT Gateway AZ A]
        NAT2[NAT Gateway AZ B]
        IGW[Internet Gateway]
      end

      subgraph AZA[Availability Zone A]
        APIA[ECS Fargate API Tasks]
        WORKA[ECS Worker Tasks]
        DBA[(RDS PostgreSQL Primary)]
      end

      subgraph AZB[Availability Zone B]
        APIB[ECS Fargate API Tasks]
        WORKB[ECS Worker Tasks]
        DBB[(RDS Standby)]
      end

      SQS[Amazon SQS]
      DLQ[Dead Letter Queue]
    end

    ALB -->|8080| APIA
    ALB -->|8080| APIB

    APIA -->|Send message| SQS
    APIB -->|Send message| SQS

    SQS --> WORKA
    SQS --> WORKB

    WORKA -->|5432| DBA
    WORKB -->|5432| DBA
    APIA -->|5432 Read| DBA
    APIB -->|5432 Read| DBA

    SQS -->|Repeated failures| DLQ
    DBA -.->|Multi-AZ replication| DBB

    IGW --> NAT1
    IGW --> NAT2
```

## 3. Network Design

VPC: 10.0.0.0/16

| Subnet | CIDR | Purpose |
|---|---|---|
| Public AZ A | 10.0.1.0/24 | ALB, NAT Gateway |
| Public AZ B | 10.0.2.0/24 | ALB, NAT Gateway |
| Private App AZ A | 10.0.11.0/24 | ECS API and workers |
| Private App AZ B | 10.0.12.0/24 | ECS API and workers |
| Isolated DB AZ A | 10.0.21.0/24 | RDS primary |
| Isolated DB AZ B | 10.0.22.0/24 | RDS standby |

### Routing

- Public subnet route table: 0.0.0.0/0 → Internet Gateway.
- Private app subnet AZ A: outbound internet route through NAT Gateway A.
- Private app subnet AZ B: outbound internet route through NAT Gateway B.
- Isolated database subnets: no internet route.
- Use VPC endpoints for supported AWS services such as SQS, ECR and CloudWatch Logs.

## 4. Security Groups

| Security Group | Port | Source |
|---|---|---|
| ALB SG | 443 | Internet (0.0.0.0/0) |
| ECS API SG | 8080 | ALB SG |
| Worker SG | No public inbound | None |
| RDS SG | 5432 | ECS API SG and Worker SG |

HTTP traffic on port 80 should redirect to HTTPS port 443.

TLS certificates are managed through AWS Certificate Manager.

## 5. Scaling Strategy

- ECS Service Auto Scaling increases API tasks based on CPU utilization and request load.
- Minimum capacity is distributed across both AZs.
- Worker tasks scale based on SQS queue depth and message age.
- Configure maximum capacity after load testing.
- SQS absorbs temporary traffic bursts and prevents sudden database overload.

## 6. High Availability

- Deploy the Application Load Balancer across two AZs.
- Run ECS tasks in private subnets across both AZs.
- Use Amazon RDS PostgreSQL Multi-AZ.
- Use a separate NAT Gateway in each AZ.
- Configure ECS health checks and replacement of unhealthy tasks.
- Enable SQS dead-letter queue for messages that repeatedly fail.

If one AZ fails, traffic is served by healthy resources in the remaining AZ. RDS performs managed failover to its standby.

## 7. IAM and Security

- Separate IAM task roles for API and worker services.
- API role permits sending messages to SQS.
- Worker role permits receiving and deleting SQS messages.
- GitHub Actions assumes a deployment IAM role through OIDC.
- Store database credentials in AWS Secrets Manager.
- Follow least-privilege access.
- Never expose database credentials or database ports to the public internet.

## 8. Cost Trade-off

Two NAT Gateways cost more than one but improve AZ-level independence. This is justified by the availability requirement. VPC endpoints can reduce NAT data processing costs for supported AWS services.

## 9. Testing Plan

- Load test at 20 requests/second.
- Increase traffic to 200 requests/second for 30 minutes.
- Verify p95 latency below 800 ms and 5xx rate below 1%.
- Stop or isolate resources in a test AZ and verify service continuity.
- Test SQS retries and duplicate application handling.
- Test RDS failover in a non-production environment.

Note: This is a proposed architecture. Capacity, task counts and database sizing must be validated through load testing.
