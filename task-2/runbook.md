
# Task 2 – Runbook: Recover a Delayed Delivery Queue

## 1. Incident Summary

SQS-triggered Lambda workers send delivery notifications through a partner API limited to 50 requests/second. At 14:00 UTC, concurrency increased from 20 to 100. Queue age and partner HTTP 429 responses increased sharply.

## 2. Evidence and Leading Hypothesis

| UTC | In/s | Sent/s | Oldest(s) | 429/s | DLQ |
|---|---:|---:|---:|---:|---:|
| 13:55 | 30 | 30 | 8 | 0 | 0 |
| 14:05 | 80 | 48 | 146 | 31 | 4 |
| 14:15 | 35 | 22 | 410 | 65 | 39 |
| 14:20 | 35 | 21 | 530 | 68 | 61 |

The oldest message exceeds the 120-second target by 410 seconds at 14:20. At that point, the backlog is growing by approximately 14 messages/second.

Leading hypothesis: increased concurrency exceeded partner capacity, while immediate re-enqueue after HTTP 429 amplified retries.

Verify partner-side rate-limit responses and repeated message IDs in Lambda logs.

## 3. First 15 Minutes

- Page the on-call engineer, Lambda/SQS owner and partner API owner.
- Notify the incident lead.
- Record queue depth, oldest age, concurrency, 429 rate and DLQ count.
- Obtain approval for production configuration changes.
- Reduce concurrency from 100 to approximately 40 as an initial reversible mitigation.
- Stop immediate re-enqueue behaviour through an approved change.
- Monitor successful throughput and partner responses.

Reverting to 20 workers will not drain the queue at an incoming rate of 35 messages/second because theoretical throughput would be only 20 messages/second.

## 4. Safe Retry and DLQ Plan

- Use exponential backoff with jitter.
- Respect partner Retry-After responses.
- Avoid immediately creating duplicate SQS messages.
- Use message IDs as idempotency keys where supported.
- Configure bounded retries and a DLQ redrive policy.
- Inspect all DLQ messages before replay.
- Replay only after fixing the failure and obtaining approval.

## 5. Dashboard and Alerts

Dashboard: SQS visible/in-flight messages, oldest message age, incoming/sent rates, Lambda concurrency/errors/throttles, partner 429 rate, DLQ count and duplicate attempts.

Alert 1: Oldest message age above 90 seconds (warning) or 120 seconds (critical). Page on-call.

Alert 2: Partner 429 rate above 1% over five minutes. Notify the partner API owner and check rate limiting.

## 6. Recovery Criteria

- Oldest message age below 120 seconds.
- Partner 429 rate near zero.
- Successful throughput exceeds incoming traffic until backlog drains.
- Main queue depth consistently decreases.
- DLQ is inspected and its count is stable.
- No uncontrolled duplicate retries.

## Assumptions to Verify

Partner account limit, queue type, retry configuration, DLQ redrive settings, idempotency support and alert routing are unverified.
