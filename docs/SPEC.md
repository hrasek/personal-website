# Personal Website – Design & Technical Specification

Martin Hošek · Version 0.9 · December 2026

> This file is the repository copy of the specification. Keep it in sync with
> the project copy on claude.ai. Decisions and their reasons are logged in
> [DECISIONS.md](DECISIONS.md).

## 1. Purpose and goals

The website is the extended version of my one-page CV. The CV stays short; the website shows the detail: projects, the publication, and how I think and work.

**Goals**

- Present me as a software engineer with a strong analytical (physics PhD) background.
- Show real work: 3 to 5 projects with stack, problem and outcome.
- Make it easy for a recruiter to contact me or download the CV within 10 seconds.
- Demonstrate my own skills through the site itself: clean code, fast loading, good accessibility.

**Non-goals (for version 1)**

- No server of my own, no user accounts, no database (two small serverless functions: the chess ratings and the contact form).
- No blog at launch (can be added later).
- No captcha or other third-party scripts for the contact form at launch (see D16).

## 2. Target audience

- Recruiters and hiring managers scanning quickly, often on a phone.
- Technical interviewers who want to see code and projects.
- Potential clients or collaborators in the scraping, chatbot and data-analysis area.

## 3. Site structure and content

The site is a single scrolling page with anchor navigation. Sections in order:

1. **Hero**: name, one-line identity, buttons (See projects, View CV: opens the PDF in a new tab, D21) and GitHub and LinkedIn links. No email address anywhere on the site (D17).
   - Draft line: _Software engineer with a PhD in physics. I build scrapers, RAG chatbots and backend systems in Python._
2. **About**: 2 to 3 short paragraphs on the path from spectroscopy to software and what I am looking for.
3. **Projects**: 3 to 5 cards. Each card has a title, 2-sentence description, tech tags, and a GitHub or demo link.
   - Client work can only be shown if permitted. Otherwise build small public versions (for example a RAG chatbot over public documents, a scraper with a clean data output).
   - The four client projects in `projects.json` are approved by my former employer with their current texts (11 December 2026). Any change to these texts needs a new approval.
4. **Experience**: compact timeline: Software engineer at WANTED.solutions (May 2024 to October 2026), research at the Institute of Scientific Instruments (2018 to 2023), research internship in Turin (2019). Under WANTED.solutions, one sentence from the recommendation by Marek Čerjak (Co-Founder) is shown as a quote with author and role; the full letter (verbatim) opens below it in a "Read the full recommendation" `<details>` block (D30).
5. **Publications** (below the Experience timeline): a count line, the Optics Letters article as a featured card, and the conference papers as a list (newest first, "First author" tag where true). Each item shows title, venue, year and a DOI link; no summaries (decided 11 November 2026). Data in `experience.json`.
6. **Skills**: grouped lists, no percentage bars.
   - Languages: Python, JavaScript, SQL, PHP, Matlab (in order of how well I know them)
   - Web and APIs: SvelteKit, FastAPI, gRPC, SQLAlchemy, Laravel, OAuth, JWT
   - AI and LLMs: RAG (chunking, embeddings), Anthropic API, Microsoft Foundry
   - Scraping and data: Selenium, SeleniumBase, numpy, pandas, matplotlib
   - Tools: Docker, Git, Azure DevOps, LaTeX
   - Lab and research: linear and saturated absorption spectroscopy, laser-induced breakdown spectroscopy (LIBS), LabVIEW, Autodesk Inventor
7. **Beyond code** (title "A bit more about me", anchor `#beyond-code`, D22): chess is the main hobby, with floorball and football mentioned in one line.
   - Chess: 2 to 3 sentences on why I play and what it trains (logical and strategic thinking), a link to my Lichess or Chess.com profile with current rating, and an interactive board replaying one favourite game.
   - Other interests: one short line, no separate cards.
   - Languages and licences (a second block below chess, D22): languages with levels, driving licence, small craft skipper licence and the maritime Short Range Certificate (SRC), as label and value lines in `beyond-code.json`.
