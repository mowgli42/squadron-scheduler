# Squadron Scheduler 2.0

Process-aware flying schedule for a squadron desk: **aircraft tails**, **loadouts**, and **crew**, with readiness metrics.

The primary question on the screen is **Can we generate today’s go?**
The primary number is **executable %** (lines that are crew-ready or airborne).

**Stack:** Svelte 5 + FastAPI + SQLite  
**Method:** graham-bell prototype (OpenSpec + Gherkin + beads + tests). Ponytail is the later compression pass, not this slice.

## What 2.0 added

- Derived process stages: planned → tail → loadout → crewed → crew-ready → airborne
- `GET /metrics` — executable %, funnel counts, next action, exceptions
- IxDF decision-first layout: question, metric band, process funnel, exception list, then the board
- See [`LEARNINGS.md`](LEARNINGS.md) and [`DEMO.md`](DEMO.md)

## Demo — morning go (build-up → launch)

Four-ship sample day (`2026-08-04`). Click **01–06** under Replay process, or `POST /demo/stages/{id}`.

| Stage | What you see |
| --- | --- |
| 01 Empty board | Sorties planned; executable 0%; next action = missing tail<br><br>![Stage 01 — empty board](docs/images/demo/01-empty-board.png) |
| 02 Tails | Primary aircraft on each line<br><br>![Stage 02 — tails assigned](docs/images/demo/02-tails-assigned.png) |
| 03 Loadouts | A/A · A/G · A/A · SEAD templates<br><br>![Stage 03 — loadouts applied](docs/images/demo/03-loadouts-applied.png) |
| 04 Crew | Pilot + WSO on every jet; still not executable<br><br>![Stage 04 — crew filled](docs/images/demo/04-crew-filled.png) |
| 05 Crew-ready | Executable 100%<br><br>![Stage 05 — crew-ready](docs/images/demo/05-crew-ready.png) |
| 06 Launch | Lead elements airborne<br><br>![Stage 06 — launched](docs/images/demo/06-launched.png) |

**Demo replay flow** (Svelte calls `/api/*`, proxied to FastAPI on `:8000`):

```mermaid
sequenceDiagram
  actor User
  participant UI as Svelte dashboard
  participant API as FastAPI
  participant DB as SQLite

  Note over UI,API: onMount — load board + demo buttons
  UI->>API: GET /demo/stages
  API-->>UI: [{ id, title }, …]
  par initial data
    UI->>API: GET /sorties
    UI->>API: GET /aircraft
    UI->>API: GET /aircrew
    UI->>API: GET /metrics
  end
  API->>DB: read sorties, aircraft, crew
  API-->>UI: board rows + metrics summary

  User->>UI: Replay process 01–06
  UI->>API: POST /demo/stages/{stage_id}
  API->>DB: re-seed + apply DEMO_STAGES snapshot
  API-->>UI: { ok, id, title }
  par refresh after stage
    UI->>API: GET /sorties
    UI->>API: GET /aircraft
    UI->>API: GET /aircrew
    UI->>API: GET /metrics
  end
  API-->>UI: updated funnel, executable %, board
```

Sample data + stages: [`backend/sample_data.py`](backend/sample_data.py)  
Unit tests: `cd backend && python -m unittest test_metrics test_buildup -v`

Gherkin (`openspec/squadron-scheduler.feature` readiness scenario): `cd backend && pip install -r requirements-dev.txt && pytest -q --gherkin-terminal-reporter features/`

## Architecture

```mermaid
flowchart LR
  UI["Svelte dashboard<br/>Vite :5173"]
  API["FastAPI<br/>:8000"]
  DB[(SQLite)]
  M["metrics.py<br/>stage + snapshot"]

  UI -->|"/api/*"| API
  API --> DB
  API --> M
```

Spec & tracking: [`openspec/squadron-scheduler.feature`](openspec/squadron-scheduler.feature) · [`beads/BEADS.md`](beads/BEADS.md)

## Quick start

```bash
cd backend
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
python main.py
python -m unittest test_metrics test_buildup -v

# frontend
cd frontend
npm i
npm run dev
```

## Remaining

Shipped: assignment, conflicts, demo 01–06, process stages, metrics dashboard.

Not in this prototype: auth, live MX feed, RAP/rest engine, ER signature, pen-and-ink log, hosted API. Those live as production beads P1–P8.
