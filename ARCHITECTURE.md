# AmeThyst Library architecture

[Back to the project overview](README.md)

## System overview

The Next.js App Router serves the web interface. The browser calls the Express API and subscribes to Socket.IO updates. PostgreSQL stores operational data and search embeddings. Memgraph supports graph-based book recommendations, and a Python service ranks recommendation candidates.

```mermaid
flowchart LR
    Browser["Browser: reader, librarian, or administrator"]
    Web["Next.js web app"]
    API["Express API and Socket.IO"]
    Database[("PostgreSQL with pgvector")]
    Graph[("Memgraph")]
    Ranker["Python recommendation ranker"]

    Browser -->|Page requests| Web
    Browser <-->|REST and real-time events| API
    API -->|Queries and transactions| Database
    API -->|Bolt and Cypher| Graph
    API <-->|TCP inference requests and results| Ranker
    API -->|OAuth sign-in| Google["Google OAuth"]
    API -->|Transactional email| Brevo["Brevo API"]
    API -->|Avatar and cover uploads| Cloudinary["Cloudinary"]
```

| Component | Source | Responsibility |
| --- | --- | --- |
| Web interface | [`src/client`](src/client) | Next.js 16, React 19, TypeScript, and Tailwind CSS 4. Provides role-specific dashboards, English and Vietnamese text, and light and dark themes. |
| API and real-time updates | [`src/server`](src/server) | Node.js and Express 5 handle authentication, authorization, and business rules. Socket.IO delivers updates such as notifications and study-group changes. |
| Data services | [`src/database`](src/database) | Docker Compose configures PostgreSQL 15 with pgvector, Memgraph MAGE, and Memgraph Lab. Python scripts prepare data and train recommendation models. |

### Search and recommendations

Catalog search combines text matches, trigram similarity, and pgvector similarity. The API merges the text and semantic result rankings using reciprocal rank fusion. [Search service](src/server/src/services/search.services.mjs)

The recommendation service gathers personalized candidates from Memgraph and trending candidates from PostgreSQL. A Python process scores the candidates with LightGBM when model weights are available and falls back to the graph score when they are missing. A scheduled job runs GraphSAGE and LightGBM retraining. [Recommendation service](src/server/src/services/recommendation.services.mjs) · [Python ranker](src/server/src/recommendation/predict_server.py) · [Retraining scheduler](src/server/src/services/scheduler.services.mjs)

## Relational model

This ERD shows the tables used by book circulation, room reservations, and study groups. It summarizes relationships visible in the design and application queries. Cardinalities describe the application workflows.

```mermaid
erDiagram
    books ||..o{ library : "stocked as"
    branches ||..o{ library : "holds inventory"
    users ||..o{ borrow_book : "reserves or borrows"
    books ||..o{ borrow_book : "appears on"
    borrow_book ||..o| return_book : "has a return"
    return_book ||..o| book_penalty : "may incur"
    branches ||..o{ study_room : "contains"
    study_room ||..o{ room_avail : "offers time slots"
    room_avail ||..o{ reserve_room : "is booked on dates"
    users ||..o{ reserve_room : "books"
    reserve_room ||..o| study_group : "can host"
    users ||..o{ study_group : "organizes"
    study_group ||..o{ group_request : "has participation records"
    users ||..o{ group_request : "participates through"
```

- `library` tracks book quantities by branch. `borrow_book` records a reservation and its progression through pickup. `return_book` records the return, and `book_penalty` can record a charge. The reservation service locks the inventory row and updates availability in the same transaction that creates the reservation. [Book reservation service](src/server/src/services/library.services.mjs) · [Librarian service](src/server/src/services/dashboard.librarian.services.mjs)
- `room_avail` defines a room time slot, and `reserve_room` books that slot for a date. `group_request` tracks join requests and invitations. [Room model](src/server/src/models/room.models.mjs) · [Study group model](src/server/src/models/study-group.models.mjs)

### Create Study Group

When a reader submits `POST /api/study-groups`, the service checks whether the selected slot can host a group and is still available. It creates the room reservation and the group in one PostgreSQL transaction. If group creation fails, the transaction rolls back the reservation. The service tests cover successful creation and rejection of an occupied slot. [Study group service](src/server/src/services/study-group.services.mjs) · [Service tests](src/server/tests/services/createStudyGroup.service.spec.mjs) · [API tests](src/server/tests/integration/createStudyGroup.api.spec.mjs)

## Local development

Use Node.js 22 with npm and Docker with Compose. Install Python 3 and the [Python dependencies](src/database/Init_data/requirements.txt) for the recommendation ranker and training jobs.

Before starting the services, obtain the project's database initialization files and place them under `src/database/init_db` as specified in [Docker Compose](src/database/docker-compose.yml). The Compose configuration mounts PostgreSQL initialization files and a Memgraph initialization script. These files are outside this repository, so a fresh clone needs them to reproduce the full setup.

| File | Configuration |
| --- | --- |
| `src/database/.env` | PostgreSQL and Memgraph settings referenced by Compose. |
| `src/server/.env` | Database connection, `CLIENT_URL`, JWT secret, Google OAuth, and Brevo settings. Configure Memgraph and Cloudinary for recommendations and media uploads. See [server environment validation](src/server/src/config/env.mjs). |
| `src/client/.env.local` | Set `NEXT_PUBLIC_API_URL` if the API runs somewhere other than the default `http://localhost:5000`. |

From the repository root, run each block in a separate terminal after the required files are in place.

**Data services**

```sh
cd src/database
docker compose up -d
```

**API**

```sh
cd src/server
npm ci
npm run dev
```

**Web app**

```sh
cd src/client
npm ci
npm run dev
```

Open `http://localhost:3000/library`. The API listens on port `5000` by default and exposes `/health`.

## Backend tests

From the repository root, install dependencies and run the backend suite.

```sh
cd src/server
npm ci
npm test
```

The suite uses mocks for persistence and external services, so you can run it before starting Docker or preparing the database. The [Vitest configuration](src/server/vitest.config.mjs) groups tests for authentication, book reservations, PIN verification, study groups, and recommendations. The API integration tests exercise HTTP routes with Supertest. [Test plan](docs/test/TestPlan.md) · [Execution results](docs/test/TestExecutionResult.md)

## Design references

The first three links are PA4 submission snapshots. The PA4 container and deployment diagrams describe Gmail SMTP. The current API sends transactional email through Brevo. [Mailer implementation](src/server/src/utils/mailer.mjs)

- [PA4 system context](docs/analysis-and-design/SystemContextDiagram.md)
- [PA4 C4 container and component diagrams](docs/analysis-and-design/ContainerComponentDiagram.md)
- [PA4 deployment diagram](docs/analysis-and-design/DeploymentDiagram.md)
- [Use-case specifications and UI prototypes](docs/analysis-and-design/Use-CaseSpecification.md)
