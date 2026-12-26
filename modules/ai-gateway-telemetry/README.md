# ai-gateway-telemetry

Sends an AI Gateway's logs, traces and metrics to Application Insights over OpenTelemetry, signed in with the
gateway's managed identity. **Payload capture is off**: telemetry carries the caller's claims (`tid`, `oid`, `appid`,
`azp`), never prompt or response bodies.

- Reads the component's OTLP endpoints and Data Collection Rule at plan time; the plan fails with a clear message if
  they are missing (OTLP ingestion is switched on in the foundation stack's App Insights).
- The gateway identity gets **Monitoring Metrics Publisher** on that rule only.
- Differs from Microsoft's reference: no `local-exec` + `az` wait, because the component already exists.

Tests (`terraform test`, mocked): payload capture off, managed identity auth, role scope = rule, claim attributes,
input validation.
