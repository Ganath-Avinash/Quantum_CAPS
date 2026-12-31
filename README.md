# Qrious: Quantum Learning Platform

**Learn quantum computing by building circuits, running them and seeing what happens to the qubit.**

[Live site](https://qrious-three.vercel.app) · [Team repository](https://github.com/sarvan-2187/qrious) · [My role](#my-role)

[![CI](https://github.com/Ganath-Avinash/Quantum_CAPS/actions/workflows/ci.yml/badge.svg)](https://github.com/Ganath-Avinash/Quantum_CAPS/actions/workflows/ci.yml)
[![React](https://img.shields.io/badge/React-19-61DAFB?logo=react&logoColor=black)](https://react.dev)
[![TypeScript](https://img.shields.io/badge/TypeScript-3178C6?logo=typescript&logoColor=white)](https://www.typescriptlang.org)
[![FastAPI](https://img.shields.io/badge/FastAPI-Backend-009688?logo=fastapi&logoColor=white)](https://fastapi.tiangolo.com)
[![Python](https://img.shields.io/badge/Python-3.11-3776AB?logo=python&logoColor=white)](https://www.python.org)
[![Qiskit](https://img.shields.io/badge/Qiskit-Quantum-6929C4?logo=qiskit&logoColor=white)](https://www.ibm.com/quantum/qiskit)
[![Three.js](https://img.shields.io/badge/Three.js-3D_WebGL-000000?logo=threedotjs&logoColor=white)](https://threejs.org)
[![MongoDB](https://img.shields.io/badge/MongoDB-Atlas-47A248?logo=mongodb&logoColor=white)](https://www.mongodb.com/atlas)
[![Docker](https://img.shields.io/badge/Docker-Microservices-2496ED?logo=docker&logoColor=white)](https://www.docker.com)

**Qrious** lets you design multi-qubit circuits in the browser, simulate them with Qiskit Aer, send them to real quantum hardware through QRoute, and explore single-qubit states on a 3D Bloch sphere. It was built by a team of four for the Quant-A-Thon hackathon.

> The live site is the team's deployment. This repository is my later copy, trimmed to five tools: Playground, QRoute, Bloch sphere, Gate library and Puzzles. It was called QxLabs for a while, so some file names and the demo login still use that name.

---

## The Three Pillars of Qrious

### 1. Quantum Playground (`/playground`)
- **Drag-and-Drop Circuit Canvas:** Visual workspace to build multi-qubit quantum circuits using standard gates (H, X, Y, Z, S, T, Rx, Ry, Rz, CNOT, CZ, SWAP).
- **Instant Simulation:** Real-time statevector amplitude/phase calculations and measurement probability histograms powered by Qiskit Aer.
- **Monaco Code Editor:** Two-way synchronization between visual circuits, OpenQASM 2.0/3.0, and Python Qiskit code.
- **AI Quantum Tutor:** Context-aware AI physics engine explaining circuit mechanics, state transformations, and gate behaviors.
- **Realistic Noise Modeling:** Opt-in synthetic NISQ noise (thermal relaxation, depolarizing, and readout errors).

### 2. QRoute Dispatcher (`/qroute`)
- **Multi-Vendor Hardware Routing:** Build a circuit once and submit directly to commercial quantum hardware.
- **Supported Providers:** IBM Quantum Cloud, IonQ, qBraid, and IQM Resonance (Garnet 20q, Emerald 54q, Sirius 16q).
- **Modality-First Grouping:** Hardware categorized by physical architecture (Superconducting Transmon vs. Trapped-Ion).
- **Live Job Tracking:** Real-time execution queue polling, status updates, and measurement histogram visualization.
- **Mock Backends:** Zero-cost `:mock` devices for rapid testing without cloud queue latency or credits.

### 3. 3D Bloch Sphere Tasks (`/bloch`)
- **Interactive WebGL Visualizer:** Full 3D single-qubit Bloch sphere built with Three.js / React Three Fiber.
- **State Trajectories:** Real-time animated vector arcs along the sphere surface during state transformations.
- **Coordinate Controls:** Direct manual manipulation of polar ($\theta$), azimuthal ($\phi$), and rotation ($\gamma$) angles.
- **Curated Challenges:** Progressive tasks to build geometric intuition for quantum states with instant completion validation.

---

## Also in the app

- **Gate puzzles (`/puzzles`):** match the gate, or reach a target state.
- **Gate library (`/quantum-library`):** matrices, Dirac notation, formulas and uses for each gate.

**In the code, but not linked in this version's menu:** the qBook notebook (Python and Qiskit cells on an isolated Jupyter service), qStudio (slides, animations and podcasts made with AI), the algorithm explorer, and the course platform with streaks and badges.

## My role

[Ganath Avinash](https://github.com/Ganath-Avinash), one of four on the team. In the [team repository](https://github.com/sarvan-2187/qrious/commits?author=Ganath-Avinash) I built:

- the **3D Bloch sphere** explorer, with GIF download
- the first **daily gate puzzles**
- **personal notes**, with Cornell-style downloads
- **review reminders** and the notification bell
- the **Pomodoro focus mode**

In this repository I then made the trimmed five-tool version, with its own landing page, sign-in and one-click demo tunnel.

**Team:** Ganath Avinash, N. Sarvan Kumar, Santhosh A and Rohith Subramanian N.

---

## Architecture Overview

```mermaid
flowchart TB
    FE["Frontend (React + Vite)<br/>Port 5173"]
    API["FastAPI Backend<br/>Port 8000"]
    MONGO[("MongoDB Atlas")]

    subgraph Microservices ["Docker Satellite Microservices (Local)"]
        IQM["iqm_service (Port 8082)<br/>IQM Resonance Client"]
        NBS["notebook_service (Port 8081)<br/>Jupyter ipykernel Runner"]
        QSS["qstudio_service (Port 8080)<br/>Playwright / Manim / ffmpeg"]
    end

    subgraph Providers ["External Hardware & AI Providers"]
        HW["IBM Quantum · IonQ · qBraid · IQM"]
        AI["Groq · Gemini · Mistral · NVIDIA NIM"]
    end

    FE -->|"REST / Auth"| API
    FE ==>|"WebSocket (Kernel)"| NBS
    API --> MONGO
    API --> Providers
    API --> Microservices
```

---

## Project Structure

```
Qrious/
├── frontend/                  # React 19 + Vite SPA (TypeScript, Tailwind, Shadcn UI)
│   ├── src/
│   │   ├── pages/             # Route-level page components
│   │   ├── modules/           # Feature modules (gates-playground, qbook, qroute, qstudio, etc.)
│   │   ├── components/        # Shared UI components
│   │   ├── api/               # API client functions
│   │   ├── context/           # React context providers
│   │   ├── hooks/             # Custom React hooks
│   │   └── lib/               # Utility libraries
│   ├── .env.example           # Environment template
│   ├── package.json
│   └── vite.config.ts
│
├── backend/                   # FastAPI monolith (Python 3.11)
│   ├── main.py                # App entrypoint + lifespan + router registration
│   ├── routers/               # 30+ API route modules
│   ├── services/              # Business logic services
│   ├── ai/                    # Multi-provider AI Gateway (Groq, Gemini, Mistral, etc.)
│   ├── rag/                   # RAG pipeline (ChromaDB + embeddings)
│   ├── models/                # Pydantic request/response models
│   ├── auth.py                # Firebase token verification
│   ├── database.py            # MongoDB Atlas connection
│   ├── .env.example           # Environment template (150 lines, fully documented)
│   └── requirements.txt       # Python dependencies
│
├── qstudio_service/           # Dockerized – Video/Audio/Slides/Manim render pipeline
│   ├── Dockerfile
│   ├── docker-compose.yml
│   ├── .env.example
│   └── pipeline*.py           # Media generation pipelines
│
├── notebook_service/          # Dockerized – Jupyter ipykernel runner for qBook
│   ├── Dockerfile
│   ├── docker-compose.yml
│   ├── .env.example
│   └── kernel_manager.py      # Kernel pool management
│
├── iqm_service/               # Dockerized – IQM Resonance hardware adapter
│   ├── Dockerfile
│   ├── docker-compose.yml
│   ├── .env.example
│   └── iqm_client.py          # IQM Resonance API wrapper
│
├── docker-compose.yml         # Root-level unified compose for ALL 3 microservices
├── start-demo-tunnel.ps1      # One-click Cloudflare Tunnel demo launcher
└── DESIGN_SYSTEM.md           # Canonical design system reference
```

---

## Prerequisites

Before setting up the project, ensure you have the following installed:

| Tool | Version | Required For | Install Link |
|------|---------|-------------|--------------|
| **Node.js** | v18+ | Frontend | [nodejs.org](https://nodejs.org) |
| **Python** | 3.11 | Backend | [python.org](https://www.python.org/downloads/) |
| **Git** | Latest | Version control | [git-scm.com](https://git-scm.com) |
| **Docker Desktop** | Latest | Microservices (optional) | [docker.com](https://www.docker.com/products/docker-desktop) |

You'll also need accounts/credentials for:
- **MongoDB Atlas** — free tier works ([mongodb.com/atlas](https://www.mongodb.com/atlas))
- **Firebase** — for authentication ([firebase.google.com](https://firebase.google.com))
- **At least one AI provider** — Groq (free tier), Gemini, Mistral, etc.

---

## Quick Start (Local Setup)

### Step 0 — Clone the Repository

```bash
git clone https://github.com/Ganath-Avinash/Quantum_CAPS.git
cd Quantum_CAPS
```

---

### Step 1 — Backend Setup (FastAPI)

Open a terminal:

```bash
cd backend
```

**Create and activate a virtual environment:**

```bash
python -m venv venv

# Windows (PowerShell):
.\venv\Scripts\Activate

# macOS / Linux:
source venv/bin/activate
```

**Install dependencies:**

```bash
pip install -r requirements.txt
```

**Configure environment variables:**

```bash
# Windows:
copy .env.example .env

# macOS / Linux:
cp .env.example .env
```

Open `backend/.env` and fill in the **required** values:

| Variable | Description |
|----------|-------------|
| `MONGODB_URI` | Your MongoDB Atlas connection string |
| `FIREBASE_SERVICE_ACCOUNT_PATH` | Absolute path to your Firebase Admin SDK JSON file |
| At least one of: `GROQ_API_KEY`, `GEMINI_API_KEY`, `MISTRAL_API_KEY` | API key for AI features |

> **Note:** All other variables (Backblaze B2, LiveKit, SMTP, quantum hardware API keys) are **optional** — the app runs without them; only the features that depend on them will be unavailable.

**Start the backend server:**

```bash
uvicorn main:app --reload --port 8000
```

The API will be running at **`http://localhost:8000`**. Verify with:

```bash
curl http://localhost:8000/health
# Expected: {"status": "healthy"}
```

---

### Step 2 — Frontend Setup (React + Vite)

Open a **new terminal**:

```bash
cd frontend
```

**Configure environment variables:**

```bash
# Windows:
copy .env.example .env

# macOS / Linux:
cp .env.example .env
```

Open `frontend/.env` and fill in:

| Variable | Description | Default |
|----------|-------------|---------|
| `VITE_API_URL` | Backend API URL | `http://127.0.0.1:8000` |
| `VITE_FIREBASE_API_KEY` | Firebase Web API key | *(required)* |
| `VITE_FIREBASE_AUTH_DOMAIN` | Firebase auth domain | *(required)* |
| `VITE_FIREBASE_PROJECT_ID` | Firebase project ID | *(required)* |
| `VITE_FIREBASE_STORAGE_BUCKET` | Firebase storage bucket | *(required)* |
| `VITE_FIREBASE_MESSAGING_SENDER_ID` | Firebase messaging sender ID | *(required)* |
| `VITE_FIREBASE_APP_ID` | Firebase app ID | *(required)* |
| `VITE_QBOOK_SERVICE_URL` | qBook WebSocket URL | `ws://127.0.0.1:8081` |

**Install dependencies and start:**

```bash
npm install --legacy-peer-deps
npm run dev
```

> **Important:** Use `--legacy-peer-deps` due to React 19 peer dependency conflicts.

The app will be running at **`http://localhost:5173`**.

---

### Step 3 — Demo Credentials (Instant Access)

For instant access without configuring Firebase from scratch:

| Field | Value |
|-------|-------|
| **Email** | `demo@qxlabs.ai` |
| **Password** | `quantum123` |

*(Or create a new account via the `/signup` screen)*

---

### Step 4 — Satellite Microservices (Optional, Docker-based)

The three satellite microservices are **only needed** for specific features. The core app (Playground, QRoute mock devices, Bloch Sphere, Puzzles, Library) works without them.

| Service | Port | Required For |
|---------|------|-------------|
| `qstudio_service` | 8080 | qStudio video/audio/slides/animation generation |
| `notebook_service` | 8081 | qBook interactive notebook cells |
| `iqm_service` | 8082 | QRoute → IQM Resonance real hardware dispatch |

#### Option A — Run all three at once (from repo root)

Each service needs its own `.env` file first:

```bash
# Copy env templates
copy qstudio_service\.env.example qstudio_service\.env
copy notebook_service\.env.example notebook_service\.env
copy iqm_service\.env.example iqm_service\.env
```

Fill in the required values in each `.env` (see tables below), then:

```bash
docker compose up --build -d
```

#### Option B — Run a single service

```bash
cd notebook_service
copy .env.example .env
# Edit .env...
docker compose up --build -d
```

#### Microservice Environment Variables

**`notebook_service/.env`** (minimal):

| Variable | Description |
|----------|-------------|
| `QBOOK_SERVICE_SECRET` | Must match `QBOOK_SERVICE_SECRET` in `backend/.env` |

**`qstudio_service/.env`** (requires AI + storage):

| Variable | Description |
|----------|-------------|
| `MONGODB_URI` | Same MongoDB URI as backend |
| `B2_ENDPOINT` | Backblaze B2 S3-compatible endpoint |
| `B2_KEY_ID` | Backblaze B2 application key ID |
| `B2_APPLICATION_KEY` | Backblaze B2 application key |
| `B2_BUCKET_NAME` | Backblaze B2 bucket name |
| `QSTUDIO_SERVICE_SECRET` | Must match `QSTUDIO_SERVICE_SECRET` in `backend/.env` |
| At least one AI key | `GROQ_API_KEY`, `GEMINI_API_KEY`, etc. |

**`iqm_service/.env`** (minimal):

| Variable | Description |
|----------|-------------|
| `IQM_TOKEN` | Your IQM Resonance token (optional — mock devices work without it) |
| `IQM_SERVICE_SECRET` | Must match `IQM_SERVICE_SECRET` in `backend/.env` |

> **Shared secrets:** The `*_SERVICE_SECRET` values are symmetric keys — they must be identical between `backend/.env` and the corresponding microservice's `.env`. Generate them with: `python -c "import secrets; print(secrets.token_urlsafe(32))"`

#### Wire microservices into the backend

After starting the microservices, ensure your `backend/.env` has:

```env
QSTUDIO_SERVICE_URL=http://localhost:8080
QSTUDIO_SERVICE_SECRET=<same-secret-as-qstudio_service/.env>

QBOOK_SERVICE_SECRET=<same-secret-as-notebook_service/.env>

IQM_SERVICE_URL=http://127.0.0.1:8082
IQM_SERVICE_SECRET=<same-secret-as-iqm_service/.env>
```

---

## Live Demo Tunnel (One-Click)

For live demos to external users, Qrious includes a PowerShell script that creates instant Cloudflare Tunnels:

```powershell
# Make sure backend (port 8000) and frontend (port 5173) are already running, then:
.\start-demo-tunnel.ps1
```

This will:
1. Download `cloudflared.exe` if not present
2. Create public HTTPS tunnels for both frontend and backend
3. Auto-configure `frontend/.env` with the tunnel backend URL
4. Print a shareable demo URL

---

## Tech Stack

| Layer | Technologies |
|-------|-------------|
| **Frontend** | React 19, TypeScript, Tailwind CSS v4, Shadcn UI, Three.js / React Three Fiber, Monaco Editor, Framer Motion, Recharts, XYFlow, Lucide Icons |
| **Backend** | FastAPI (Python 3.11), Qiskit, Qiskit Aer, OpenQASM, APScheduler |
| **Database & Auth** | MongoDB Atlas, Firebase Authentication |
| **AI Gateway** | Multi-provider failover across Groq, Gemini, Mistral, NVIDIA NIM, Kimi, Z.AI + ChromaDB RAG embeddings (BAAI/bge-small-en-v1.5) |
| **Microservices** | Docker, ipykernel, iqm-client, Playwright, Manim, edge-tts, ffmpeg |
| **Storage** | Backblaze B2 (S3-compatible presigned URLs) |
| **Deployment** | Vercel (frontend), FastAPI Cloud / Render (backend), Docker (microservices) |

---

## Tests

```bash
# backend (set any MongoDB address: these tests do not connect to it)
cd backend
pip install -r requirements.txt pytest pytest-asyncio
MONGODB_URI=mongodb://localhost:27017 LIVEKIT_API_KEY=test LIVEKIT_API_SECRET=test-secret-with-32-characters-ok python -m pytest tests

# frontend: type-check and build
cd frontend && npm ci --legacy-peer-deps && npm run build
```

Both run automatically on every push. The tests of the AI topic filter need a real AI key and are skipped without one.

---

## Troubleshooting

### Frontend shows a blank white page

`verbatimModuleSyntax` is enabled in `tsconfig.json`. Make sure all type-only imports use `import type { ... }` syntax. Standard imports for types cause Vite/esbuild to drop them, resulting in runtime crashes.

### `npm install` fails with peer dependency conflicts

Always use the `--legacy-peer-deps` flag:

```bash
npm install --legacy-peer-deps
```

### Backend startup fails with MongoDB errors

- Verify your `MONGODB_URI` in `backend/.env` is correct
- Ensure your IP is whitelisted in MongoDB Atlas (Network Access → Add Current IP)
- The server will still start with a warning — MongoDB-dependent features will be unavailable

### Docker microservices can't connect to backend

- Ensure the shared `*_SERVICE_SECRET` values match between `backend/.env` and each service's `.env`
- On Windows, `localhost` inside Docker may not resolve to the host. Use `host.docker.internal` instead if needed

### AI features return 503 errors

- At least one AI provider API key must be set in `backend/.env`
- Check the backend console for `[AI Gateway] all providers failed` — this tells you which providers were tried

### 404 errors on page refresh (Vercel deployment)

A `vercel.json` with SPA rewrite rules is already included in `frontend/`. Ensure it's present when deploying:

```json
{
  "rewrites": [{ "source": "/(.*)", "destination": "/index.html" }]
}
```

---

## Deployment Notes

| Component | Platform | Notes |
|-----------|----------|-------|
| Frontend | **Vercel** | Set build command to `cd frontend && npm install --legacy-peer-deps && npm run build`. Output dir: `frontend/dist` |
| Backend | **FastAPI Cloud / Render** | Ensure `requirements.txt` is at `backend/`. Set `APP_ENV=production` and `JWT_SECRET` (your own random value, see `backend/.env.example`). The server will not start without it |
| Microservices | **Docker (self-hosted)** | Use the root `docker-compose.yml` or deploy individually |

---

## Licence

© 2026 the Qrious team. All rights reserved. No open-source licence has been agreed yet.
