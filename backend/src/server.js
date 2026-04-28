import express from 'express';
import cors from 'cors';

import { config } from './config.js';
import { initStore } from './store/userStore.js';
import authRoutes from './routes/authRoutes.js';
import chatbotRoutes from './routes/chatbotRoutes.js';

const app = express();

app.use(cors());
// Increase body size limits to support image uploads (base64) from the app
app.use(express.json({ limit: '20mb' }));
app.use(express.urlencoded({ limit: '20mb', extended: true }));

app.get('/api/health', (_req, res) => {
  res.json({ ok: true, service: 'skinly-backend' });
});

// Admin info: returns detected AI provider and masked API key for quick checks
app.get('/api/admin/ai-info', (_req, res) => {
  const provider = config.aiProvider || 'google';
  const key = config.aiApiKey || config.geminiApiKey || '';
  const masked = key ? `${key.slice(0,6)}...${key.slice(-6)}` : '';
  res.json({ provider, keyMask: masked, model: config.aiModel });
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
