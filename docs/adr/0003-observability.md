# ADR 0003: Observability and threshold-based alerts

## Context
The application exports Prometheus metrics; the variant requires Loki and Alloy, error-rate threshold 5% and p95 latency threshold 700 ms.

## Decision
Use Prometheus to scrape the application pods with DNS discovery of a headless metrics Service. Use Grafana for metrics visualization. Configure error rate from 5xx requests over total requests and p95 from the request-duration histogram. Compare the latency metric (seconds) with 0.7 for the assigned 700 ms. Loki and Alloy are the selected log collection and storage stack.

## Alternatives
A managed monitoring service adds provider dependencies; collecting logs manually makes correlation difficult.

## Consequences
Prometheus and Grafana pods were observed Running. The original latency threshold was restored after alert testing. Actual firing, dashboard screenshots, and Loki/Alloy log ingestion still need evidence before claiming successful validation.
