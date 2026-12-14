# Decisions

A log of decisions about the personal website. Each entry says what was
decided and why. Don't reopen a decision unless there is a new reason. To
change one, add a new entry that supersedes it and mark the old one as
superseded.

Entries D1 to D5 were made before this log existed and are recorded here on
5 November 2026. The full details are in [SPEC.md](SPEC.md).

## D1: One static page with SvelteKit

- **Decision:** one scrolling static page built with SvelteKit and
  `adapter-static`, TypeScript, and plain CSS with CSS variables. Light and
  dark mode, defaulting to the system setting.
- **Why:** I already know Svelte, a static page is fast and cheap to host,
  and plain CSS keeps dependencies at zero.
- **Rejected:** Astro (only worth it for a Markdown blog); Flask, Django and
  Laravel (a portfolio doesn't need a server).

## D2: Hosting and repository

> Hosting part superseded by D13 (6 November 2026). The plan to rename the
> repository is superseded by D25 (10 December 2026): it keeps its name.
> D24 adds a scheduled uptime check to the GitHub Actions checks.

- **Decision:** Cloudflare Pages hosts the site and deploys every push to
  `main`. The repository `personal-website` on GitHub is public; it will be
  renamed to match the domain later. GitHub Actions run checks only.
- **Why:** Cloudflare Pages is free, includes HTTPS and also runs the chess
  function. Actions are free for standard runners in public repositories.

## D3: Scope at launch

> Contact-form part superseded by D16 (17 November 2026). No blog and no
> football section still apply.

- **Decision:** no blog, no football section and no contact form at launch.
- **Why:** less to build and maintain. A plain email link avoids spam.

## D4: Chess ratings

> Where the function runs is superseded by D13: a managed Azure Function
> instead of a Cloudflare Pages Function. The behaviour below is unchanged.

- **Decision:** one Cloudflare Pages Function, `/api/chess`, returns
  Chess.com ratings (cached 1 hour) and the FIDE classical rating (cached
  24 hours, ChessTools API). The page ships stored fallback values and keeps
  them if an API fails. Chess.com formats with no game in the last 12 months
  are hidden. Chess.com requests are sent one at a time with an identifying
  User-Agent.
- **Why:** the page stays static, ratings stay current, and traffic to both
  APIs stays minimal.

## D5: No secrets or personal email in the repository

- **Decision:** never put secrets, tokens or my email address into code,
  docs, commits or requests.
- **Why:** the repository is public.

## D6: Ruleset on `main` (5 November 2026)

- **Decision:** a GitHub ruleset on the default branch, enforcement Active:
  - pull request required before merging, 0 required approvals
  - force pushes blocked, deletion restricted
  - "Require linear history" off (it would block merge commits, see D7)
  - empty bypass list, so the rules apply to me too
  - required status check: the CI job `checks` (confirmed active on
    20 November 2026); since 10 December 2026 also `lighthouse` (D26)
- **Why:** every change is reviewed in a PR and checked by CI before it
  reaches production. 0 approvals because GitHub doesn't let me approve my
  own PR.

## D7: Merge commits only (5 November 2026)

- **Decision:** PRs are merged with a merge commit. Squash and rebase
  merging are disabled in the repository settings. Pushed commits are never
  rewritten (no force push, no amend, no rebase); mistakes are fixed with a
  new commit.
- **Why:** an honest history that shows every commit as it was pushed, with
  the same hashes. Rebase merging would keep the commits but give them new
  hashes.

## D8: Branch names and commit messages (5 November 2026)

- **Decision:** branches are `<type>/<short-description>` (lowercase,
  hyphens, for example `feat/hero-section`). Commit messages and PR titles
  follow Conventional Commits 1.0.0. The types are `feat`, `fix`, `docs`,
  `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore` and `revert`.
- **Why:** branch names and commit messages use the same vocabulary, and
  the convention is widely known.
- **Where:** the full convention is in my personal Claude Code rules
  (`~/.claude/rules/git-conventions.md`). The summary is in `README.md` and
  `CLAUDE.md`.

## D9: Documentation lives in the repository (5 November 2026)

- **Decision:** `CLAUDE.md`, `docs/SPEC.md` and `docs/DECISIONS.md` are the
  repository copies of the project docs. After an important decision,
  update both the repository and the claude.ai project.
- **Why:** Claude Code works locally and can only see the repository.

## D10: SvelteKit 3, configured in `vite.config.ts` (5 November 2026)

- **Decision:** the project was created with `sv create` (sv 1.3.0) and uses
  SvelteKit 3. The adapter (`adapter-static`) and the Vitest setup live in
  `vite.config.ts`. All pages are prerendered via `src/routes/+layout.ts`.
- **Why:** SvelteKit 3 no longer supports `svelte.config.js`, so the spec's
  repository structure was updated.

## D11: Unit tests in Node only (5 November 2026)

- **Decision:** Vitest runs in the Node environment. The browser mode the
  scaffold added (Playwright with Chromium) was removed. `npm test` runs
  `vitest run --passWithNoTests`, so CI passes before the first test exists.
- **Why:** the planned tests (parsing the chess API responses) don't need a
  browser, and CI stays fast without downloading Chromium.
- **Later:** component tests in a browser can be added in their own PR.

## D12: Node.js 24 (5 November 2026)

> The Cloudflare details are obsolete since D13. The pin itself stays:
> GitHub Actions and the Azure pipeline both use `.nvmrc`. The version is
> superseded by D28 (11 December 2026): Node.js 26.

- **Decision:** `.nvmrc` pins Node.js 24, which Cloudflare Pages and
  `actions/setup-node` both read. `package.json` has
  `"engines": { "node": ">=24" }`, and `.npmrc` has `engine-strict=true`,
  so `npm install` refuses an older Node locally.
- **Why:** 24 is an LTS line and is what I have installed (24.14.1).
  Without a pin, Cloudflare would build with its default (22.16.0, per its
  build image docs on 5 November 2026). The Cloudflare v3 build image does
  not read `engines`, so the `.nvmrc` file is what counts there.
- **Later:** move to Node 26 (Active LTS) in its own PR.

## D13: Azure Static Web Apps and Azure Pipelines (6 November 2026)

> The deploy trigger is superseded by D19 (2 December 2026): the pipeline
> deploys only version tags, not every merge to `main`.

- **Decision:**
  - Hosting moves from Cloudflare Pages to **Azure Static Web Apps, Free
    plan**.
  - **Azure Pipelines** builds the site and deploys it after every merge to
    `main`. The pipeline lives in `azure-pipelines.yml` and runs in a
    **private** Azure DevOps project.
  - **GitHub Actions keeps the checks** on every pull request (no change).
  - The chess API becomes a **managed Azure Function** in the Static Web App
    (`api/` folder). It runs on Node.js 22; the site still builds on Node 24.
- **Why:** the site's own deployment shows the Azure DevOps skill from my CV
  in practice. The cost stays at zero; only the domain costs money.
- **Facts checked on 6 November 2026** (Microsoft docs):
  - Static Web Apps Free: 100 GB bandwidth per month per subscription, no
    paid overage, 250 MB per environment, 3 preview environments, 2 custom
    domains, free SSL, no SLA (intended for personal projects).
  - Deployment from Azure Pipelines uses the `AzureStaticWebApp@0` task
    (Linux agents only). We build ourselves and deploy with
    `skip_app_build: true`. The deployment token is a secret pipeline
    variable, never in the repository.
  - Managed functions support Node.js up to 22 (`node:22`).
  - Azure Pipelines, private project: 1 Microsoft-hosted parallel job,
    1,800 minutes per month, 60 minutes per run. Confirmed active in my
    organization; no grant request needed.
  - New Azure DevOps organizations can no longer create public projects, so
    the project is private. The pipeline runs aren't public; the YAML in
    the public GitHub repository is what shows the work.
- **Open, to verify in later PRs:**
  - whether managed functions add any cost on the Free plan (the caching
    question is settled in D14)
  - whether deploy results can be shown on GitHub (commit status or README
    badge) for a private Azure DevOps project
  - email forwarding for the domain: no longer needed, because the site
    shows no email address (D17)
- **API build, answered on 17 November 2026:** the `AzureStaticWebApp@0`
  task has separate `skip_app_build` and `skip_api_build` inputs. Microsoft's
  build configuration docs describe building the API yourself, setting
  `skip_api_build: true` and pointing `api_location` at the built API. The
  pipeline therefore builds both the site and the API and the task only
  uploads them (SPEC.md, section 9, step 5).
- **Rejected:** Kubernetes with Argo CD. A cluster costs money every month
  and needs maintenance, which is too much for a static page. Better shown
  in a separate project that needs it, featured on the site.
- **Supersedes:** D2 (hosting part), D4 (where the function runs) and the
  Cloudflare details of D12.

## D14: Chess API implementation (12 November 2026)

- **Decision:**
  - `api/` is a separate npm package: TypeScript, Azure Functions Node.js
    programming model v4, compiled with `tsc`. It runs on Node.js 22 in
    Static Web Apps (`apiRuntime` is `node:22` in
    `static/staticwebapp.config.json`); the site and CI stay on Node 24.
  - Chess.com username `hrasek` and FIDE ID `345652` are in
    `api/src/lib/config.ts`; application settings `CHESSCOM_USERNAME` and
    `FIDE_ID` override them. They are public data, not secrets.
  - Requests are serial (Chess.com first, then FIDE), with a 5-second
    timeout and the User-Agent
    `personal-website/1.0 (username: hrasek; +https://github.com/hrasek/personal-website)`.
  - Cache in memory: Chess.com 1 hour, FIDE 24 hours. A failed refresh
    keeps the last good value; a source that never succeeded is `null`.
    The response has `Cache-Control: public, max-age=300`.
  - The page validates the answer strictly and replaces each source
    separately; on any error it keeps the stored values from `chess.json`.
- **Why:** simplest setup that meets the spec without paid services.
  Serial access to the Chess.com API is unlimited, so extra fetches after
  a function restart are harmless.
- **Not chosen:** Azure Table Storage as a shared cache (extra resource and
  setup for little benefit); Node 24 for the API, which needs a linked
  Functions app and the paid Standard plan; fetching the ratings at build
  time with a daily scheduled pipeline (simpler, but ratings up to a day
  old).
- **Facts checked on 12 November 2026:** Static Web Apps lists `node:22`
  as the managed functions runtime; Azure Functions v4 supports Node 22 and
  24 in standalone Function Apps; Chess.com documents unlimited serial
  access and asks clients for an identifying User-Agent.
- **Verified after the first deploy (20 November 2026):** `/api/chess`
  answers on the live site with live ratings, and the built-in metrics show
  no function errors (D18).

## D15: SEO, icons and social preview (12 November 2026)

- **Decision:**
  - Title, description and the social preview settings live in
    `src/lib/data/site.json`, rendered by `SeoHead.svelte`.
  - `site.json` has `"url": null` until the domain is decided. While it is
    `null`, the build leaves out everything that needs an absolute URL: the
    canonical link, `og:url`, `og:image`, the sitemap entries and the
    `Sitemap:` line in `robots.txt`. `sitemap.xml` and `robots.txt` are
    prerendered routes, so setting the URL once updates all of them.
  - Icons: a bold `MH` monogram, white on the text colour (#14161A), drawn
    on a 16x16 pixel grid so it stays sharp at small sizes (`favicon.svg`,
    `favicon.ico`, `apple-touch-icon.png`). Social preview: a text-only
    1200x630 `og-image.png` (no photo; that decision is still open).
  - Small CSS files are inlined into the HTML (`inlineStyleThreshold`), so
    they don't block the first paint.
- **Why:** a placeholder domain in the canonical link or sitemap would be
  indexed and is worse than no tag at all.
- **Measured on 12 November 2026** (local production build, Lighthouse 12,
  mobile): Performance 95 to 98, Accessibility 100, Best Practices 96, SEO
  100; desktop Performance 100. Page weight 251 KiB. axe-core found no
  violations in light or dark mode at 375 and 1280 px. Best Practices loses
  points only because `/api/chess` doesn't exist in `vite preview`.
- **Done 3 December 2026 (#22):** `url` in `site.json` is
  `https://www.martinhosek.cz`. To check after the release: the preview in
  a social card validator.

## D16: Contact form with Pushbullet notifications (17 November 2026)

> The email-link fallback is superseded by D17 (17 November 2026): the site
> shows no email address, and a failed send points to LinkedIn. The
> pipeline question under "To verify" is answered in D13.

- **Decision:**
  - The Contact section gets a short form: name, email, message (1 to
    3,000 characters) and a hidden honeypot field `website`. The email
    link stays next to the form as a fallback.
  - The form posts JSON to `/api/contact`, a second managed Azure Function
    in the existing `api/` package. It validates the input, answers a
    filled honeypot with success without sending anything, and sends a
    Pushbullet "note" to my phone. It returns 200 (sent), 400 (invalid
    input) or 502 (Pushbullet failed). On any error the page shows the
    email link.
  - The Pushbullet access token is the application setting
    `PUSHBULLET_TOKEN` in the Static Web App. Locally it lives in
    `api/local.settings.json`, which is gitignored; the repository has only
    `api/local.settings.example.json` with a placeholder. The token never
    goes into code, docs, commits or chats (see D5).
  - The site stores nothing. A short note under the form says what is
    collected and that messages pass through Pushbullet.
  - No captcha and no third-party scripts at launch.
- **Why:** visitors without a mail client can write in a few seconds; I get
  an instant notification on my phone; the function is small backend work
  in the existing architecture and costs nothing.
- **Not chosen:**
  - a personal server (WEDOS VPS, Azure VM, App Service or Container Apps):
    extra cost and maintenance for one HTTP call, and linking your own
    backend to Static Web Apps needs the paid Standard plan
  - a third-party form service: messages go through another company, with
    monthly limits on free tiers
  - sending email (for example Azure Communication Services): needs DNS
    setup on a domain that isn't decided yet
  - Cloudflare Turnstile or another captcha: a third-party script that
    works against the performance and privacy targets
- **Facts checked on 12 and 17 November 2026:**
  - Pushbullet API docs: free accounts can send 500 pushes per month; more
    returns an error. Pushes are created with
    `POST https://api.pushbullet.com/v2/pushes` and an `Access-Token`
    header.
  - Microsoft docs: managed functions in Static Web Apps support HTTP
    triggers only; application settings reach the API as environment
    variables and are encrypted at rest.
  - Tested on 17 November 2026: a note sent with `curl` arrived on my
    Android phone.
- **To verify:**
  - that the pipeline builds `api/` correctly: done. The pipeline
    builds the API itself and deploys with `skip_api_build: true` (D13);
    both functions work on the live site since 20 November 2026 (D18).
  - the monthly push count after launch. If spam appears, add rate
    limiting or a captcha as a new decision.
- **Supersedes:** the contact-form part of D3.

## D17: Contact form without an email address (17 November 2026)

- **Decision:**
  - My email address appears nowhere on the site or in the repository. The
    Contact section has the form plus GitHub and LinkedIn links.
  - If sending fails, the form says so and points to LinkedIn. Without
    JavaScript, a short note points to LinkedIn instead of the form.
  - The Contact section is one column at every width: intro text, the
    GitHub and LinkedIn links, then the form (max 560 px wide).
  - Limits, the same in the browser (`src/lib/contact-form.ts`) and in the
    API (`api/src/lib/contact.ts`), kept equal by a unit test: name 1 to 100
    characters, email up to 254 characters and shaped like an address,
    message 1 to 3,000 characters. The API also rejects request bodies over
    16 KB before parsing them.
  - A 400 answer lists the invalid fields
    (`{ "error": "invalid_input", "fields": ["email"] }`) and the form marks
    them. A missing `PUSHBULLET_TOKEN` gives 502 and the log line
    "PUSHBULLET_TOKEN is not set". The function answers with
    `Cache-Control: no-store`, and its logs never contain the token or the
    visitor's message.
  - Form errors use a new colour token, `--color-danger`: #B42318 in light
    mode and #F97066 in dark mode, both above 6:1 contrast on the background
    and on surfaces.
  - The form copy in `src/lib/data/contact.json` is a draft
    (`TODO(content)`).
- **Why:** an address on a public page and in a public repository attracts
  spam (and D5 keeps it out of the repository anyway). Recruiters already
  use LinkedIn. Without an email address, no email forwarding is needed for
  the domain. One column looked calmer than form and text side by side.
- **Trade-off:** visitors who would rather copy an email address can't.
- **Checked on 17 November 2026:** lint, type check, 66 unit tests and both
  builds pass; axe-core found no violations in the Contact section in light
  and dark mode at 375 and 1280 px, with the error messages showing.
- **Supersedes:** the email-link fallback in D16; the email forwarding
  question in D13 and in SPEC.md, section 12.

## D18: First deploy and monitoring (20 November 2026)

> The custom domain is connected since D20; the open point about it is
> answered there. "No Application Insights" is superseded by D23
> (8 December 2026).

- **Decision:**
  - The Static Web App `personal-website` runs in the resource group
    `rg-personal-website`, Free plan, with deployment source "Other". Its
    region (where the functions run) is in the US East: an Azure Policy on
    my subscription blocks West Europe, which shows as two failed "'deny'
    Policy action" entries in the Activity log. The Azure pipeline from
    `azure-pipelines.yml` deploys it after every merge to `main`; its first
    run worked on 20 November 2026.
  - The site is live at its generated `*.azurestaticapps.net` address until
    the custom domain is connected. The address is in the Azure portal; it
    is left out of this public repository on purpose, so search engines
    don't pick it up before the real domain exists.
  - `PUSHBULLET_TOKEN` is set as an application setting in the Production
    environment. Both functions work on the live site; a test message
    through the contact form arrived on my phone.
  - Monitoring uses the built-in Static Web Apps metrics (`FunctionHits`,
    `FunctionErrors`, `SiteHits`, `SiteErrors`) under Monitoring > Metrics,
    pinned to a private portal dashboard. **No Application Insights.**
- **Why the US region is fine:** the static pages are served from
  Microsoft's global network close to every visitor, whatever the region.
  Only the two functions run in the US, which adds network time to their
  calls from Europe; for ratings loaded in the background and for sending
  a form, that isn't noticeable, and Lighthouse measured 100 with this
  setup.
- **Why no Application Insights:** it is priced separately from Static Web
  Apps. Azure Monitor's first 5 GB per month per billing account are free,
  so it would very likely cost nothing here, but the metrics already show
  whether the functions are called and whether they fail. Turn it on only
  when a real problem needs the log lines (`traces`).
- **Lighthouse on the live site (13.5, 20 November 2026, incognito):** 100
  in Performance, Accessibility, Best Practices and SEO on mobile and on
  desktop. Mobile: first and largest contentful paint 1.3 s, Total Blocking
  Time 0 ms, layout shift 0.001; page weight 245 KiB. A mobile run with
  browser extensions enabled scored 88 in Performance (extensions added
  blocking time), so always measure in an incognito window.
- **Checked:** the CI job `checks` was already a required status check on
  `main` (D6).
- **Still open:** whether the managed functions add any cost on the Free
  plan (D13), checked in the Azure cost view after a few days of traffic;
  the custom domain (SPEC.md, sections 6 and 9).

## D19: Deploy only on version tags (2 December 2026)

- **Decision:**
  - Merging a pull request into `main` deploys nothing. The Azure pipeline
    runs only when a tag `vX.Y.Z` is pushed, and deploys exactly the tagged
    commit. Every deploy therefore has a version, and I decide when to
    release.
  - The first step of the pipeline stops the run unless the build is for a
    tag, the tag matches `vMAJOR.MINOR.PATCH`, and the tagged commit is part
    of `main`. So nothing reaches production without a pull request and
    passing CI (D6). The checkout fetches the full history for this check.
  - Versions follow SemVer 2.0.0: MAJOR for a redesign or a big change in
    structure, MINOR for new sections or features, PATCH for fixes and text
    changes.
  - Tags are annotated and never moved or deleted; a GitHub tag ruleset on
    `v*` blocks updates and deletion (same spirit as D7). A bad release is
    fixed with the next version.
  - Release: `git tag -a vX.Y.Z -m "vX.Y.Z"` on an up-to-date `main`, then
    `git push origin vX.Y.Z`. Rollback: run the pipeline manually in Azure
    DevOps for an older tag.
  - The first tag is `v1.0.0`, created after this change was merged, so it
    also tested the new trigger. It points to the merge commit of #33
    (`abdfb6d`), whose site content is the same as the deploy of
    20 November 2026 (`ec780b6`); only the pipeline changed.
  - `version` in `package.json` is not kept in sync with the tags; the tag
    is the version.
- **Why:** each release is a deliberate step with a version I can refer to
  and roll back to, and several pull requests can go out together.
- **Facts checked on 1 December 2026** (Microsoft docs, Azure Pipelines
  triggers): a YAML `trigger` can include tags with `tags: include:`, and
  without tag triggers tags don't start the pipeline. An `exclude` without
  an `include` matches nothing, so `branches: exclude: ['*']` turns off
  branch triggers.
- **To verify with the first release:** that merging this change starts no
  run, that pushing `v1.0.0` deploys, and whether a tag created through
  GitHub Releases (instead of the command line) also starts the pipeline.
- **Supersedes:** the deploy trigger in D13 ("after every merge to `main`").

## D20: Custom domain martinhosek.cz (3 December 2026)

- **Decision:**
  - The site's address is **https://www.martinhosek.cz**. The domain
    `martinhosek.cz` is registered at WEDOS and uses WEDOS DNS (NSSET
    WEDOS).
  - Both names are custom domains of the Static Web App (the Free plan's
    limit of 2). `www.martinhosek.cz` is set as the **default domain** in
    Azure, so `https://martinhosek.cz` answers with `301 Moved Permanently`
    to `https://www.martinhosek.cz/`. HTTPS certificates for both names are
    issued and renewed by Azure for free.
  - DNS records at WEDOS (TTL 300):

    | Name     | Type  | Data                                       |
    | -------- | ----- | ------------------------------------------ |
    | `www`    | CNAME | the generated `*.azurestaticapps.net` name |
    | _(none)_ | TXT   | Azure's validation code for the apex       |
    | _(none)_ | ALIAS | the generated `*.azurestaticapps.net` name |

    The generated name stays out of this public repository (D18); it is
    on the Static Web App's Overview page in the Azure portal.

  - `url` in `src/lib/data/site.json` is `https://www.martinhosek.cz`
    (#22, D15), so the canonical link, `og:url` and the sitemap name the
    same address the redirect leads to.
- **Why:** one address for visitors and search engines. WEDOS DNS supports
  ALIAS for the bare domain, which Microsoft recommends over an A record
  (an A record pins the site to one regional host instead of the global
  network).
- **Lessons from the setup:** the TXT record must hold the validation code,
  not the `*.azurestaticapps.net` name; with the two values swapped, Azure
  stays in "Validating". Check with
  `nslookup -type=TXT martinhosek.cz 1.1.1.1`. The record's name is left
  empty for the bare domain.
- **Checked on 3 December 2026:** `curl -I https://martinhosek.cz` returns
  `301` with `Location: https://www.martinhosek.cz/`;
  `https://www.martinhosek.cz` returns `200`. The social preview shows the
  title, description and `og-image.png`.
- **Facts checked on 3 December 2026:** Microsoft's "Set up an apex domain
  in Azure Static Web Apps" (ALIAS after TXT validation; alternatives Azure
  DNS, forwarding to www, or an A record); WEDOS help "DNS - ALIAS, CNAME
  and DNAME records" (ALIAS points the main domain to another name).
- **Answers:** the custom domain point in D18 and the WEDOS DNS question in
  SPEC.md, section 12.

## D21: The CV opens in the browser (4 December 2026)

- **Decision:**
  - The hero button "View CV (PDF)" opens the CV in a new tab, in the
    browser's PDF viewer (`ExternalLink`, with the hidden text "(opens in a
    new tab)"). The `download` attribute is gone; visitors save the file
    from the viewer if they want to.
  - The file is `static/CV-hosek-martin.pdf`, so a saved copy has a useful
    name. `staticwebapp.config.json` redirects the old `/cv.pdf` to it
    with `301`, so links to the old address keep working.
- **Why:** visitors see the CV before deciding to download it, and the
  site stays open behind it.
- **Trade-off:** some mobile browsers download PDFs instead of showing
  them, whatever the link says; that can't be controlled from the page.
- **Facts checked on 4 December 2026** (Microsoft docs, "Configure Azure
  Static Web Apps"): route rules in `staticwebapp.config.json` can
  redirect; valid status codes for a redirect are 301 and 302.
- **To check after the release:** the PDF is served as `application/pdf`
  without `Content-Disposition: attachment`, opens in the viewer in Chrome,
  Firefox, Edge and Safari, and `/cv.pdf` answers with `301`.
- **Differs from the design mockup:** the mockup's button says "Download CV
  (PDF)"; this decision replaces that label.

## D22: Skills groups, and Beyond code beyond chess (4 December 2026)

- **Decision:**
  - Skills has six groups: Languages, Web and APIs, AI and LLMs, Scraping
    and data, Tools, Lab and research (list in SPEC.md, section 3). The
    programming languages are ordered by how well I know them. LabVIEW
    moves from Tools to Lab and research.
  - The Beyond code section is no longer only about chess. Its title is
    "A bit more about me", its anchor `#beyond-code`, and the top menu says
    "Beyond code" instead of "Chess". The component is `BeyondCode.svelte`
    (was `ChessSection.svelte`).
  - Inside it are two blocks with their own headings: "Chess" (text,
    ratings, profile link) and "Languages and licences" (spoken languages
    with levels; my driving, small craft and radiotelephone licences; one
    item per line). The data is grouped the same way in `beyond-code.json`.
  - The Contact section no longer lists languages; they are only in
    Beyond code.
- **Why:** the old list left out most of what I work with (APIs, LLMs,
  authentication) and the physics background. Languages and licences are
  useful facts but not software skills, and a section with them is no
  longer "Chess".
- **Differs from the design mockup:** the mockup's menu has "Chess"; this
  decision replaces it with "Beyond code".
- **Licences as checked on 6 December 2026:** small craft skipper licence
  categories I, C, M and S, and the maritime Short Range Certificate (SRC).
  "Small craft skipper licence" translates "průkaz vůdce malého plavidla";
  it is not an official English name.
- **Checked on 4 December 2026:** lint, type check, 66 unit tests and the
  build pass; axe-core found no violations in the top bar, Skills, Beyond
  code and Contact in light and dark mode at 375 and 1280 px.

## D23: Function logs and error alerts at no cost (8 December 2026)

- **Decision:**
  - The managed functions send their logs to **Application Insights**
    `appi-personal-website`, backed by the Log Analytics workspace
    `log-personal-website` (both in `rg-personal-website`, East US; West
    Europe is blocked by the Azure Policy, see D18). Server side only: no
    Application Insights script on the page, so no cookies and no
    third-party script (SPEC.md, section 8).
  - Cost limits: pricing tier Pay-as-you-go, retention 30 days, daily cap
    0.023 GB/day (the minimum) on both the Application Insights resource
    and the workspace; the effective cap is the lower of the two.
  - Error alert: a metric alert rule "Function errors" on the Static Web
    App (`FunctionErrors`, Total > 0, checked every 5 minutes over 5
    minutes) with the action group `ag-personal-website-email`, which
    sends one email. The address lives only in Azure (D5).
  - A monthly budget in Cost Management emails me at the first actual
    spending, as a safeguard.
  - Logs must never contain `PUSHBULLET_TOKEN` or the text of a contact
    message (D17).
- **Why:** for managed functions, runtime logs exist only through
  Application Insights; the metrics in D18 showed that a function failed,
  not why, and nobody was told.
- **Facts checked on 8 December 2026:**
  - Azure Monitor pricing page and Application Insights FAQ: the first
    5 GB per month of Analytics Logs ingestion per billing account are
    free; 31 days of retention are included. Above that, ingestion is
    billed per GB (the workspace page showed USD 2.30 per GB).
  - Daily cap docs: the cap stops billable collection for the rest of the
    day, but some excess data is still possible and billed. With
    0.023 GB/day the maximum is about 0.7 GB per month, well under the
    free 5 GB, unless other workspaces in the billing account use them up.
  - Azure Monitor pricing page (cs-cz): metric alert rules include 10
    monitored metric time series per month for free, and 1,000 emails per
    month are free. This rule monitors one time series. The alert wizard
    showed the list price, USD 0.10 per month, before the free units.
- **Checked on 8 December 2026:** requests and host logs arrive in
  Application Insights; the action group's test email arrived; the logs
  contain no token and no message text.
- **To verify:** after a few days, Cost Management shows 0 for
  monitoring; whether `FunctionErrors` also counts the 502 answers the
  contact function returns itself (the first real failure will show).
- **Supersedes:** "No Application Insights" in D18.
- **Incident, 8 to 10 December 2026:**
  - 8 December, 22:56 to 23:03 UTC: the functions host reported
    "Unable to create client for AzureWebJobsStorage" (storage that Static
    Web Apps manages for managed functions, not ours) and Azure recycled
    it. The `FunctionErrors` alert fired with value 1. The functions
    worked again afterwards; the last successful request before the next
    problem was on 9 December, 17:37 UTC.
  - Later, until 10 December: `/api/chess` answered 503 "The service is
    unavailable.", the APIs page showed Backend Type "-" for Production,
    and Application Insights had no entries, because no request reached a
    function. **The `FunctionErrors` alert did not fire.** Service Health
    showed no incident.
  - Fixed on 10 December by running the Azure pipeline again for the
    current tag (`v1.1.0`); afterwards Backend Type was "Function App -
    Managed" with both functions. No code change.
  - Lesson: `FunctionErrors` only counts errors of functions that run. A
    check from the outside covers the rest (D24).
- **Recovery steps** when `/api/chess` answers "The service is
  unavailable.":
  1. Static Web App → Settings → APIs: if Backend Type for Production is
     "-", the platform lost the managed functions.
  2. Azure DevOps → the pipeline → Run pipeline → tags → the current
     version tag. The check step accepts it, because the tag is on `main`.
  3. Check that APIs shows "Function App - Managed" and that
     `/api/chess` returns JSON.
  4. If that doesn't help: support request (Azure Static Web Apps,
     managed Functions) with the times and the log lines.

## D24: Hourly uptime check with GitHub Actions (10 December 2026)

- **Decision:**
  - `.github/workflows/uptime.yml` runs every hour at minute 17, on manual
    start, and on pull requests that change it. It checks from the
    outside:
    1. `https://www.martinhosek.cz/` answers 200 and contains the name
    2. `https://martinhosek.cz/` answers 301 to the www address (D20)
    3. `/api/chess` answers 200 with `chesscom`, `fide` and `fetchedAt`
       (values may be `null` when Chess.com or FIDE is down)
    4. `/api/contact` answers 200 and `{ "ok": true }` to a request with
       the honeypot filled, so nothing is sent to Pushbullet (D16)
  - curl retries twice, 15 seconds apart, so a single short blip doesn't
    alert. Each request times out after 20 seconds.
  - A failed run emails me: GitHub notification settings, Actions →
    Email → only failed workflows.
  - GitHub Actions now also run this scheduled check, not only the
    checks on pull requests (extends D2 and D13).
- **Why:** the incident in D23 showed that the `FunctionErrors` alert
  misses a backend that doesn't run at all. Both functions run in one
  managed backend, so checks 3 and 4 cover that case.
- **Not chosen:** Application Insights standard availability tests,
  because they are billed when enabled (Microsoft docs, checked on
  10 December 2026; the exact price per run wasn't published readably);
  an external uptime service (another account with another company).
- **Facts checked on 10 December 2026** (GitHub docs):
  - Standard GitHub-hosted runners are free in public repositories and
    don't use the account's included compute. The check would cost money
    if the repository became private or used larger runners.
  - In a public repository, scheduled workflows are disabled after 60 days
    without repository activity. Re-enable under Actions → Uptime, or by a
    commit that changes the cron line.
  - Notifications for scheduled workflows go to the user who created the
    workflow.
  - Scheduled runs can be delayed or dropped at the start of each hour,
    hence minute 17.
- **Not covered:** Pushbullet failures (the honeypot skips the send) and
  errors in the browser.
- **Checked on 10 December 2026:** the run on PR #42 and a manual run on
  `main` passed.
- **To remember:** about every 50 days without other changes, check that
  the workflow still runs.

## D25: Names stay `personal-website` (10 December 2026)

- **Decision:**
  - The project's identifier is `personal-website` everywhere: the GitHub
    repository, the Azure resources and Azure DevOps. The repository is
    **not** renamed to match the domain; issue #25 is closed as not
    planned.
  - Azure resource names start with a short prefix for the resource type,
    followed by the identifier: `rg-personal-website`,
    `appi-personal-website`, `log-personal-website`,
    `ag-personal-website-email`. New resources follow the same pattern.
  - The Static Web App keeps its name `personal-website` without a prefix.
  - `martinhosek.cz` is the site's address (D20), not the project's name.
- **Why:** the names are already consistent. Azure can't rename resource
  groups or resources; changing the names would mean recreating the
  Static Web App (new generated host name, so new DNS records, domain
  validation, deployment token and application settings) and the
  monitoring resources, with downtime risk and lost logs, for no gain for
  visitors. A name that describes what the project is also survives a
  change of domain.
- **Facts checked on 10 December 2026** (Microsoft docs, Azure Resource
  Manager FAQ; Microsoft Q&A): a resource group can't be renamed, only its
  resources moved to a new group; resources themselves have to be
  recreated to get a new name.
- **Supersedes:** the rename plan in D2.

## D26: Lighthouse CI on every pull request (10 December 2026)

- **Decision:**
  - A second job in `ci.yml`, `lighthouse`, builds the site and runs
    Lighthouse CI (`@lhci/cli` 0.17.0, pinned) on the static build with
    `lighthouserc.json`: 5 runs, and the job fails when the **median**
    score of Performance, Accessibility, Best Practices or SEO is below
    0.95 (SPEC.md, section 8).
  - This build sets `VITE_SKIP_LIVE_RATINGS=true`, so the chess section
    doesn't call `/api/chess`: without Azure the endpoint doesn't exist,
    and the failed request only lowered Best Practices (D15). The
    production build doesn't set the variable and is unchanged.
  - Reports are uploaded as the artifact `lighthouse-reports` (kept
    14 days), not to Lighthouse CI's public temporary storage.
  - `lighthouse` is a **required status check** in the ruleset on `main`
    (D6), like `checks`: a pull request can't be merged while it fails.
- **Why:** nothing enforced the score target; a change that makes the page
  slower or less accessible should show up before it is merged.
- **Measured on 10 December 2026** (Claude's 2-core sandbox, Lighthouse
  CI 0.17.0, mobile defaults): Accessibility, Best Practices and SEO 1.00
  in every run; Performance 0.93 to 0.96 because Total Blocking Time
  varied between 220 and 320 ms on the slow machine. Median 0.96, so the
  job passed; with 3 runs the median was 0.93. GitHub's runners should be
  faster; if Performance turns out flaky there, the next step is
  adjusting the CPU throttling to the runner, not lowering the target.
- **First CI run, PR for #26 (10 December 2026):** the job passed (median
  1.00 in all four categories), but the first of the 5 runs scored
  Performance 0.82 with a Total Blocking Time of 750 ms, while runs 2 to 5
  had 0 to 10 ms and scored 1.00. The first run on a fresh runner is cold
  (Chrome, disk cache, CPU still busy after the build), so the job now
  makes one warm-up run and discards it before the 5 measured runs.
  With the warm-up, all 5 measured runs scored 1.00 in every category, so
  `lighthouse` was made a required check right away.
- **Facts checked on 10 December 2026:** `@lhci/cli` 0.17.0 is the latest
  version on npm and needs Node.js 22.19 or later; the project uses
  Node 24 (D12).

## D27: Deploys and releases on GitHub (10 December 2026)

- **Decision:**
  - The Azure pipeline records every deploy as a **GitHub deployment** to
    the environment `production`: created right after the tag check (in
    progress), then set to success or failure at the end, with
    `https://www.martinhosek.cz` as the environment URL. The repository
    page shows the current state under "Deployments", with the history
    per tag.
  - The pipeline uses a **fine-grained GitHub token** for this repository
    with only "Deployments: Read and write", stored in Azure DevOps as the
    secret pipeline variable `github_deployments_token`. It can't read or
    push code, create tags or change settings.
  - The deployment is created with `required_contexts: []` (the checks run
    on pull requests, not on tags) and `auto_merge: false`.
  - The GitHub steps use `continueOnError`: if GitHub is unreachable or the
    token has expired, the site is still deployed and the run shows a
    warning. The status calls live in `scripts/github-deployment-status.sh`.
  - No link to the Azure run is sent: the Azure DevOps project is private
    and the link would only show its organization name publicly.
  - **GitHub releases are created automatically** by
    `.github/workflows/release.yml`. It runs on GitHub's
    `deployment_status` event and, when a `production` deployment of a
    `vX.Y.Z` tag succeeds, runs
    `gh release create <tag> --verify-tag --generate-notes` with the
    built-in `GITHUB_TOKEN` (`contents: write`). An existing release (made
    by hand or by an earlier deploy of the same tag, as in a rollback) is
    left as it is. A failed deploy creates no release.
- **Why:** people look at the repository, so the deploy state and the
  release history belong on GitHub. Creating the release from the
  deployment event keeps the token in Azure DevOps minimal: creating a
  release needs "Contents: write", which would also allow pushing code.
- **Not chosen:** an Azure Pipelines status badge in the README (only an
  image, and it needs anonymous badge access in Azure DevOps); creating
  the release from GitHub Actions on the tag push (#34's first plan),
  because a release would then exist even when the deploy failed.
- **Facts checked on 10 December 2026** (GitHub docs): creating a
  deployment with a fine-grained token needs "Deployments" (write);
  creating a release needs "Contents" (write); the `deployment_status`
  event runs a workflow when a third party sets a deployment status, but
  not for the state `inactive`.
- **Tested on 10 December 2026** against a local imitation of the GitHub
  API: the deployment and its three states are sent as expected, and a
  rejected token makes only the GitHub steps fail. The release step skips
  non-version tags and existing releases.
- **To remember:** the token expires; renew it in GitHub and update the
  pipeline variable before that date. When it expires, deploys still work
  but GitHub shows no new deployments and no releases are created.
- **To verify with `v1.1.1`:** the deployment appears on GitHub, and the
  release is created automatically. The automation applies from the first
  tag whose commit contains `release.yml`.
- **Supersedes:** creating releases by hand (D19, README); D2 and D13's
  "Actions only run checks" (Actions now also create releases).

## D28: Node.js 26 (11 December 2026)

- **Decision:** the site, CI and the Azure pipeline build on **Node.js 26**:
  `.nvmrc` is `26`, `engines.node` in `package.json` is `>=26` (with
  `engine-strict`, an older Node refuses `npm install`), and
  `@types/node` follows (`^26.6.12`). The API keeps running on Node 22
  (`apiRuntime: node:22`), the limit for managed functions (D13, D14); its
  own `engines` stays `>=22`.
- **Why:** Node 26 "Lithium" has been the Active LTS line since
  28 October 2026, with support until April 2029; Node 24 moved towards
  maintenance. Planned in D12 as its own pull request.
- **Facts checked on 11 December 2026** (Node.js Release Working Group
  schedule): 26.x is Active LTS since 2026-10-28, Maintenance from
  2027-10-20, end of life 2029-04. Latest 26.x on npm: 26.15.0. From
  Node 27 on, every major version becomes LTS.
- **Tested on 11 December 2026** with Node 26.15.0 and npm 11: clean
  `npm ci`, lint, type check, 66 unit tests and the build pass; the API
  package builds. The lockfile changes only in `@types/node` and its
  dependency `undici-types`.
- **To do locally:** install Node 26 before pulling this change, otherwise
  `npm install` refuses to run (`engine-strict`).
- **To verify with the next release:** the Azure pipeline installs Node 26
  from `.nvmrc` (`UseNode@1`) and deploys.
- **Supersedes:** the Node 24 version in D12.

## D29: Google Search Console (11 December 2026)

- **Decision:**
  - The site is registered in **Google Search Console** as a **Domain
    property** for `martinhosek.cz`, which covers `www`, the bare domain
    and both protocols.
  - Ownership is verified with a TXT record `google-site-verification=…`
    at WEDOS (empty name, TTL 300), next to Azure's validation record
    (D20). The record stays permanently, because Google checks it again
    from time to time. The value isn't a secret, but it isn't needed in
    this repository either.
  - The sitemap `https://www.martinhosek.cz/sitemap.xml` is submitted.
  - **No Bing Webmaster Tools**: not relevant for this site's audience.
  - No `<meta name="keywords">`: Google Search doesn't use it.
- **Why:** search engines find the site faster, and Search Console shows
  which searches lead to it, what is indexed and any problems.
- **Checked on 11 December 2026:** the sitemap was read with status
  "Success" and 1 discovered page; URL inspection of
  `https://www.martinhosek.cz/` shows "URL is on Google", the page is
  indexed and served over HTTPS.
- **Facts checked on 3 December 2026** (Google Search Central): a Domain
  property needs DNS verification and covers all subdomains, protocols
  and paths; verification tokens are re-checked periodically; Google
  Search doesn't use the keywords meta tag.
- **Answers:** issue #30.

## D30: Recommendation under WANTED.solutions (14 December 2026)

- **Decision:**
  - The Experience entry for WANTED.solutions shows the recommendation
    letter by **Marek Čerjak, Co-Founder, WANTED.solutions**.
  - Always visible: one sentence from the letter as a quote ("I can
    recommend Martin to any team looking for a thoughtful and dependable
    engineer."), with author and role, as `<figure>` with `<blockquote>`
    and `<figcaption>`.
  - Below it, a native `<details>` block "Read the full recommendation"
    opens the whole letter in its four paragraphs. No JavaScript; it works
    by touch, keyboard and screen reader, and the text stays in the HTML
    for search engines.
  - The text is **verbatim**; the wording is approved and must not be
    edited. It is stored with the job in `src/lib/data/experience.json`
    (`recommendation`: `excerpt`, `paragraphs`, `author`, `role`), not in
    the component.
  - An accent line on the left, no quotation-mark graphics. The full
    letter is not offered as a PDF.
- **Why:** the full letter shown at once made the timeline long and broke
  the page's calm layout; one strong sentence keeps the timeline compact,
  and readers who want more can open the rest.
- **Not chosen:** showing the full text on hover: touch screens have no
  hover, and keyboard users couldn't reach it.
- **Answers:** the issue for the recommendation quote.

## Open

See [SPEC.md](SPEC.md), section 12: licence, photo, blog, interactive
board.
Also the open points listed in D13 and D16.
