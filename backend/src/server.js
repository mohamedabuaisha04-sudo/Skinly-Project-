import express from 'express';
import cors from 'cors';

import { config } from './config.js';
import { initStore } from './store/userStore.js';
import authRoutes from './routes/authRoutes.js';
import chatbotRoutes from './routes/chatbotRoutes.js';

const app = express();

app.use(cors());
app.use(express.json());

app.get('/api/health', (_req, res) => {
  res.json({ ok: true, service: 'skinly-backend' });
});

app.use('/api/auth', authRoutes);
app.use('/api/chatbot', chatbotRoutes);

app.use((err, _req, res, _next) => {
  console.error(err);
  res.status(500).json({ message: 'Internal server error' });
});

await initStore();

const server = app.listen(config.port, () => {
  console.log(`Skinly backend running on http://localhost:${config.port}`);
});

server.on('error', async (error) => {
  if (error?.code !== 'EADDRINUSE') {
    throw error;
  }

  try {
    const response = await fetch(`http://localhost:${config.port}/api/health`);
    const data = await response.json();

    if (response.ok && data?.service === 'skinly-backend') {
      console.log(
        `Skinly backend is already running on http://localhost:${config.port}`,
      );
      process.exit(0);
      return;
    }
  } catch {
    // If health check fails, fall through to the error exit below.
  }

  console.error(`Port ${config.port} is already in use by another process.`);
  process.exit(1);
});
