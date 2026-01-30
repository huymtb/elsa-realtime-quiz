# Real-Time Vocabulary Quiz — Coding Challenge

This submission implements the **real-time server component** (`ws_server`) and provides system design + AI collaboration documentation.

🎥 **Demo video:** https://drive.google.com/file/d/1fF7OIJ0xHnRyvLggrZSoC21zM0tcZfU3/view

## What’s Included
- `ws_server`: WebSocket server handling join/answer/leaderboard updates in real time.
- `docs/SYSTEM_DESIGN.md`: Architecture, data flow, tech choices.
- `docs/AI_NOTES.md`: Required AI collaboration notes (design + implementation).

## Run the Server
```bash
cd ws_server
npm install
npm start
```
Server starts on `ws://localhost:8080`.

## Run the Flutter App
```bash
cd flutter_app
flutter pub get
flutter run
```
Notes:
- Default server URL is `ws://localhost:8080`. For Android emulator use `ws://10.0.2.2:8080`.

## WebSocket Protocol (Example)
Join:
```json
{ "type": "join", "quizId": "quiz-1", "userId": "u1", "name": "Ava" }
```
Answer:
```json
{ "type": "answer", "quizId": "quiz-1", "userId": "u1", "questionId": "quiz-1-q1", "choice": 1 }
```
Leave:
```json
{ "type": "leave" }
```

Server broadcasts:
- `joined` (to the joining socket) with leaderboard snapshot
- `quiz_init` (to the joining socket) with quiz questions
- `leaderboard` (to all sockets in the session) after join/answer
- `answer_ack` (to the submitting socket)

## Notes
- Sessions are stored in memory for this challenge; in production, replace with Redis + PubSub.
- Scoring is deterministic and validated on the server.

## Files
- Design: `docs/SYSTEM_DESIGN.md`
- AI collaboration: `docs/AI_NOTES.md`
- Server: `ws_server/src/server.js`
