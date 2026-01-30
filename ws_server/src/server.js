'use strict';

const http = require('http');
const { WebSocketServer } = require('ws');

const PORT = process.env.PORT ? Number(process.env.PORT) : 8080;

const sessions = new Map();

function nowIso() {
  return new Date().toISOString();
}

function getQuestionsForQuiz(quizId) {
  return [
    {
      id: `${quizId}-q1`,
      text: 'Choose the synonym of "happy"',
      options: ['sad', 'joyful', 'angry', 'tired'],
      correctIndex: 1
    },
    {
      id: `${quizId}-q2`,
      text: 'Choose the antonym of "cold"',
      options: ['hot', 'cool', 'chilly', 'icy'],
      correctIndex: 0
    },
    {
      id: `${quizId}-q3`,
      text: 'Which word means "quick"?',
      options: ['rapid', 'slow', 'late', 'lazy'],
      correctIndex: 0
    },
    {
      id: `${quizId}-q4`,
      text: 'Choose the synonym of "bright"',
      options: ['dark', 'shiny', 'dull', 'dim'],
      correctIndex: 1
    },
    {
      id: `${quizId}-q5`,
      text: 'Which word means "begin"?',
      options: ['start', 'stop', 'end', 'close'],
      correctIndex: 0
    },
    {
      id: `${quizId}-q6`,
      text: 'Choose the antonym of "easy"',
      options: ['simple', 'hard', 'light', 'clear'],
      correctIndex: 1
    },
    {
      id: `${quizId}-q7`,
      text: 'Which word means "tiny"?',
      options: ['huge', 'small', 'giant', 'vast'],
      correctIndex: 1
    },
    {
      id: `${quizId}-q8`,
      text: 'Choose the synonym of "silent"',
      options: ['noisy', 'quiet', 'loud', 'rowdy'],
      correctIndex: 1
    },
    {
      id: `${quizId}-q9`,
      text: 'Which word means "finish"?',
      options: ['begin', 'end', 'start', 'open'],
      correctIndex: 1
    },
    {
      id: `${quizId}-q10`,
      text: 'Choose the antonym of "strong"',
      options: ['weak', 'powerful', 'solid', 'tough'],
      correctIndex: 0
    }
  ];
}

function getOrCreateSession(quizId) {
  let session = sessions.get(quizId);
  if (!session) {
    session = {
      quizId,
      questions: getQuestionsForQuiz(quizId),
      participants: new Map(),
      sockets: new Set(),
      createdAt: nowIso()
    };
    sessions.set(quizId, session);
  }
  return session;
}

function buildLeaderboard(session) {
  const leaderboard = Array.from(session.participants.values())
    .map((p) => ({
      userId: p.userId,
      name: p.name,
      score: p.score,
      joinedAt: p.joinedAt,
      lastActiveAt: p.lastActiveAt
    }))
    .sort((a, b) => {
      if (b.score !== a.score) return b.score - a.score;
      return a.name.localeCompare(b.name);
    });

  return leaderboard;
}

function broadcastToSession(session, payload) {
  const message = JSON.stringify(payload);
  for (const ws of session.sockets) {
    if (ws.readyState === ws.OPEN) {
      ws.send(message);
    }
  }
}

function send(ws, payload) {
  if (ws.readyState === ws.OPEN) {
    ws.send(JSON.stringify(payload));
  }
}

function removeSocketFromSession(ws) {
  if (!ws.meta) return;
  const { quizId, userId } = ws.meta;
  const session = sessions.get(quizId);
  if (!session) return;

  session.sockets.delete(ws);
  if (userId) {
    session.participants.delete(userId);
  }

  if (session.participants.size === 0) {
    sessions.delete(quizId);
  }
}

function validateJoin(payload) {
  if (!payload.quizId || !payload.userId || !payload.name) {
    return 'quizId, userId, and name are required';
  }
  return null;
}

function validateAnswer(payload) {
  if (!payload.quizId || !payload.userId || !payload.questionId) {
    return 'quizId, userId, and questionId are required';
  }
  if (payload.choice === undefined || payload.choice === null) {
    return 'choice is required';
  }
  return null;
}

const server = http.createServer((req, res) => {
  if (req.url === '/healthz') {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ status: 'ok', time: nowIso() }));
    return;
  }

  res.writeHead(404, { 'Content-Type': 'application/json' });
  res.end(JSON.stringify({ error: 'not found' }));
});

