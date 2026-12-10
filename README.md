# personal-website

Source code of Martin Hošek's personal website: a single-page portfolio
for a software engineer with a PhD in physics.

> **Live at [www.martinhosek.cz](https://www.martinhosek.cz).**

## Tech stack

- [SvelteKit](https://svelte.dev/docs/kit) with the static adapter, TypeScript
- Plain CSS with CSS variables (light and dark mode)
- Two managed Azure Functions: `/api/chess` for live chess ratings and
  `/api/contact`, which sends contact form messages to my phone via Pushbullet
- Hosting on Azure Static Web Apps (Free plan), deployed by Azure Pipelines
- GitHub Actions run the checks on every pull request

## Getting started

Requirements: Node.js 24 or newer (pinned in `.nvmrc`).

```bash
npm install          # install dependencies
npm run dev          # start the dev server
npm run check        # type check (svelte-check)
npm run lint         # Prettier check + ESLint
npm run format       # format all files with Prettier
npm test             # unit tests (Vitest, single run)
npm run build        # production build into build/
npm run preview      # serve the production build locally
npm run build:api    # install and build the Azure Functions API in api/
npm run chess:check  # call the real Chess.com and FIDE APIs and print the result
```

### Contact API locally

The contact function needs a Pushbullet access token. Locally it lives in
`api/local.settings.json`, which is gitignored; never commit it.

```bash
cp api/local.settings.example.json api/local.settings.json   # then paste your token
npm run build --prefix api
cd api && func start          # needs Azure Functions Core Tools v4
curl -i http://localhost:7071/api/contact -H "Content-Type: application/json" \
  -d '{"name":"Test","email":"test@example.com","message":"Hello","website":""}'
```

A `200` answer means the note was sent to Pushbullet; `400` means invalid
input; `502` means Pushbullet failed or the token is missing.

## Project structure

The planned layout is described in [docs/SPEC.md](docs/SPEC.md), section 7.

## Deployment

Two systems, each with one job:

- **GitHub Actions** (`.github/workflows/ci.yml`) run the checks on every pull
  request and push to `main`: lint, type check, tests, build, and Lighthouse
  (median of 5 runs, at least 95 in every category). A second
  workflow (`.github/workflows/uptime.yml`) checks the live site and both API
  functions every hour (D24).
- **Azure Pipelines** (`azure-pipelines.yml`, in a private Azure DevOps
  project) builds and deploys the site to Azure Static Web Apps, but only
  when a version tag is pushed. Merging a pull request deploys nothing.

### Releasing

Versions follow [SemVer](https://semver.org/): MAJOR for a redesign, MINOR
for new sections or features, PATCH for fixes and text changes.

```bash
git switch main && git pull
git tag -a v1.2.0 -m "v1.2.0"
git push origin v1.2.0
```

The pipeline deploys only tags of the form `vMAJOR.MINOR.PATCH` that point
to a commit on `main`. It records the deploy as a GitHub deployment to
`production`, and after a successful deploy the GitHub release with notes
from the merged pull requests is created automatically; don't create it by
hand. To roll back, run the pipeline in Azure DevOps for an older tag. Tags
are never moved or deleted. Details: D19 and D27 in
[docs/DECISIONS.md](docs/DECISIONS.md).

## Contributing workflow

- `main` is protected: all changes go through a pull request.
- Branch names: `<type>/<short-description>`, for example `feat/hero-section`.
- Commit messages and PR titles follow
  [Conventional Commits 1.0.0](https://www.conventionalcommits.org/en/v1.0.0/).
- Pull requests are merged with a merge commit (no squash, no rebase), so the
  history shows every commit as it was pushed.

## Documentation

- [docs/SPEC.md](docs/SPEC.md): design and technical specification
- [docs/DECISIONS.md](docs/DECISIONS.md): decisions made and why
- [CLAUDE.md](CLAUDE.md): instructions for Claude Code

## License

<!-- TODO: choose a licence (for example MIT for the code). -->

To be decided. Until then, all rights are reserved. Personal content (texts,
CV, photos) is not licensed for reuse.
