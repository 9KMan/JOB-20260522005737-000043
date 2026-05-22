# SPEC.md — Sama Audio Social Platform
# JOB-20260522005737-000043

## 1. Project Overview

- **Client:** Sama — premium realtime 1-to-1 audio social platform
- **Platform:** Freelancer.com (₹100K-200K INR / ~$1.2K-$2.4K USD)
- **Goal:** Full-stack audio social platform with Flutter mobile app, NestJS backend, WebRTC calling, wallet/billing, expert discovery, and admin panel
- **Tier:** MEDIUM | **Rate:** $25/hr | **Est. Hours:** 48-96h

---

## 2. Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                    FLUTTER MOBILE APP                           │
│  (Flutter 3.x, BLoC/Riverpod, WebRTC, GoRouter, Firebase)       │
└────────────────────────┬────────────────────────────────────────┘
                         │ HTTPS / WSS
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│              NESTJS BACKEND  (Node.js + TypeScript)              │
│  ─────────────────────────────────────────────────────────────  │
│  AuthModule   │ UserModule  │ ExpertModule  │ MatchingModule    │
│  WalletModule │ CallModule  │ BillingModule │ NotificationModule│
│  AdminModule  │ ReviewModule│                           [Redis] │
└────────┬──────────────┬──────────────┬──────────────────────────┘
         │              │              │
    PostgreSQL     Redis         Coturn/TURN
   (persistent)   (pub/sub,     (WebRTC relay
    user data)    sessions,     for NAT traversal)
                   rate limit
```

### Audio Call Flow
```
Caller App ──WSS──▶ NestJS Gateway ──Redis PubSub──▶ NestJS Gateway ──WSS──▶ Callee App
                                    │
                                    ▼
                            Coturn Server
                         (ICE candidate relay
                          for NAT traversal)
```

---

## 3. Core Workstreams

### WS-1: Authentication & User Management
- Mobile OTP via Firebase Auth (or Twilio Verify fallback)
- JWT access tokens (15min TTL) + refresh tokens (7 days)
- Session management: track device ID, last active, online/offline
- Rate limiting: 5 OTP requests/min per IP, 3 failed OTP attempts/lockout

### WS-2: Expert/Host System
- Profile creation with voice verification audio upload (MP3, ≤30s)
- Admin approval workflow (queue + approval API)
- Expert badge display, per-minute pricing (stored in DB)
- Expert availability toggle (online/busy/invisible)

### WS-3: Discovery & Matching
- Expert listing API with filters: category, language, price range, rating
- Random matching algorithm (weighted by rating + availability)
- Instant connect: creates room, notifies both parties via WebSocket
- Match history (last 50 matches per user)

### WS-4: WebRTC Audio Calling
- Signaling via NestJS WebSocket Gateway (Redis adapter for horizontal scale)
- TURN server (Coturn) for NAT traversal — credentials generated per call
- Call timer: server-authoritative, synced every 10s
- Auto-disconnect when wallet balance < 1 min of call time
- Reconnect logic: 3 retries with exponential backoff (1s, 2s, 4s)
- Mute/unmute: state broadcast via WebSocket, not media relay

### WS-5: Wallet & Billing
- Ledger table: immutable entries (credit/debit with running balance)
- Recharge via mock payment gateway (Razorpay/Stripe integration points)
- Cashback rule: 10% on recharges ≥₹500
- Commission: platform takes 20% per minute of chargeable call time
- Balance deduction: per-minute, server-authoritative, reconciled on call end
- Fraud detection: flag accounts with >3 failed recharge attempts / unusual call patterns

### WS-6: Ratings & Reviews
- Review submission after call (1-5 stars + text, max 200 chars)
- One review per call session
- Reputation score = weighted average (recent reviews weighted higher)
- Rating badge displayed on expert profile

### WS-7: Notifications
- Push notifications via Firebase Cloud Messaging (FCM)
- In-app notification bell with read/unread state
- Notification types: missed_call, recharge_success, review_received, expert_available

### WS-8: Admin Panel
- React/Next.js admin dashboard (separate repo or sub-path)
- User management: suspend, ban, reset password
- Expert moderation: approve/reject voice verification
- Wallet monitoring: view ledger, freeze suspicious accounts
- Realtime analytics: DAU, call minutes, revenue, top experts
- Report/abuse handling: flag user, auto-hide content pending review

---

## 4. Data Model

### Core Entities

```
users
  id          UUID PK
  phone       VARCHAR(20) UNIQUE NOT NULL
  name        VARCHAR(100)
  avatar_url  TEXT
  bio         TEXT
  language    VARCHAR(10)
  role        ENUM('user','expert','admin')
  status      ENUM('active','suspended','banned')
  created_at  TIMESTAMPTZ

experts
  id          UUID PK (FK → users.id)
  verified    BOOLEAN DEFAULT false
  voice_note_url TEXT
  per_minute_rate DECIMAL(10,2)
  category    VARCHAR(50)
  rating_avg  DECIMAL(3,2) DEFAULT 0
  rating_count INT DEFAULT 0
  total_earnings DECIMAL(12,2) DEFAULT 0
  approved_at TIMESTAMPTZ
  approved_by UUID (FK → users.id)