8. **Contact**: intro text (languages moved to Beyond code, D22), GitHub and LinkedIn links, and a short contact form (name, email, message) that sends me a phone notification. No email address and no location (decided 10 and 17 November 2026). If the form fails, it points to LinkedIn (see D16 and D17).
9. **Footer**: copyright, link back to top.

## 4. Design

**Style:** minimal, calm, a lot of white space. One accent colour, two fonts, no decorative clutter. A subtle chess-inspired detail (a faint board pattern behind the hero, or a small knight icon as the logo mark).

**Colour palette**

| Role                 | Light mode | Dark mode |
| -------------------- | ---------- | --------- |
| Background           | #FAFAF7    | #101214   |
| Surface (cards)      | #FFFFFF    | #181B1F   |
| Text                 | #14161A    | #ECEDEE   |
| Muted text           | #5B616B    | #9AA1AB   |
| Accent (chess green) | #2F6F55    | #5FB894   |
| Border               | #E4E4DE    | #2A2E34   |
| Error (form)         | #B42318    | #F97066   |

**Typography**

- Headings and body: Inter (fallback: system-ui, sans-serif).
- Code and tags: JetBrains Mono (fallback: monospace).
- Base size 17 px, line height 1.6, content width max 720 px for text.

**Layout and components**

- Sticky top bar with name and anchor links; collapses into a simple menu on mobile.
- Hero with large name, one-line identity, and a row of buttons.
- Project cards in a 2-column grid on desktop, 1 column on mobile.
- Timeline as a vertical list with dates on the left.
- Chess block: text and profile link on the left, board on the right (stacked on mobile), with Previous and Next move buttons under the board.
- Contact section in one column at every width: intro text, GitHub and LinkedIn links, then the form (max 560 px). The form has labelled fields, a character counter for the message, error messages under the fields, one primary Send button, a status message (sending, sent, error) announced to screen readers, and a one-line privacy note under the form.
- Light/dark toggle in the top bar, defaulting to the system setting.

**Responsive breakpoints:** 640 px (mobile to tablet), 960 px (tablet to desktop). Mobile first.

**Accessibility:** contrast ratio at least 4.5:1, visible focus states, semantic HTML (header, main, section, footer), alt text on images, keyboard-navigable menu, visible labels on all form fields.

## 5. Technology

| Area      | Choice                                           | Reason                                             |
| --------- | ------------------------------------------------ | -------------------------------------------------- |
| Framework | SvelteKit 3 with the static adapter              | I already know Svelte; produces a fast static site |
| Language  | TypeScript (JavaScript acceptable)               | Safer, shows modern practice                       |
| Styling   | Plain CSS with CSS variables (theme tokens)      | Simple, no dependencies, easy dark mode            |
| Content   | Project data in a local JSON or Markdown file    | Easy to edit without touching components           |
| Fonts     | Self-hosted Inter and JetBrains Mono             | Faster, no third-party requests                    |
| Icons     | Inline SVG; brand logos from Font Awesome Free   | No icon font needed; CC BY 4.0, credited in code   |
| Analytics | Plausible or Cloudflare Web Analytics (optional) | Privacy-friendly, no cookie banner                 |
| Contact   | Managed Azure Function + Pushbullet              | Instant phone notification, no email setup, free   |

**Alternative considered:** Astro, if a Markdown blog becomes important. Python backends (Flask, Django) and Laravel were rejected because a portfolio does not need a server.

**Chess ratings:** the page stays static, and one small serverless function (`/api/chess`, a managed Azure Function in the Static Web App) supplies two live values. The Chess.com Published-Data API gives the online rating (no key; requests are sent one at a time, with an identifying User-Agent). The ChessTools ratings API gives the official FIDE rating for my FIDE ID. The function caches Chess.com for 1 hour and FIDE for 24 hours, because FIDE publishes rating lists monthly, and returns both values as one JSON response. The cache lives in the function's memory, so it is best effort: a restarted or extra function instance fetches again, which Chess.com allows for serial requests. The response also carries `Cache-Control: public, max-age=300`, so a visitor's browser reuses it for 5 minutes (see D14). Managed functions support Node.js up to 22, so the function runs on Node 22 while the site builds on Node 26 (D28).

