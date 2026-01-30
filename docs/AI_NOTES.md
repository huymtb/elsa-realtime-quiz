# AI Collaboration Notes

## Design Assistance
- Tool: ChatGPT (Codex CLI)
- Tasks:
  - Brainstormed architecture diagram and data flow sequence.
  - Suggested component boundaries (real-time server, client, future cache/queue).
- Prompt style:
  - “Propose a minimal real-time quiz architecture and data flow for join/answer/leaderboard.”
- Verification:
  - Cross-checked with acceptance criteria to ensure join + real-time scoring + leaderboard were covered.
  - Added concrete trade-offs for scalability and observability beyond the AI draft.

## Implementation Assistance
- Tool: ChatGPT (Codex CLI)
- Tasks:
  - Generated initial WebSocket server scaffolding and message schema.
  - Drafted in-memory session and leaderboard update logic.
- Prompt style:
  - “Create a minimal ws server that supports join/answer events and broadcasts a leaderboard.”
- Verification Steps (mandatory):
  - Manually reviewed all message validation paths to avoid crashes on bad input.
  - Simulated join + answer flows to confirm scores update and leaderboard broadcasts.
  - Verified cleanup logic removes empty sessions and does not leak sockets.
  - Ensured JSON payloads are consistently structured for client parsing.

## Flutter (Cubit) Assistance
- Tool: ChatGPT (Codex CLI)
- Tasks:
  - Outlined Cubit state transitions and mock question list.
  - Drafted basic Join/Quiz/Leaderboard screens with BlocBuilder usage.
- Prompt style:
  - “Build a minimal Cubit-based Flutter flow for join/quiz/leaderboard.”
- Verification Steps:
  - Reviewed navigation/state transitions: idle -> inQuiz -> completed.
  - Ensured WebSocket message parsing updates leaderboard and score.
  - Confirmed default server URL is configurable in the Join screen.

## Protocol Update (Server-owned Questions)
- Tool: ChatGPT (Codex CLI)
- Tasks:
  - Updated ws_server to own question list and validate answers server-side.
  - Updated Flutter Cubit/repo to consume `quiz_init` and send `{ questionId, choice }`.
  - Updated system design doc with new protocol definitions.
- Verification Steps:
  - Ensured Flutter no longer stores correct answers.
  - Confirmed server emits `quiz_init` on join and rejects invalid choices.
  - Updated unit tests to reflect server-provided questions.
