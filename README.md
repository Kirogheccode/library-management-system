# AmeThyst Library

AmeThyst Library is a university library management web app. Students can find and reserve physical books, book study rooms, and organize study groups. Librarians and administrators use dedicated dashboards to manage day-to-day library operations.

Built as a team project for *Introduction to Software Engineering* (CS300 / CSC13002).

**[Open the live demo](https://ame-thyst-library-brown.vercel.app/library)** · [Architecture and local setup](ARCHITECTURE.md)

## Key workflows

- **Find, borrow, and return books.** Browse the catalog, check availability by branch, save books to a wishlist, and reserve a copy. At the library, staff use PINs to confirm pickup and return. They can record a book's condition and assess any applicable fees.
- **Book rooms and organize study groups.** Explore the library floor map, choose an available time slot, and book a room directly or as part of creating a study group. Group organizers can invite members and review join requests. Librarians confirm room check-in.
- **Discover books.** Hybrid search combines text and semantic matches. The reader dashboard offers personalized recommendations ranked from graph-based candidates and trending titles.
- **Run library operations.** Librarians manage books, reservations, and announcements. Administrators manage users and roles, review usage statistics, export user records, and configure borrowing limits and fees.

## My contributions

I'm **Nguyễn Lê Hoàng Khải**, one of the team members. I directed AI-assisted implementation and debugging for the areas below and manually checked user flows in a local build.

| Area | My work |
| --- | --- |
| **Study Group** | Led the end-to-end feature work for group creation tied to a room reservation, invitations, and join requests. Refined the approval and capacity rules and covered group creation with [service tests](src/server/tests/services/createStudyGroup.service.spec.mjs), [API tests](src/server/tests/integration/createStudyGroup.api.spec.mjs), and [documented test cases](docs/test/TestCase.md#vii-create-study-group). |
| **Book details and dashboards** | Built the [book details page](src/client/app/library/%5Bid%5D/page.tsx) and connected it to the backend. Contributed UI for the Recommended Books, Your Study Groups, and Librarian Announcements pages. |
| **Admin System Configuration** | Delivered the [admin settings screen](src/client/app/dashboard/admin/system/page.tsx) and [backend configuration logic](src/server/src/services/system-configuration.services.mjs) for borrowing limits and fees. |
| **Engineering documentation** | Wrote the project proposal and project plan, contributed to the vision document, and documented the system using [C4 container and component diagrams](docs/analysis-and-design/ContainerComponentDiagram.md). |

See the [team's final report](docs/management/PA5/ReflectiveReport.md) for other members' contributions.

## Known limitations

- **Release automation.** The `main` branch has no checked-in CI/CD workflow to run checks and deploy updates after a merge. Code integration and deployment required separate coordination, and the hosted demo could lag behind the repository.
- **Local setup.** Docker Compose covers the data services. The frontend and API run as separate Node.js processes. A fresh clone also needs database initialization files that are outside the repository.
- **AI-assisted development.** AI generated the implementation code. Inconsistent module boundaries and gaps in repository and UI guidance made it harder to give coding agents reliable context. Repeating that context consumed additional tokens, and changes that diverged from the intended interface took extra time to correct.

## Explore the project

- [Architecture, database model, and local setup](ARCHITECTURE.md)
- [Use-case specifications and UI prototypes](docs/analysis-and-design/Use-CaseSpecification.md)
- [Test plan](docs/test/TestPlan.md), [execution results](docs/test/TestExecutionResult.md), and [bug report](docs/test/BugReport.md)