**Fallback:** the page ships with the last known ratings and their date in `chess.json`, shows them immediately, and replaces them when the live response arrives. If either API fails, the old value stays visible.

**FIDE response (tested):** `GET https://api.chesstools.org/fide/{fide_id}` returns flat JSON and worked without an API key or authentication header. The fields used are `rating` (a number), `name`, `title` and `country`. The response has no rating-list date, so the function adds its own fetch timestamp. `k_factor` arrives as a string, so it is ignored.

**Error handling and licence:** an unknown FIDE ID returns HTTP 404 with `{"detail": "Player not found"}`. The function treats any non-200 answer, 404 included, as "no fresh value" and keeps the stored fallback. The ChessTools code is published under the MIT licence, which allows free use. The licence says nothing about the hosted API's availability or limits, so the function keeps traffic minimal (one request per day, cached for 24 hours). `rating` is the FIDE classical rating, so the page labels it "FIDE classical". If a key is ever required, it lives in the function's secrets, never in the page.

**Function output (draft contract):**

```json
{
	"chesscom": {
		"blitz": { "rating": 2254, "lastGame": "2026-07-31" },
		"bullet": { "rating": 2089, "lastGame": "2026-11-04" },
		"rapid": { "rating": 2206, "lastGame": "2023-03-01" },
		"daily": { "rating": 2077, "lastGame": "2026-03-29" }
	},
	"fide": { "classical": 2131 },
	"fetchedAt": "2026-11-04T14:32:31Z"
}
```

The values above come from the real responses for my accounts. The function reads `chess_blitz`, `chess_bullet`, `chess_rapid` and `chess_daily` from the Chess.com stats response, takes `last.rating` and converts `last.date` (a Unix timestamp in seconds) to a date. **Display rule:** the page shows only formats with a game in the 12 months before `fetchedAt` (not before "now", so the prerendered page and the browser agree). Today that means blitz, bullet and daily; rapid is hidden because the last rapid game was in March 2023. Chess960, tactics and puzzle rush are ignored.

**Contact form:** the form sends `POST /api/contact` with a JSON body `{ "name", "email", "message", "website" }` (`website` is the hidden honeypot). The function, a second managed Azure Function in `api/`, checks the input: name 1 to 100 characters, email up to 254 characters and shaped like an address, message 1 to 3,000 characters; request bodies over 16 KB are rejected before parsing. The browser checks the same limits first (`src/lib/contact-form.ts`; a unit test keeps both sets equal). If the honeypot is filled, the function answers 200 without sending anything. Otherwise it sends a Pushbullet note:

```
POST https://api.pushbullet.com/v2/pushes
Access-Token: <PUSHBULLET_TOKEN application setting>
Content-Type: application/json

{ "type": "note", "title": "Website: <name>", "body": "<email>\n\n<message>" }
```

The function answers 200 (sent), 400 with the invalid fields (`{ "error": "invalid_input", "fields": ["email"] }`), or 502 when Pushbullet fails or `PUSHBULLET_TOKEN` is missing, always with `Cache-Control: no-store`. It never returns the token or internal error details, and its logs never contain the token or the message. The page shows a success message, marks the invalid fields, or shows an error that points to LinkedIn. With no device given, Pushbullet delivers the note to all devices on my account. A free account can send 500 pushes per month; beyond that pushes fail and the error message points to LinkedIn (see D16 and D17).

## 6. URL, domain and hosting

