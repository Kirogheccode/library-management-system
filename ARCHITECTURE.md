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

## How key workflows work

### Create a study group

1. The reader submits a room slot, date, and group details to `POST /api/study-groups`. The route checks the reader's role and validates the input.
2. The service locks the room slot and checks whether it is already booked on that date. An occupied slot returns HTTP 409. The service writes the reservation and group in one PostgreSQL transaction, so a failure rolls back both writes.
3. After the transaction commits, the controller emits `study-group:changed` over Socket.IO and returns HTTP 201. The service tests cover success and conflict cases, and the API tests cover the route's responses.

[Study group service](src/server/src/services/study-group.services.mjs) · [Controller](src/server/src/controllers/study-group.controllers.mjs) · [Service tests](src/server/tests/services/createStudyGroup.service.spec.mjs) · [API tests](src/server/tests/integration/createStudyGroup.api.spec.mjs)

### Update borrowing policies

The admin dashboard submits the edited settings and the version it last read. The backend serializes writes and returns HTTP 409 if another update has already changed that version. It writes to a temporary file and replaces the settings file before updating the active configuration. A failed write leaves the previous settings active. This design assumes a single backend process and a writable settings directory.

[Configuration service](src/server/src/services/system-configuration.services.mjs) · [File persistence](src/server/src/models/system-configuration.models.mjs)

## Local development

Use Node.js 22 with npm and Docker with Compose. Install Python 3 and the [Python dependencies](src/database/Init_data/requirements.txt) for the recommendation ranker and training jobs.

Docker Compose initializes an empty PostgreSQL volume with the [schema](src/database/init_db/postgres/00-schema.sql) and [demo seed](src/database/init_db/postgres/10-seed-demo.sql). The seed provides a fictional catalog, inventory, and room slots. The [Memgraph script](src/database/init_db/memgraph/init_graph.cypherl) adds matching book and branch nodes. The demo starts without accounts, book embeddings, or a trained recommendation model.

Copy each example to the destination shown below and update the values for your machine.

| Example | Destination | What to set |
| --- | --- | --- |
| [Database](src/database/.env.example) | `src/database/.env` | Use local PostgreSQL and Memgraph credentials. |
| [API](src/server/.env.example) | `src/server/.env` | Match the database credentials and port. Set a random `JWT_SECRET` of at least 32 characters. |
| [Web](src/client/.env.example) | `src/client/.env.local` | Set `NEXT_PUBLIC_API_URL` to the API origin. The default local setup uses `http://localhost:5000`. |

The API templates use placeholders for public browsing and text search. Configure Google OAuth to sign in with Google, Brevo to use email verification and password reset, and Cloudinary to enable media uploads. Use [the hosted demo](https://ame-thyst-library-brown.vercel.app/library) to explore the public catalog without local setup.

PostgreSQL runs the initialization scripts only on an empty data volume. Use a fresh local volume to try the demo seed if you already have a database for this project.

From the repository root, run each block in a separate terminal after the required files are in place.

**Data services**

```sh
cd src/database
docker compose up -d
docker compose exec db pg_isready -h 127.0.0.1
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

Open `http://localhost:3000/library`. The API listens on port `5000` by default. Visit `http://localhost:5000/health` to check that the API responds, then open the catalog to check that the frontend can load books.

## Backend tests

From the repository root, install dependencies and run the backend suite.

```sh
cd src/server
npm ci
npm test
```

The suite uses mocks for persistence and external services, so you can run it before starting Docker or preparing the database. The [Vitest configuration](src/server/vitest.config.mjs) groups tests for authentication, book reservations, PIN verification, study groups, and recommendations. The API integration tests exercise HTTP routes with Supertest. [Test plan](docs/test/TestPlan.md) · [Execution results](docs/test/TestExecutionResult.md)

## Design references

The links below are PA4 submission snapshots. The architecture diagrams from that submission describe Gmail SMTP. The current API sends transactional email through Brevo. [Mailer implementation](src/server/src/utils/mailer.mjs)

- [PA4 system context](docs/analysis-and-design/SystemContextDiagram.md)
- [PA4 C4 container and component diagrams](docs/analysis-and-design/ContainerComponentDiagram.md)
- [PA4 deployment diagram](docs/analysis-and-design/DeploymentDiagram.md)
- [Use-case specifications and UI prototypes](docs/analysis-and-design/Use-CaseSpecification.md)
