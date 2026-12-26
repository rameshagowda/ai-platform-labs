# monitoring
Log Analytics (PerGB2018, 30-day retention, 1 GB/day cap by default) and workspace-based Application Insights with
OTLP ingestion on (needed by the AI Gateway telemetry exporter). `disable_local_auth` forces Entra-authenticated
ingestion; off by default until every sender uses a managed identity.