- **Domain:** martinhosek.cz. The site's address is **https://www.martinhosek.cz**; `https://martinhosek.cz` redirects to it with `301` (D20).
- **Registrar and DNS:** WEDOS. A .cz domain costs 160 Kč per year without VAT (193.60 Kč with VAT) for both registration and renewal, per WEDOS help, checked on 12 November 2026. DNS: `www` is a CNAME and the bare domain an ALIAS to the Static Web App, plus a TXT record for Azure's validation (D20).
- **Hosting:** Azure Static Web Apps, Free plan (free SSL, up to 2 custom domains). It also runs the chess and contact functions as managed Azure Functions.
- **Deployment:** pushing a version tag `vX.Y.Z` on `main` triggers the Azure pipeline, which builds the tagged commit and deploys it (D19). Merging a pull request deploys nothing.
- **Email:** none on the site (D17), so no email address or forwarding is needed for the domain.
- **Estimated cost:** domain about 194 Kč per year with VAT; hosting free.

## 7. Repository structure

```
personal-website/
├─ src/
│  ├─ routes/+page.svelte        # the single page
│  ├─ lib/components/            # Hero, ProjectCard, Timeline, Skills, ChessBoard, ContactForm, ...
│  ├─ lib/data/projects.json     # project content, chess.json
│  └─ app.css                    # theme variables, base styles
├─ static/                       # CV-hosek-martin.pdf, favicon, social preview image, staticwebapp.config.json (API runtime, redirects)
├─ api/                          # managed Azure Functions (Node 22, own package.json): /api/chess, /api/contact
│  └─ local.settings.example.json  # placeholder settings; the real local.settings.json is gitignored
├─ scripts/chess-check.mjs       # calls the real chess APIs: npm run chess:check
├─ docs/
│  ├─ SPEC.md                    # this specification
│  └─ DECISIONS.md               # decision log
├─ .github/workflows/ci.yml      # CI checks on pull requests (GitHub Actions)
├─ azure-pipelines.yml           # build and deploy to Azure Static Web Apps
├─ vite.config.ts                # SvelteKit 3 config, static adapter, Vitest
├─ CLAUDE.md                     # instructions for Claude Code
└─ README.md
```

## 8. Quality requirements

- **Performance:** Lighthouse score 95+ in all four categories; page weight under 500 KB without images (the chess board script loads lazily and is excluded from first load). Measured on the live site on 20 November 2026 (Lighthouse 13.5, incognito): 100 in all four categories on mobile and desktop, 245 KiB (D18).
- **SEO:** title, meta description, Open Graph image, sitemap, `lang` attribute. Settings in `src/lib/data/site.json`; tags that need an absolute URL are added once `url` is set there (see D15). The site is registered in Google Search Console as a Domain property, with the sitemap submitted (D29).
- **Privacy:** no cookies, no tracking beyond privacy-friendly analytics. The contact form collects only name, email and message; the site stores nothing, and messages pass through Pushbullet to my phone. A one-line note under the form says this.
- **Browser support:** current versions of Chrome, Firefox, Safari, Edge.

## 9. Deployment and costs

GitHub Actions check every pull request. Merged pull requests collect on `main`; when I push a version tag `vX.Y.Z` on `main`, Azure Pipelines builds that commit and deploys it to Azure Static Web Apps (D19). The only running cost is the domain name.

| Part                                         | Cost                  | Note                                                                                                                                   |
| -------------------------------------------- | --------------------- | -------------------------------------------------------------------------------------------------------------------------------------- |
| Hosting (Azure Static Web Apps, Free)        | Free                  | 100 GB bandwidth per month per subscription, no paid overage; 250 MB per environment; 3 preview environments; 2 custom domains; no SLA |
| API functions (`/api/chess`, `/api/contact`) | Free (to verify)      | Managed Azure Functions inside the Static Web App on Node.js 22; whether they add any cost on the Free plan is still to be verified    |
| Monitoring (logs and error alert)            | Free (to verify)      | Application Insights for the functions with a 0.023 GB/day cap, under the free 5 GB per month; email alert on `FunctionErrors` (D23)   |
| Pushbullet (free account)                    | Free                  | 500 pushes per month; pushes beyond the limit fail, and the error message points to LinkedIn                                           |
| Azure Pipelines (private project)            | Free                  | 1 Microsoft-hosted parallel job, 1,800 minutes per month, 60 minutes per run; confirmed active in my organization                      |
| GitHub Actions                               | Free                  | Free for standard runners in public repositories, so the repository stays public                                                       |
| Domain                                       | about 194 Kč per year | .cz at WEDOS: 160 Kč without VAT, checked 12 November 2026                                                                             |

