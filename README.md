# AmeThyst Library

AmeThyst Library is a university library management web app. Students can find and reserve physical books, book study rooms, and organize study groups. Librarians and administrators use dedicated dashboards to manage day-to-day library operations.

Built as a team project for *Introduction to Software Engineering* (CS300 / CSC13002).

**[Open the live demo](https://ame-thyst-library-brown.vercel.app/library)** · [Architecture](ARCHITECTURE.md) · [Run locally](ARCHITECTURE.md#local-development)

## Key workflows

- **Find, borrow, and return books.** Browse the catalog, check availability by branch, save books to a wishlist, and reserve a copy. At the library, staff use PINs to confirm pickup and return. They can record a book's condition and assess any applicable fees.
- **Book rooms and organize study groups.** Explore the library floor map, choose an available time slot, and book a room directly or as part of creating a study group. Group organizers can invite members and review join requests. Librarians confirm room check-in.
- **Discover books.** Hybrid search combines text and semantic matches. The reader dashboard offers personalized recommendations ranked from graph-based candidates and trending titles.
- **Run library operations.** Librarians manage books, reservations, and announcements. Administrators manage users and roles, review usage statistics, export user records, and configure borrowing limits and fees.

## My contributions

I'm **Nguyễn Lê Hoàng Khải**, one of the project team members.

| Area | My work |
| --- | --- |
| **Study Group** | Led the feature from room booking and group creation to invitations and join requests. Refined the rules for approvals and group capacity. |
| **Book details and dashboards** | Built the [book details page](src/client/app/library/%5Bid%5D/page.tsx) and connected it to the backend. Contributed UI for the Recommended Books, Your Study Groups, and Librarian Announcements pages. |
| **Admin System Configuration** | Delivered the [admin settings screen](src/client/app/dashboard/admin/system/page.tsx) and [backend configuration logic](src/server/src/services/system-configuration.services.mjs) for borrowing limits and fees. |
| **Engineering documentation** | Wrote the project proposal and project plan, contributed to the vision document, and documented the system using [C4 container and component diagrams](docs/analysis-and-design/ContainerComponentDiagram.md). |

I described the intended behavior in prompts, used AI to implement it, and used AI to check the result against the requirements. I refined the prompts when a check found a mismatch and manually checked user flows in a local build.

See the [team's final report](docs/management/PA5/ReflectiveReport.md) for other members' contributions.

## Known limitations

- **Release automation.** The `main` branch has no checked-in CI/CD workflow to run checks and deploy updates after a merge. Code integration and deployment required separate coordination, and the hosted demo could lag behind the repository.
- **Local demo data.** A fresh database starts with a small fictional catalog, inventory, and room schedules. Sign-in and email flows require provider configuration. [Local development](ARCHITECTURE.md#local-development)

## Explore the project

- [Architecture, database model, and local setup](ARCHITECTURE.md)
- [Use-case specifications and UI prototypes](docs/analysis-and-design/Use-CaseSpecification.md)
- [Test plan](docs/test/TestPlan.md), [execution results](docs/test/TestExecutionResult.md), and [bug report](docs/test/BugReport.md)
