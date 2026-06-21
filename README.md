# AutoDesk AI — Workflow Copilot

Describe an automation in plain English. AI converts it into a real trigger → action
workflow. The workflow runs on a schedule or via webhook. Full multi-user auth,
admin dashboard, and persistent run history.

---

## 1. Prerequisites (install once)

- Node.js LTS — nodejs.org → verify with `node --version` and `npm --version`
- Git — git-scm.com/downloads → verify with `git --version`
- A MongoDB Atlas free cluster — mongodb.com/cloud/atlas/register
  - Build a Database → FREE (M0) tier → create DB user (save username/password)
  - Network Access → Add IP Address → Allow Access from Anywhere
  - Database → Connect → Drivers → copy the connection string
- An AI API key (OpenAI or Anthropic)

---

## 2. Backend setup

```bash
cd backend
npm install
cp .env.example .env
```

Open `.env` and fill in real values:

```
PORT=5000
MONGO_URI=mongodb+srv://<username>:<password>@cluster0.xxxxx.mongodb.net/autodesk
JWT_SECRET=any_long_random_string_you_make_up
AI_API_KEY=your_real_api_key
AI_PROVIDER=openai
```

If you're using Anthropic instead of OpenAI, set `AI_PROVIDER=anthropic`.

If port `5000` is already in use, the backend will automatically try the next available port. The frontend also retries once on `http://localhost:5001` when a local server is unavailable.

Run it:

```bash
npm run dev
```

You should see:

```
✅ MongoDB connected
🚀 Server running on port 5000
🕐 Scheduler started (checks every minute)
```

Test it's alive: open `http://localhost:5000` in a browser — you should see
`{"status":"AutoDesk AI backend is running"}`.

---

## 3. Frontend setup

Open a **second terminal** (keep the backend running in the first one):

```bash
cd frontend
npm install
cp .env.example .env
```

The default `.env` (`VITE_API_URL=http://localhost:5000`) is correct for local dev — no changes needed yet.

Run it:

```bash
npm run dev
```

Open the URL it prints — typically `http://localhost:5173`.

---

## 4. Try it end to end (do this before touching deployment)

1. Go to `/register`, create an account.
2. Go to `/create`, type: `When someone fills my contact form, draft a reply and log it`
3. Click **Generate workflow** — wait for the AI-generated trigger→action graph to appear.
4. Click **Save workflow**.
5. On the workflow detail page, click **Send test payload**.
6. Refresh — you should see a run log entry with the AI-drafted reply.

### To create an admin user

There's no public "become admin" button (intentionally — security). Promote a user manually:

1. Register a normal account first.
2. Open MongoDB Atlas → Browse Collections → `autodesk` database → `users` collection.
3. Find your user document → edit the `role` field from `"user"` to `"admin"` → save.
4. Log out and log back in on the frontend (so the new role is in your JWT/local storage).
5. You'll now see an **Admin** link in the navbar.

---

## 5. Deployment

### Backend → Render

1. Push the `backend` folder to a GitHub repo.
2. Go to render.com → New → Web Service → connect your repo.
3. Settings:
   - Root directory: `backend` (if backend isn't its own repo)
   - Build command: `npm install`
   - Start command: `npm start`
4. Add environment variables in Render's dashboard (same keys as your `.env`).
5. Deploy. Copy the live URL Render gives you, e.g. `https://autodesk-backend.onrender.com`.

### Frontend → Vercel

1. Push the `frontend` folder to a GitHub repo (or same repo, different root).
2. Go to vercel.com → New Project → import your repo.
3. Settings:
   - Root directory: `frontend`
   - Framework preset: Vite
4. Add environment variable:
   - `VITE_API_URL` = your live Render backend URL (no trailing slash)
5. Deploy. Vercel gives you a live URL, e.g. `https://autodesk-ai.vercel.app` — **this is your hosted link for submission.**

### Important after deploying

- Go back to Render → make sure your backend's CORS isn't blocking your Vercel domain (the current `cors()` call allows all origins, which is fine for a hackathon).
- Re-test the full flow (register → generate → save → test payload) against the **live** URLs, not localhost, before submitting.

---

## 6. Project structure

```
autodesk-ai/
  backend/
    config/db.js
    models/User.js
    models/Workflow.js
    models/RunLog.js
    models/SheetRow.js
    middleware/auth.js
    routes/auth.routes.js
    routes/workflow.routes.js
    routes/admin.routes.js
    services/aiService.js
    services/executionEngine.js
    scheduler.js
    server.js
  frontend/
    src/
      pages/Login.jsx
      pages/Register.jsx
      pages/Dashboard.jsx
      pages/CreateWorkflow.jsx
      pages/WorkflowDetail.jsx
      pages/Admin.jsx
      components/NavBar.jsx
      components/WorkflowGraph.jsx
      components/ProtectedRoute.jsx
      context/AuthContext.jsx
      utils/api.js
      App.jsx
      main.jsx
      index.css
```

---

## 7. Demo script for judges

1. Register/login as a normal user.
2. Type a plain-English automation request, generate, save.
3. Show the webhook URL, send a test payload, show the run log with AI output.
4. Log in as admin, show the admin panel with all users and stats.
5. State the problem statement: "Non-technical users want Zapier-like automation
   but can't build flows themselves — AI designs the trigger→action workflow for them."

---

## 8. Stretch goals (only if time remains)

- Let users edit a generated workflow's action instructions before saving
- Real email sending via Nodemailer instead of the simulated notification
- Proper per-workflow cron parsing (currently all "schedule" workflows just run
  every minute the scheduler ticks — fine for a demo, not for production)
- Active/inactive status dot with live color on the dashboard

---

## DONE

### Launch commands

Open one terminal for the backend:

```bash
cd backend
npm install
npm start
```

Open another terminal for the frontend:

```bash
cd frontend
npm install
npm run dev
```

### Important note

If backend startup fails because port `5000` is already in use, stop the other process or choose a different port before retrying.

Once both servers are running, the app is ready.