wallets
  id          UUID PK
  user_id     UUID FK UNIQUE
  balance     DECIMAL(12,2) DEFAULT 0
  updated_at  TIMESTAMPTZ

ledger_entries
  id          UUID PK
  wallet_id   UUID FK
  type        ENUM('credit','debit')
  amount      DECIMAL(10,2)
  balance_after DECIMAL(10,2)
  reason      VARCHAR(100)
  call_id     UUID (nullable, FK → calls.id)
  created_at  TIMESTAMPTZ

calls
  id          UUID PK
  caller_id   UUID FK → users.id
  callee_id   UUID FK → users.id
  started_at   TIMESTAMPTZ
  ended_at    TIMESTAMPTZ
  duration_sec INT
  cost        DECIMAL(10,2)
  status      ENUM('active','completed','missed','rejected')
  disconnect_reason VARCHAR(50)

reviews
  id          UUID PK
  call_id     UUID FK UNIQUE
  reviewer_id UUID FK → users.id
  reviewee_id UUID FK → users.id
  rating      INT (1-5)
  text        VARCHAR(200)
  created_at  TIMESTAMPTZ

notifications
  id          UUID PK
  user_id     UUID FK
  type        VARCHAR(50)
  title       VARCHAR(100)
  body        TEXT
  read        BOOLEAN DEFAULT false
  created_at  TIMESTAMPTZ
```

---

## 5. API Design

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | /auth/otp/send | Send OTP to phone |
| POST | /auth/otp/verify | Verify OTP, return JWT |
| POST | /auth/refresh | Refresh access token |
| GET | /users/me | Current user profile |
| PATCH | /users/me | Update profile |
| GET | /experts | List experts (filters: category, language, price, rating) |
| POST | /experts/register | Expert registration + voice note upload |
| PATCH | /experts/:id/approve | Admin: approve expert |
| GET | /experts/:id/availability | Check expert realtime availability |
| POST | /matching/random | Start random match |
| POST | /matching/expert/:id | Connect to specific expert |
| GET | /calls/:id | Call details |
| POST | /calls/:id/end | End call (server authoritative) |
| GET | /wallet | Get balance + ledger |
| POST | /wallet/recharge | Initiate recharge |
| POST | /reviews | Submit review after call |
| GET | /notifications | List notifications |
| PATCH | /notifications/:id/read | Mark as read |
| POST | /admin/users/:id/suspend | Suspend user |
| GET | /admin/analytics | Dashboard stats |

### WebSocket Events (WSS /api/calls)
| Event | Direction | Payload |
|-------|-----------|---------|
| `call:incoming` | Server→Caller | {calleeId, roomId, sdpOffer} |
| `call:answered` | Server→Callee | {callerId, roomId, sdpOffer} |
| `call:answered` | Caller→Server | {roomId, sdpAnswer} |
| `ICE:candidate` | Bidirectional | {candidate} |
| `call:ended` | Server→Both | {duration, cost} |
| `call:reconnecting` | Server→Both | {attempt} |

---

## 6. Technical Decisions

1. **NestJS over raw Node.js** — Modular architecture, DI, guards, pipes map directly to our feature modules. Better TypeScript inference across the stack.

2. **Redis PubSub for WebSocket scaling** — Multiple NestJS instances subscribe to Redis channels. Any instance can emit to any room.

3. **Coturn for WebRTC NAT traversal** — Self-hosted TURN server on same VPS. Credentials generated per-call via REST API, no long-lived credentials stored.

4. **Server-authoritative call timer** — Client can lie about call duration. Timer runs on backend, reconciled on call end. Client syncs every 10s, not relied upon.

5. **Ledger-first billing** — Balance is computed from ledger entries, not a mutable balance field. Balance field on wallet is a materialized view updated after each transaction.

6. **Firebase Auth OTP vs. Twilio** — Firebase phone auth has built-in OTP rate limiting and fraud detection. Twilio is fallback for countries Firebase doesn't support.

7. **Flutter BLoC for state management** — Better for complex call state machines (idle→connecting→ringing→connected→reconnecting→ended).

8. **GoRouter for Flutter navigation** — Type-safe deep links, redirect guards for auth-gated routes.

---

## 7. Out of Scope

- Video calling (audio only in V1)
- Group rooms (1-to-1 only in V1)
- Live streaming
- Creator ecosystem features
- In-app purchases (iOS/Android store billing — mock payment only)
- Multi-language i18n in Flutter (English only V1)
- White-label / theming

---

## 8. Success Metrics

| Metric | Target |
|--------|--------|
| Call setup latency | < 3s end-to-end |
| Audio latency | < 200ms (peer-to-peer) |
| Call drop rate | < 2% |
| OTP delivery success | > 95% |
| Admin panel load time | < 2s |
| Wallet balance accuracy | 100% (ledger reconciliation) |
| WebRTC connection success | > 90% (Coturn fallback) |