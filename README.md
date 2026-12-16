# Fleet Shipments API

A small REST API (Python, FastAPI, SQLite) for shipment records: truck
numbers, driver employee IDs, shipping weight, trailer length and DOT
details, with built-in compliance checks. All sample data is made up.

## Quick start

```bash
pip install -r requirements.txt
./run_demo.sh          # starts the API, runs every endpoint, stops the API
pytest -q              # 14 automated tests
```

To run the server yourself:

```bash
uvicorn app:app --reload
```

Then open http://127.0.0.1:8000/docs for interactive API docs.
Every endpoint except `/health` needs the header `X-API-Key: demo-key`
(change it with the `FLEET_API_KEY` environment variable).

## Data table: `shipments`

| Field | Example | Rule |
|---|---|---|
| truck_number | TRK-1042 | `TRK-` + 4 digits |
| driver_employee_id | EMP-00123 | `EMP-` + 5 digits |
| driver_name | Jordan Reyes | 1–100 chars |
| cdl_class | A | A, B or C |
| shipping_weight_lbs | 78400 | gross weight, 1–200,000 |
| trailer_length_ft | 53 | 20–60 |
| trailer_type | dry_van | dry_van, reefer, flatbed, tanker, step_deck |
| usdot_number | 3141592 | 1–8 digits |
| mc_number | MC-654321 | optional |
| last_inspection_date | 2026-09-01 | ISO date |
| origin / destination | Dallas, TX | text |
| status | in_transit | scheduled, in_transit, delivered, cancelled |

## Endpoints

| Method | Path | Purpose |
|---|---|---|
| GET | /health | Liveness check (no key) |
| GET | /shipments | List; filter by `truck_number`, `driver_employee_id`, `usdot_number`, `status`, `trailer_length_ft`, `min_weight`, `max_weight`; page with `limit`, `offset` |
| GET | /shipments/{id} | One shipment |
| POST | /shipments | Create |
| PATCH | /shipments/{id} | Update some fields |
| DELETE | /shipments/{id} | Delete |
| GET | /shipments/{id}/compliance | Compliance check for one shipment |
| GET | /compliance?only_issues=true | Compliance across the fleet |
| GET | /reports/summary | Totals, average weight, counts by status and trailer length |



- Gross weight over 80,000 lbs (federal interstate limit) → needs overweight permit
- Trailer longer than 53 ft → most states require an oversize permit
- Last annual DOT inspection more than 365 days ago (49 CFR 396.17)
- Heavy combination driven on a non-Class A CDL

Real limits vary by state, axle configuration and permits; these rules are
a demonstration, not legal guidance.



- `app.py` – the API, database schema, seed data and compliance rules
- `demo_client.py` – client script that exercises every endpoint (standard library only)
- `run_demo.sh` – one-command end-to-end demo
- `test_app.py` – pytest suite
