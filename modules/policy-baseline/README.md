# policy-baseline
Four built-in Azure Policy assignments at subscription scope: allowed locations, `project` tag on resource groups,
AI Services key access disabled, storage shared key disabled. `mode = "Audit"` (default) reports only; `"Deny"` blocks.
The tag rule is deny-only, so in Audit mode it is assigned with enforcement off (reports, never blocks).
