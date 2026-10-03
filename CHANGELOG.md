# Changelog

## 1.0.0 — 2026-10-03

- Extract MYTV selection, impact and notification feedback as a public iOS Swift package.
- Expose main-actor `HapticService`, `HapticServiceImpl`, `HapticEvent`, impact styles and notification types.
- Retain generators, support explicit advance preparation and allow app-controlled enable/disable.
- Include a no-op implementation, deterministic backend tests, UIKit mapping tests and simulator CI.
- Replace implicit Reduce Motion suppression with an explicit host preference; document migration and hardware verification limits.
