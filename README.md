# GrievanceHub — Student Grievance Redressal System

Built for **Flutter Hackathon 2.0** (GDGoC MITS Gwalior × Flutter Gwalior, powered by **Serverpod**).

Inspired by the **SIH 2020 Winner** (`KB220_TECHNOspired`), **GrievanceHub** replaces buried paper complaints and ignored emails with a transparent, multi-tier academic grievance redressal portal built with **Flutter**, **Serverpod 4.2.0**, and **PostgreSQL**.

---

## Key Features

- **Multi-Tier Academic Hierarchy**: Tickets move transparently across `Department → Institute → University` levels.
- **Dual Views in One App**:
  - **Student View**: File new grievances (title, category, starting tier, description, optional name/roll number), search/filter complaints, and track a live 4-stage status timeline with committee remarks.
  - **Committee View**: Triage grievances across tiers, add official remarks (`GrievanceNote`), mark tickets **Under Review**, **Escalate** to the next academic tier with a reason, or **Mark Resolved**.
- **PostgreSQL Persistence via Serverpod**: Two normalized database tables (`grievance` and `grievance_note`) with foreign-key cascading and generated migration (`migrations/20261225182041955`).
- **Auto-Seeded Demo Data**: Calling `seedDemoData()` on an empty database populates 4 realistic campus grievances (Hostel, Lab Facilities, Academics & Exams, Infrastructure) with timeline notes so judges see a complete workflow immediately.
- **Single-Origin Web Hosting**: Built Flutter Web assets are bundled in `grievance_hub_server/web/app` and served directly by Serverpod's built-in `FlutterRoute`.

---

## Architecture

```mermaid
flowchart LR
    subgraph Client["Flutter App (Web / Mobile)"]
        SV["Student View\n(File & Track)"]
        CV["Committee View\n(Triage, Escalate & Resolve)"]
    end

    subgraph Backend["Serverpod 4.2.0 Backend"]
        EP["GrievanceEndpoint\n(Typed RPC API)"]
        WEB["FlutterRoute\n(Serves web/app)"]
    end

    subgraph DB["PostgreSQL"]
        T1["grievance"]
        T2["grievance_note"]
    end

    SV --> EP
    CV --> EP
    EP --> T1
    EP --> T2
    T2 -. "FK (onDelete=Cascade)" .-> T1
```

---

## Database Schema (Serverpod Models)

### `Grievance` (`table: grievance`)
| Field | Type | Description |
| :--- | :--- | :--- |
| `id` | `int` | Auto-increment primary key |
| `title` | `String` | Short summary of the complaint |
| `description` | `String` | Detailed issue description |
| `category` | `String` | `Hostel`, `Academics & Exams`, `Lab Facilities`, `Harassment / Ragging`, `Infrastructure`, `Library & Wi-Fi`, `Other` |
| `level` | `String` | `Department`, `Institute`, or `University` (indexed) |
| `status` | `String` | `Submitted`, `Under Review`, `Escalated`, or `Resolved` (indexed) |
| `studentName` | `String` | Submitter name (defaults to `Anonymous Student`) |
| `studentRollNo` | `String` | Optional enrollment / roll number |
| `createdAt` | `DateTime` | Submission timestamp (UTC) |
| `updatedAt` | `DateTime` | Last update timestamp (UTC) |

### `GrievanceNote` (`table: grievance_note`)
| Field | Type | Description |
| :--- | :--- | :--- |
| `id` | `int` | Auto-increment primary key |
| `grievanceId` | `int` | Foreign key to `grievance` (`onDelete=Cascade`, indexed) |
| `authorName` | `String` | Name of student or committee member |
| `authorRole` | `String` | `Student`, `Department`, `Institute`, `University`, or `System` |
| `note` | `String` | Remark or action explanation |
| `actionType` | `String` | `Submitted`, `Remark`, `Under Review`, `Escalated`, or `Resolved` |
| `createdAt` | `DateTime` | Entry timestamp (UTC) |

---

## Serverpod API (`client.grievance`)

Defined in `grievance_hub_server/lib/src/grievances/grievance_endpoint.dart`:
- `submitGrievance(...)` — Inserts a new `Grievance` and logs its initial `Submitted` note.
- `getGrievances({level, status, category, search})` — Queries tickets with optional filtering and search.
- `getGrievanceById(id)` — Fetches a single ticket.
- `getNotes(grievanceId)` — Returns chronological timeline notes.
- `addNote(...)` — Posts a remark and updates `updatedAt`.
- `updateStatus(...)` — Updates ticket status and logs a timeline entry.
- `escalateGrievance(...)` — Escalates `Department → Institute → University` and sets status to `Escalated`.
- `deleteGrievance(id)` — Deletes a ticket (cascades its notes).
- `seedDemoData()` — Seeds 4 sample campus grievances if the database is empty.

---

## Project Structure

```text
grievance_hub/
├── grievance_hub_server/     # Serverpod 4.2.0 backend + PostgreSQL models + migrations
│   ├── lib/src/grievances/   # grievance.spy.yaml, grievance_note.spy.yaml, grievance_endpoint.dart
│   ├── migrations/           # Generated SQL migrations
│   └── web/app/              # Built Flutter web app served by Serverpod
├── grievance_hub_client/     # Auto-generated typed Dart client SDK
└── grievance_hub_flutter/    # Material 3 Flutter app (Student View & Committee View)
    ├── lib/ui/               # Theme, status/level badges, hierarchy helpers
    ├── lib/screens/          # HomeScreen, SubmitGrievanceDialog, GrievanceDetailSheet
    └── test/                 # Widget & unit tests
```

---

## Running Locally (requires Docker for PostgreSQL)

```bash
cd grievance_hub
serverpod start
```

Or run manually:
```bash
# 1. Start database & server
cd grievance_hub_server
docker compose up --build --detach
dart bin/main.dart --apply-migrations

# 2. Run Flutter app
cd ../grievance_hub_flutter
flutter run -d chrome
```

---

## Deploying to Serverpod Cloud

```bash
# 1. Install Serverpod Cloud CLI (already installed if using this machine)
dart pub global activate serverpod_cloud_cli

# 2. Authenticate with your Google / GitHub / email account
scloud auth login

# 3. Launch & deploy from the server directory
cd grievance_hub_server
scloud launch
```

When you update the Flutter app, rebuild and copy it to `grievance_hub_server/web/app`:
```bash
cd grievance_hub_flutter
flutter build web --base-href /
# Then copy build/web to ../grievance_hub_server/web/app and run:
cd ../grievance_hub_server
scloud deploy
```
