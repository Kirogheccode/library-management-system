# AmeThyst Library web app

The Next.js frontend covers the catalog, room booking, study groups, and dashboards for readers, librarians, and administrators.

## Run the frontend

Start the API using the [local development guide](../../ARCHITECTURE.md#local-development). Copy [the environment example](.env.example) to `.env.local` beside this README and set the API origin.

```dotenv
NEXT_PUBLIC_API_URL=http://localhost:5000
```

From `src/client`, install dependencies and start the dev server.

```sh
npm ci
npm run dev
```

Open [the local catalog](http://localhost:3000/library). Use `npm run lint` to run ESLint or `npm run build` to build the frontend.

## Find the main routes

- [Library catalog and book details](app/library)
- [Study Together](app/study-together)
- [Reader, librarian, and administrator dashboards](app/dashboard)
- [Shared UI components](app/components)
