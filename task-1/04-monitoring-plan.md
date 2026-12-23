
# Task 1 – Monitoring Plan

## 1. Monitoring Objective

Monitor the placement portal to maintain:

- p95 API latency below 800 milliseconds.
- HTTP 5xx error rate below 1%.

Use Amazon CloudWatch for metrics, dashboards, alarms and logs.

## 2. Primary Monitoring Targets

| Target | Metric | Threshold | Window | First Action |
|---|---|---|---|---|
| API latency | API request p95 | >= 800 ms | 5 minutes | Check ALB latency, ECS CPU/memory, database latency and queue delay |
| Server errors | 5xx responses / total requests | >= 1% | 5 minutes | Inspect error logs, unhealthy tasks, application exceptions and database health |

Use a minimum request count before evaluating the error-rate alarm to avoid misleading alerts during very low traffic.

## 3. Supporting Metrics

| Component | Metric | Initial Alert/Investigation Trigger | First Action |
|---|---|---|---|
| ALB | Healthy target count | Below expected minimum | Check target health and task availability |
| ECS | CPU utilization | Above 70% for 5 minutes | Check scaling and task capacity |
| ECS | Memory utilization | Sustained high utilization | Inspect memory usage and container restarts |
| SQS | Approximate age of oldest message | Increasing continuously | Investigate worker capacity and processing failures |
| SQS | Approximate number of visible messages | Rapid sustained growth | Scale workers and inspect database throughput |
| RDS | CPU utilization | Sustained above 70% | Inspect expensive queries and database capacity |
| RDS | Database connections | Approaching configured connection limit | Check connection pooling and application connections |

Supporting thresholds are proposed starting points and must be tuned after load testing.

## 4. Logging and Tracing

Use structured JSON logs and distributed tracing.

Generate a unique request/correlation ID for every incoming request.

Example:

{
  "request_id": "req-abc123",
  "service": "placement-api",
  "operation": "submit_application",
  "status_code": 202,
  "duration_ms": 120
}

Pass the correlation ID through the SQS message to the background worker.

Use AWS X-Ray or OpenTelemetry-compatible tracing to follow:

Student request -> ALB -> API -> SQS -> Worker -> PostgreSQL.

Do not log:
- Student names.
- Passwords.
- Phone numbers.
- Personal documents.
- Authentication tokens.
- Sensitive application details.

Use only safe operational metadata and request IDs.

## 5. Alerting and Response

- Send CloudWatch alarm notifications through Amazon SNS.
- Notify the engineering team when primary targets breach thresholds.
- Check ECS service health and recent deployment history.
- Inspect SQS queue depth and message age.
- Investigate database health and query performance.
- Roll back a deployment if the failure is linked to a new release.
- Record the incident and corrective action.

## 6. Testing Monitoring

1. Generate controlled load at 20 requests/second.
2. Increase load to 200 requests/second for 30 minutes.
3. Verify latency and error-rate dashboards.
4. Generate a controlled failure in staging.
5. Verify that alarms trigger.
6. Confirm request IDs allow the team to trace one request through the system.
7. Verify that no personal student information appears in logs.
