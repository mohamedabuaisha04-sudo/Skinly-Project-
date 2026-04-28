import dotenv from 'dotenv';

dotenv.config();

export const config = {
  port: Number(process.env.PORT || 4000),
  jwtSecret: process.env.JWT_SECRET || 'dev-secret-change-me',
  dataDir: process.env.DATA_DIR || './data',
  // Backwards-compatible: support GEMINI_API_KEY but prefer a generic AI key
  geminiApiKey: process.env.GEMINI_API_KEY || '',
  // Generic AI key that can be OpenAI/OpenRouter or Google Gemini
  aiApiKey: process.env.AI_API_KEY || process.env.GEMINI_API_KEY || process.env.OPENAI_API_KEY || process.env.OPENROUTER_API_KEY || '',
  // Provider hint: 'google' (Gemini), 'openai', or 'openrouter'. If not set, auto-detect from key prefix.
  aiProvider: process.env.AI_PROVIDER || (() => {
    const k = (process.env.AI_API_KEY || process.env.GEMINI_API_KEY || process.env.OPENAI_API_KEY || process.env.OPENROUTER_API_KEY || '').trim();
    if (!k) return 'google';
    if (k.startsWith('sk-or-')) return 'openrouter';
    if (k.startsWith('sk-')) return 'openai';
    return 'google';
  })(),
  aiModel: process.env.AI_MODEL || process.env.GEMINI_MODEL || 'gpt-3.5-turbo',
  forceFallback: (process.env.FORCE_FALLBACK || 'false').toLowerCase() === 'true',
  // SMTP configuration for sending emails (forgot/reset password)
  smtpHost: process.env.SMTP_HOST || '',
  smtpPort: Number(process.env.SMTP_PORT || 587),
  smtpUser: process.env.SMTP_USER || '',
  smtpPass: process.env.SMTP_PASS || '',
  smtpFrom: process.env.SMTP_FROM || 'no-reply@skinly.app',
};