const wss = new WebSocketServer({ server });

wss.on('connection', (ws) => {
  ws.meta = null;

  send(ws, {
    type: 'welcome',
    message: 'Connected to real-time quiz server',
    time: nowIso()
  });

  ws.on('message', (raw) => {
    let payload;
    try {
      payload = JSON.parse(raw.toString());
    } catch (error) {
      send(ws, { type: 'error', error: 'invalid_json' });
      return;
    }

    if (!payload || typeof payload.type !== 'string') {
      send(ws, { type: 'error', error: 'missing_type' });
      return;
    }

    if (payload.type === 'join') {
      const issue = validateJoin(payload);
      if (issue) {
        send(ws, { type: 'error', error: 'invalid_join', detail: issue });
        return;
      }

      const session = getOrCreateSession(payload.quizId);
      if (session.participants.has(payload.userId)) {
        send(ws, {
          type: 'error',
          error: 'duplicate_user',
          detail: 'This user_id is already logged in. Please try another.'
        });
        return;
      }
      session.sockets.add(ws);

      const now = nowIso();
      const participant = {
        userId: payload.userId,
        name: payload.name,
        score: 0,
        joinedAt: now,
        lastActiveAt: now
      };
      session.participants.set(payload.userId, participant);

      ws.meta = { quizId: payload.quizId, userId: payload.userId };

      send(ws, {
        type: 'joined',
        quizId: payload.quizId,
        participant,
        leaderboard: buildLeaderboard(session)
      });

      send(ws, {
        type: 'quiz_init',
        quizId: payload.quizId,
        questions: session.questions.map((q) => ({
          id: q.id,
          text: q.text,
          options: q.options
        }))
      });

      broadcastToSession(session, {
        type: 'leaderboard',
        quizId: payload.quizId,
        leaderboard: buildLeaderboard(session),
        updatedAt: nowIso()
      });
      return;
    }

    if (payload.type === 'answer') {
      const issue = validateAnswer(payload);
      if (issue) {
        send(ws, { type: 'error', error: 'invalid_answer', detail: issue });
        return;
      }

      const session = sessions.get(payload.quizId);
      if (!session) {
        send(ws, { type: 'error', error: 'session_not_found' });
        return;
      }

      const participant = session.participants.get(payload.userId);
      if (!participant) {
        send(ws, { type: 'error', error: 'participant_not_found' });
        return;
      }

      const question = session.questions.find((q) => q.id === payload.questionId);
      if (!question) {
        send(ws, { type: 'error', error: 'question_not_found' });
        return;
      }

      const choice = Number(payload.choice);
      if (!Number.isInteger(choice)) {
        send(ws, { type: 'error', error: 'invalid_choice' });
        return;
      }

      const correct = choice === question.correctIndex;
      const points = correct ? 1 : 0;
      if (correct) {
        participant.score += points;
      }
      participant.lastActiveAt = nowIso();

      send(ws, {
        type: 'answer_ack',
        quizId: payload.quizId,
        userId: payload.userId,
        questionId: payload.questionId,
        awarded: points,
        score: participant.score,
        correct
      });

      broadcastToSession(session, {
        type: 'leaderboard',
        quizId: payload.quizId,
        leaderboard: buildLeaderboard(session),
        updatedAt: nowIso()
      });
      return;
    }

    if (payload.type === 'leave') {
      removeSocketFromSession(ws);
      send(ws, { type: 'left', time: nowIso() });
      return;
    }

    send(ws, { type: 'error', error: 'unknown_type' });
  });

  ws.on('close', () => {
    removeSocketFromSession(ws);
  });
});

server.listen(PORT, () => {
  console.log(`[ws-server] listening on :${PORT}`);
});

/*
  AI_COLLABORATION_NOTE
  Tool: ChatGPT (Codex CLI)
  Task: Drafted the WebSocket server structure, session/leaderboard data flow, and
  message handling scaffolding. Prompted for a simple, reliable protocol and in-memory
  session management.
  Verification: Manually reviewed event validation paths, simulated join/answer flows,
  and ensured leaderboard sorting is deterministic. Checked for crash paths on invalid
  payloads and ensured socket cleanup removes empty sessions.
*/
