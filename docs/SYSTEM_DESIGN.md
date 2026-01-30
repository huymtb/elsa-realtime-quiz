# Real-Time Vocabulary Quiz — System Design

## Architecture Diagram (Text)
```
+-------------------+         WebSocket          +--------------------+
|  Flutter Client   | <------------------------> |  Real-time Server  |
|  (mobile/web)     |                            |  (ws_server)       |
+---------+---------+                            +----+-----------+---+
          |                                              |           |
          | REST (auth, quiz config)                     |           |
          v                                              v           v
+-------------------+                           +----------------+  +-----------------+
|  API Gateway      |                           |   Cache/Queue  |  |  Observability  |
|  (future)         |                           | (Redis/Kafka)  |  | (logs/metrics)  |
+---------+---------+                           +----------------+  +-----------------+
          |
          v
+-------------------+
|   Database        |
| (users/quizzes)   |
+-------------------+
```

## Component Descriptions
- Client Apps (Flutter): Join quiz sessions via quiz ID, send answers, and render the real-time leaderboard.
- Real-time Server (ws_server): Manages WebSocket connections, validates join/answer events, updates scores, and broadcasts leaderboard updates.
- API Gateway (future): Handles auth, quiz configuration, and session creation.
- Database (future): Persistent storage for users, quizzes, and session history.
- Cache/Queue (future): Distributed state for large-scale sessions and event fan-out.
- Observability stack (future): Centralized logs, metrics, and tracing.

## Data Flow
1. Client connects to WebSocket and sends `join` with `quizId`, `userId`, `name`.
2. Server creates or loads session, stores participant, and returns `joined` + leaderboard snapshot.
3. Server sends `quiz_init` containing quiz questions (id, text, options) and starting index = 0.
4. Client renders questions locally and submits `answer` events with `questionId` and `choice`.
5. Server validates correctness, updates in-memory score, and broadcasts `leaderboard` to all sockets in the session.
6. Client renders updated standings in real-time.

## Technologies and Tools
- WebSocket (ws): Low-latency bi-directional updates for score and leaderboard updates.
- Node.js (ws_server): Lightweight, event-driven runtime for real-time connections.
- Flutter: Cross-platform client for mobile/web.
- Redis (future): Session state sharding, ephemeral leaderboard caches.
- Kafka / PubSub (future): Scalable event distribution for multi-node servers.

## Server Tech Stack (Current)
- Node.js (CommonJS runtime)
- ws (WebSocket library)
- Built-in `http` module (health check endpoint)
- In-memory Maps for sessions, participants, and questions

## Scalability, Performance, Reliability
- Scale-out: Use Redis for session state + PubSub to broadcast updates across nodes.
- Performance: Minimal payloads, in-memory aggregation, debounced broadcasts under heavy load.
- Reliability: Validate all inbound events, isolate per-session state, clean up empty sessions.
- Maintainability: Clear event schema, single source of truth for score updates.
- Observability: Structured logs, per-session metrics (active users, update rate), health endpoints.

## Real-time Protocol (Updated)
Client → Server:
- `join`: `{ type, quizId, userId, name }`
- `answer`: `{ type, quizId, userId, questionId, choice }`

Server → Client:
- `joined`: `{ type, quizId, participant, leaderboard }`
- `quiz_init`: `{ type, quizId, questions: [{ id, text, options }] }`
- `leaderboard`: `{ type, quizId, leaderboard, updatedAt }`
- `error`: `{ type, error, detail? }`

## AI Collaboration in Design (Required)
- Tool: ChatGPT (Codex CLI)
- Tasks: Drafted architecture outline, data flow bullets, and technology justifications.
- Verification: Manually reviewed for alignment with acceptance criteria, ensured components match the provided folder structure, and added explicit scalability/observability notes.
