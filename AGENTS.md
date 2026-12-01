# AGENTS.md

## Stack

- Nuxt 4 SPA (`ssr: false` in `nuxt.config.ts`), Nitro preset `bun`. **Bun is the package manager** (`bun.lock`). The README is stale starter boilerplate — its npm/pnpm/yarn instructions do not reflect this repo.
- UI: Nuxt UI v4 + Tailwind CSS 4. Icons via Iconify (`i-lucide-*`, `i-mdi-*`). Icon client bundle scans all components and the build fails above 256KB (`sizeLimitKb` in `nuxt.config.ts`).
- The backend is a separate service. All backend traffic goes through the catch-all proxy `server/api/[...].ts`, which forwards `/api/**` to `NUXT_API_BASE_URL`. Never call the backend host directly from client code.

## Commands

```bash
bun install
bun run dev                  # http://localhost:3000
bunx --bun nuxt typecheck    # the only verification available: no test/lint scripts exist
bun run build
bun run start                # serves .output/server/index.mjs
```

## Environment & deploy

- `.env` holds the host-dev API URL (`http://localhost:8080/api`). Docker gets `http://api:8080/api` from the compose `environment:` — process env beats bun's `.env` loading, so never add a Docker-specific URL to `.env`.
- Deploy is `./build.sh`: docker compose (frozen-lockfile install, build, `up -d --force-recreate`, then a health poll on `localhost:3000` that fails the script if the app never comes up). The service joins the external network `barcode_generator_network` and mounts the repo at `/src`.

## Conventions

- Auth: `@sidebase/nuxt-auth` local provider. Token is read from the sign-in response at `/data/token`, stored in cookie `barcode-generator.token`, expires in 24h. Protect pages with `definePageMeta({ middleware: ['sidebase-auth'] })`; admin gate is `middleware/admin.ts`, login-exempt pages use `middleware/guest.ts`.
- Authenticated requests go through `fetchWithToken()` (`utils/fetchWithToken.ts`). It sends the raw token in `Authorization` **without a `Bearer` prefix** — that matches the backend, don't "fix" it. It redirects to `/login` on 401.
- Validation: Zod schemas in `schemas/`, types exported via `z.output`; domain types in `types/*.d.ts`.
- Commits: conventional commits with a scope, e.g. `feat(barcodes): ...`, `fix(print-multiple): ...`.
- Style: 2-space indent, LF, double quotes (`.editorconfig`).
