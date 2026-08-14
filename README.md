# Campus Exchange

Campus Exchange is a gamified campus app that fuses **fitness tracking** with a **stock-market trading simulator**. Steps earned by walking around campus convert into in-app currency ("Campus Coins"), which can then be traded on a live simulated stock market, wagered on prediction-style bets, or spent in a cosmetics store.

The app ships as two halves in one repo:

- **`UI/`** — a Flutter (Riverpod) mobile client with two seamlessly-toggled modes: a light "Fitness" shell and a dark "Trading" shell, animated between with a radial shader transition.
- **`Backend/`** — a Node.js / Express / MongoDB API that owns auth, wallets, the order-matching engine, cron-driven game economy, and admin tooling.

> This repository is a minimal source snapshot (no `node_modules`, build artifacts, or `.env` files) intended for sharing/reference.

## Features

**Fitness mode**
- Step tracking via device pedometer, converted into "available steps" and "actual steps"
- Geofenced campus zones — entering a zone lets you farm "Orbs" as you walk
- Configurable daily step/distance goals and activity history
- A cron job auto-converts every 100 available steps into 1 Campus Coin, every minute

**Trading mode**
- Simulated stock market with live price history, driven by a scheduled cron job
- A real limit-order matching engine (`orderMatcher.js`) that pairs buy/sell orders by price-time priority
- Portfolio view with pending vs. completed orders
- Prediction-market style "bets" (yes/no pools) with enrollment and automatic resolution
- Cosmetic store (badges, titles, themes) with rarities, purchases, and equip/inventory system
- Achievements and timed challenges with coin/orb rewards
- Leaderboards (steps, bets won, portfolio value)
- Admin console for managing zones, stocks, and bets

**Platform**
- JWT-based auth (access + refresh tokens, httpOnly cookies)
- Wallet, transaction history, and orb/coin conversion endpoints

## Tech stack

| Layer     | Stack |
|-----------|-------|
| Frontend  | Flutter, Riverpod, Geolocator, Pedometer, SharedPreferences |
| Backend   | Node.js, Express, MongoDB (Mongoose), JWT, node-cron |

## Repository layout

```
Backend/src
├── app.js               # Express app, middleware, route mounting
├── index.js              # Entry point — connects DB, starts crons, listens
├── controllers/           # Route handlers (users, wallet, stocks, bets, store, ...)
├── crons/                 # Scheduled jobs: steps→coins, bet resolution, stock trades
├── db/                    # Mongoose connection
├── middlewares/           # JWT auth guard
├── models/                # Mongoose schemas
├── routes/                # Express routers
└── utils/                 # ApiError/ApiResponse wrappers, order matching engine

UI/lib
├── main.dart              # App entry, mode toggle, root scaffold
├── core/
│   ├── services/           # API client, pedometer service
│   ├── state/              # Riverpod providers (auth, wallet, markets, etc.)
│   └── animations/
└── features/
    ├── auth/
    ├── fitness/
    ├── trading/
    ├── store/
    ├── profile/
    └── admin/
```

## Getting started

### Backend

```bash
cd Backend
npm install
```

Create a `.env` file inside `Backend/` with:

```
PORT=8000
MONGODB_URLI=<your MongoDB connection string>
CORS_ORIGIN=*
ACCESS_TOKEN_SECRET=<secret>
ACCESS_TOKEN_EXPIRY=1d
REFRESH_TOKEN_SECRET=<secret>
REFRESH_TOKEN_EXPIRY=10d
```

Run the server:

```bash
node src/index.js
```

The API is served under `/api/v1/*` (e.g. `users`, `wallet`, `stocks`, `bet`, `store`, `achievements`, `zones`, `challenges`); a `GET /health` endpoint is available for a quick reachability check.

### Frontend

```bash
cd UI
flutter pub get
flutter run
```

Point the Flutter client's API service at your running backend's URL before building/running.

## API overview

| Base path | Purpose |
|---|---|
| `/api/v1/users` | register/login/logout, refresh token, profile, wallet + steps shortcuts |
| `/api/v1/wallet` | leaderboards, step/orb conversion, transaction history, orb farming |
| `/api/v1/stocks` | market data, portfolio, place/list orders, admin create/delete |
| `/api/v1/bet` | list/enroll/resolve prediction bets |
| `/api/v1/store` | store items, purchase, equip |
| `/api/v1/achievements` | list + acknowledge achievements |
| `/api/v1/zones` | geofenced zone CRUD |
| `/api/v1/challenges` | timed challenges + reward claims |
