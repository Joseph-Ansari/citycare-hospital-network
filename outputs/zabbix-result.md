
# Link failure test

| Event | Time (UTC, 30 Dec 2026) | Measured |
|---|---|---|
| core-sw link cut | 10:14:23 | |
| "Link Down" alert | 10:15:31 | 68 s after the cut |
| Link restored | 10:16:33 | |
| Problem resolved | 10:17:31 | 58 s after restore |

One run. Link times come from the Windows host clock, alert times from Zabbix.
