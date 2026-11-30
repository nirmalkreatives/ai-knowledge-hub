# AI Knowledge Hub — Cloudflare Free-Tier Starter

A private-first, personal knowledge hub. Capture notes and links, keep a local offline copy, sync JSON records to Cloudflare KV, and ask Cloudflare Workers AI to summarise or explain selected content.

## What this starter includes

- Static responsive PWA (no build step, no frontend framework)
- Local-first notes in IndexedDB
- Offline app shell and offline note editing
- Online sync to Cloudflare Workers + KV
- AI summarise / explain / extract actions through a Workers AI binding
- Export and import JSON backup
- Optional Cloudflare Access protection (recommended before adding real notes)

## Important cost boundary

This is designed to fit within Cloudflare's free allowances for light personal use. It is **not an unlimited or guaranteed $0 service**. Workers AI has a daily free allowance; KV has request/storage limits; Cloudflare terms and quotas can change. Do not enable paid billing or paid add-ons if your hard limit is A$0. Stop using AI when the free allowance is exhausted. This starter does not add R2 or any paid API.

## Architecture

```text
Phone / PC / tablet
       |
       v
Cloudflare Pages (static PWA)
       |
       +--> IndexedDB + Service Worker (offline notes/app shell)
       |
       +--> /api/* --> Cloudflare Worker --> Workers KV (JSON records)
                                  |
                                  +--> Workers AI binding (summaries)
```

## Deploy

### 1. Create a GitHub repository

Create a new private repository and upload the contents of this folder. You can also use Git locally:

```bash
git init
git add .
git commit -m "Initial AI Knowledge Hub"
git branch -M main
git remote add origin https://github.com/YOUR-USERNAME/ai-knowledge-hub.git
git push -u origin main
```

### 2. Create a KV namespace

In Cloudflare Dashboard:
1. Open **Workers & Pages → KV**.
2. Create a namespace named `AI_KNOWLEDGE`.
3. Copy its namespace ID.
4. Open `wrangler.toml` and replace `REPLACE_WITH_KV_NAMESPACE_ID`.

### 3. Deploy the API Worker

Install Node.js on your computer, then from this project folder:

```bash
npm install
npx wrangler login
npx wrangler deploy
```

The Worker uses:
- `KNOWLEDGE` binding for KV
- `AI` binding for Workers AI
- Model setting in `wrangler.toml`

If the default model is unavailable in your account/region, choose a model currently marked available on the Workers AI Free plan in your Cloudflare dashboard and update `AI_MODEL` in `wrangler.toml`.

### 4. Deploy the PWA with Cloudflare Pages

In Cloudflare Dashboard:
1. Open **Workers & Pages → Create → Pages → Connect to Git**.
2. Select your repository.
3. Framework preset: **None**.
4. Build command: leave blank.
5. Build output directory: `public`.
6. Deploy.

Pages will give you a free `*.pages.dev` address.

### 5. Connect the PWA to the Worker

Open `public/app.js`. Set `API_BASE` to your Worker URL, for example:

```js
const API_BASE = "https://ai-knowledge-hub-api.YOUR-SUBDOMAIN.workers.dev";
```

Commit and push the change; Pages will redeploy.

### 6. Protect it with Cloudflare Access BEFORE storing private information

Set up a Cloudflare Access self-hosted application/policy for:
- Your Pages hostname (`your-project.pages.dev`)
- Your Worker hostname (`ai-knowledge-hub-api.YOUR-SUBDOMAIN.workers.dev`)

Allow only your email address. Use email one-time PIN or another supported login method. Protect **both** hostnames; protecting only the Pages site leaves the API exposed.

The Worker also checks the Access JWT assertion and validates its signature, issuer and audience. Set `ACCESS_TEAM_DOMAIN` and `ACCESS_AUD` in `wrangler.toml` after creating the Access application for the Worker/API hostname. `ACCESS_TEAM_DOMAIN` should be your team domain such as `your-team.cloudflareaccess.com`; `ACCESS_AUD` is the application AUD tag from the Access dashboard.

Then deploy again:

```bash
npx wrangler deploy
```

Do not use the app with real/private data until the Access policy and Worker JWT settings are correctly configured. A missing or invalid Access assertion is rejected.

### 7. Install on iPhone

1. Open your Pages URL in Safari.
2. Sign in through Access.
3. Tap Share → **Add to Home Screen**.
4. Launch it from the new home-screen icon.

On desktop, use the browser's Install app option if available.

## Daily use

- **New note:** save an idea, quote, learning, or URL.
- **Search:** search your locally saved notes.
- **AI:** select a note and ask for a summary or explanation.
- **Sync:** sync local notes to the cloud when online.
- **Backup:** export JSON regularly. Keep a copy somewhere safe.

## Offline behaviour and limits

- The app shell and notes already stored in IndexedDB remain available offline.
- New notes and edits are queued locally and sync when you press Sync or reopen the app online.
- Cloud AI is unavailable offline.
- iOS may limit background work; this starter syncs when you explicitly tap Sync or when the app opens online.
- Browser storage is not a permanent backup. Export JSON regularly.
- KV is a key-value store, not a relational database. This starter uses one JSON object per note and a small index.

## Social media links

Pasting a Reel/YouTube/web link saves the link and any notes you add. It does not magically grant access to private media or extract restricted content. Paste a transcript, caption, or your own notes when you want AI to analyse content you are allowed to use.

## Troubleshooting

- `401 Access required`: Access is not protecting the request correctly, or the JWT issuer/audience settings are wrong.
- AI error: check that the AI binding is enabled and that the selected model is available on your current free allowance.
- Sync error: check Worker URL, CORS origin, KV binding and Access protection.
- If your Pages URL changes, update `ALLOWED_ORIGIN` in `wrangler.toml`.

## Next build stages

1. Tags, folders, source types and richer search
2. YouTube transcript import from user-provided transcript
3. Knowledge connections and backlinks
4. Learning pathways and agent workflows
5. Optional attachment storage only after checking free storage limits

This is a starter implementation, not a security or compliance certification. Keep Access restricted to yourself.