Figures come from the official Microsoft pages [Static Web Apps quotas](https://learn.microsoft.com/azure/static-web-apps/quotas), [Static Web Apps plans](https://learn.microsoft.com/azure/static-web-apps/plans), [Static Web Apps languages and runtimes](https://learn.microsoft.com/azure/static-web-apps/languages-runtimes) and [Azure Pipelines parallel jobs](https://learn.microsoft.com/azure/devops/pipelines/licensing/concurrent-jobs), read on 6 November 2026, from the [GitHub Actions billing](https://docs.github.com/en/actions/reference/usage-limits-billing-and-administration) page, read on 4 November 2026, from the [Pushbullet API docs](https://docs.pushbullet.com/), read on 12 November 2026, and from the [Static Web Apps build configuration](https://learn.microsoft.com/azure/static-web-apps/build-configuration) and [AzureStaticWebApp@0 task](https://learn.microsoft.com/azure/devops/pipelines/tasks/reference/azure-static-web-app-v0) pages, read on 17 November 2026. Check them again before launch.

**Deployment steps**

1. Public GitHub repository (done). It holds no secrets.
2. Azure DevOps organization with a private project (done). New organizations can no longer create public projects.
3. Done 20 November 2026. In the Azure portal, create a Static Web App on the Free plan, region West Europe. Choose a deployment source other than GitHub, so Azure doesn't add its own GitHub Actions workflow (confirmed: deployment source Other).
4. Done 20 November 2026. Copy the Static Web App's deployment token and store it as a secret variable in the Azure pipeline, never in the repository.
5. Done 20 November 2026 (PR #18). Add `azure-pipelines.yml`: on a push to `main`, install Node from `.nvmrc`; build the site (`npm ci`, `npm run build`); build the API (`npm ci --prefix api`, `npm run build --prefix api`, then `npm prune --omit=dev --prefix api`, so only runtime packages are uploaded); deploy with the `AzureStaticWebApp@0` task: `app_location: build`, `output_location: ''`, `api_location: api`, `skip_app_build: true`, `skip_api_build: true`, and the token from the secret variable `deployment_token` (see D13).
6. Done 20 November 2026. Add the application setting `PUSHBULLET_TOKEN` in the Static Web App before the first deploy, so the contact form works from the start.
7. Done 20 November 2026. Create the pipeline in Azure DevOps from the GitHub repository and run the first deploy. The site appears at its `*.azurestaticapps.net` address with HTTPS; test it there, including `/api/chess` and a real message through the contact form.
8. Done 3 December 2026. The domain is bought and both `www.martinhosek.cz` and `martinhosek.cz` are custom domains of the Static Web App (the Free plan's 2), with `www` as the default domain, so the bare domain redirects to it. HTTPS certificates are free. `url` in `src/lib/data/site.json` is set (D15, D20).
9. Optional later: preview deployments for pull requests (the Free plan allows 3 preview environments).

**Releases (D19, D27)**

1. Merge the pull requests for the release into `main`. Nothing is deployed yet.
2. On an up-to-date `main`: `git tag -a vX.Y.Z -m "vX.Y.Z"` and `git push origin vX.Y.Z`. Versions follow SemVer: MAJOR for a redesign, MINOR for new sections or features, PATCH for fixes and text changes.
3. The tag starts the Azure pipeline. Its first step stops the run unless the tag is `vMAJOR.MINOR.PATCH` and points to a commit on `main`.
4. The pipeline records the run as a GitHub deployment to `production` (in progress, then success or failure, with a link to the site). Its token is a fine-grained GitHub token with only "Deployments: Read and write", stored as the secret pipeline variable `github_deployments_token`.
5. When the deployment succeeds, `.github/workflows/release.yml` creates the GitHub release for the tag with notes generated from the merged pull requests. A failed deploy creates no release.
6. Rollback: run the pipeline manually in Azure DevOps for an older tag; its release already exists and is left as it is. Tags are never moved or deleted; a tag ruleset on `v*` blocks it.

**Branch protection (active since 5 November 2026)**

A GitHub ruleset on `main` requires a pull request for every change (0 required approvals, because I work alone), and blocks force pushes and branch deletion. Pull requests are merged with a merge commit, so linear history is not required. The CI jobs `checks` and `lighthouse` are required status checks in the ruleset (`checks` since 20 November 2026, `lighthouse` since 10 December 2026, D26), so a pull request cannot be merged while either fails. Details are in [DECISIONS.md](DECISIONS.md).

**GitHub Actions (checks and uptime)**

Azure Pipelines builds and deploys the site, so Actions run quality checks on every pull request and every push to `main`. A failed check shows as a red mark before anything is merged. A second workflow, `.github/workflows/uptime.yml`, checks the live site, the bare-domain redirect and both API functions every hour and emails me when a run fails (D24). A third, `.github/workflows/release.yml`, creates the GitHub release after a successful deploy (D27). The ratings come from the chess function, so no scheduled job builds them.

The workflow is `.github/workflows/ci.yml`. It uses `actions/checkout@v6` and `actions/setup-node@v6`, reads the Node version from `.nvmrc`, caches npm, and runs two jobs, `checks` and `lighthouse` (D26), both required status checks in the ruleset.

The steps are: install dependencies (`npm ci`), lint, type check, run the unit tests (including the parsing of the Chess.com and FIDE responses and the contact form validation in `api/`), test the production build, and build the API package. Action versions were checked on 5 November 2026.

**Lighthouse CI (D26):** the `lighthouse` job builds the site without the call to `/api/chess` (`VITE_SKIP_LIVE_RATINGS=true`), runs Lighthouse CI 5 times on the build (`lighthouserc.json`) and fails when the median score of any of the four categories is below 0.95, the target from section 8. The reports are kept as a workflow artifact for 14 days.

## 10. Content to prepare before building

State checked against the repository on 20 November 2026.

- [x] Hero line and About text (English), in `profile.json` and `about.json`
- [x] 5 projects with description, stack and link, in `projects.json`: Rating Radar, Internal documentation chatbot, Centrum rovnátek, News monitoring service, and this website
- [x] Current CV as PDF (one page), added 12 November 2026
- [ ] Professional photo (optional; see section 12)
- [x] Social preview image (text only), added 12 November 2026
- [x] LinkedIn URL, in `profile.json`
- [x] Permission check for the client work shown (the four projects other than this website): my former employer approved the texts exactly as they are on the site, 11 December 2026
- [x] Chess: Chess.com username (`hrasek`) and FIDE ID (`345652`), decided 12 November 2026
- [ ] Chess: personal text has 1 sentence in `beyond-code.json` (2 to 3 planned); a favourite game as PGN only if the board is shown (see section 12)
- [x] Pushbullet account and access token; test note received on Android, 17 November 2026; contact form tested on the live site, 20 November 2026
- [ ] Contact form copy: labels, success and error messages, privacy note (English); a draft is in `contact.json`

## 11. Milestones

1. **Week 1:** finalise content and approve the design mockup.
2. **Week 2:** build the page in SvelteKit, responsive and with dark mode, including the chess section.
3. **Week 3:** polish (accessibility, performance, SEO), connect domain, deploy.
4. **Launch:** add the URL to the CV, GitHub profile and LinkedIn.

## 12. Open decisions

- Licence for the code (for example MIT; personal content not licensed for reuse)
- Whether to include a photo
- Whether to add a blog after launch
- Whether to show an interactive board with a favourite game, or only profile link and rating
