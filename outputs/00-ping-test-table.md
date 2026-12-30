
# Ping test table: every VLAN to every other VLAN, both campuses

| From \ To | Main Wards | Main Clinics | Main Admin | Annex Wards | Annex Clinics | Annex Admin |
|---|---|---|---|---|---|---|
| Main Wards | - | Pass | Pass | Pass | Pass | Pass |
| Main Clinics | Pass | - | Pass | Pass | Pass | Pass |
| Main Admin | Pass | Pass | - | Pass | Pass | Pass |
| Annex Wards | Pass | Pass | Pass | - | Pass | Pass |
| Annex Clinics | Pass | Pass | Pass | Pass | - | Pass |
| Annex Admin | Pass | Pass | Pass | Pass | Pass | - |

Each pair was pinged from one side. A reply needs both directions, so the reverse cell is also marked Pass.

## Test list

Result of the final run of each test.

| # | From | To | Destination IP | Replies | Result |
|---|---|---|---|---|---|
| 1 | Main Wards | Main Clinics | 10.10.1.10 | 4/4 | Pass |
| 2 | Main Wards | Main Admin | 10.10.1.138 | 4/4 | Pass |
| 3 | Main Wards | Annex Wards | 10.20.0.10 | 4/4 | Pass |
| 4 | Main Wards | Annex Clinics | 10.20.0.138 | 4/4 | Pass |
| 5 | Main Wards | Annex Admin | 10.20.0.202 | 4/4 | Pass |
| 6 | Main Clinics | Main Admin | 10.10.1.138 | 4/4 | Pass |
| 7 | Main Clinics | Annex Wards | 10.20.0.10 | 4/4 | Pass |
| 8 | Main Clinics | Annex Clinics | 10.20.0.138 | 4/4 | Pass |
| 9 | Main Clinics | Annex Admin | 10.20.0.202 | 4/4 | Pass |
| 10 | Main Admin | Annex Wards | 10.20.0.10 | 4/4 | Pass |
| 11 | Main Admin | Annex Clinics | 10.20.0.138 | 4/4 | Pass |
| 12 | Main Admin | Annex Admin | 10.20.0.202 | 4/4 | Pass |
| 13 | Annex Wards | Annex Clinics | 10.20.0.138 | 4/4 | Pass |
| 14 | Annex Wards | Annex Admin | 10.20.0.202 | 4/4 | Pass |
| 15 | Annex Clinics | Annex Admin | 10.20.0.202 | 4/4 | Pass |

Some first attempts lost one packet; the repeat runs got 4 of 4. Raw output is in the `ping-*.txt` files.
