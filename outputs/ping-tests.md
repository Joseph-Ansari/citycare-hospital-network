
# Ping tests

## Matrix

| From \ To | Main Wards | Main Clinics | Main Admin | Annex Wards | Annex Clinics | Annex Admin |
|---|---|---|---|---|---|---|
| Main Wards | - | Pass | Pass | Pass | Pass | Pass |
| Main Clinics |  | - | Pass | Pass | Pass | Pass |
| Main Admin |  |  | - | Pass | Pass | Pass |
| Annex Wards |  |  |  | - | Pass | Pass |
| Annex Clinics |  |  |  |  | - | Pass |
| Annex Admin |  |  |  |  |  | - |

Each pair was tested in one direction; a successful ping includes the reply path.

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

Tests 2, 4 and 5 lost 1 packet on the first attempt and received 4/4 when repeated.
