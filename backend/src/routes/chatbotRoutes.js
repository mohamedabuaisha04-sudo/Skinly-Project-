import { Router } from 'express';
import { GoogleGenAI } from '@google/genai';

import { config } from '../config.js';

const router = Router();
const ai = new GoogleGenAI({ apiKey: config.geminiApiKey });

const SYSTEM_PROMPT = [
  'You are Skinly, a concise and helpful skin health assistant.',
  'Give supportive guidance, ask clarifying questions when needed, and avoid pretending to be a doctor.',
  'Do not diagnose with certainty. If symptoms sound severe, urgent, or uncertain, recommend seeing a dermatologist or urgent care.',
  'Keep replies short, clear, and friendly.',
].join(' ');

function normalizeHistory(history) {
  if (!Array.isArray(history)) {
    return [];
  }

  return history
    .slice(-12)
    .filter((item) => item && typeof item.text === 'string' && item.text.trim().length > 0)
    .map((item) => ({
      role: item.isBot ? 'model' : 'user',
      parts: [{ text: item.text.trim() }],
    }));
}

function normalizeAttachment(attachment) {
  if (!attachment || typeof attachment !== 'object') {
    return null;
  }

  const base64 = typeof attachment.base64 === 'string' ? attachment.base64.trim() : '';
  const mimeType = typeof attachment.mimeType === 'string' ? attachment.mimeType.trim() : '';

  if (!base64 || !mimeType) {
    return null;
  }

  return {
    inlineData: {
      mimeType,
      data: base64,
    },
  };
}

router.post('/message', async (req, res, next) => {
  try {
    const { message, history, attachment } = req.body ?? {};
    const prompt = typeof message === 'string' ? message.trim() : '';

    if (!prompt) {
      return res.status(400).json({ message: 'message is required' });
    }

    if (!config.geminiApiKey) {
      return res.status(500).json({ message: 'Gemini API key is not configured' });
    }

    const attachmentPart = normalizeAttachment(attachment);

    const contents = [
      ...normalizeHistory(history),
      {
        role: 'user',
        parts: [
          { text: prompt },
          ...(attachmentPart ? [attachmentPart] : []),
        ],
      },
    ];

    const data = await ai.models.generateContent({
      model: config.geminiModel,
      contents,
      config: {
        systemInstruction: SYSTEM_PROMPT,
        temperature: 0.4,
        topP: 0.95,
        maxOutputTokens: 500,
      },
    });

    const reply = data?.text?.trim();

    if (!reply) {
      return res.status(502).json({ message: 'Gemini returned an empty response' });
    }

    return res.json({ reply, source: 'gemini' });
  } catch (error) {
    return res.status(502).json({
      message: 'Gemini request failed',
      details: error?.message || 'Unknown Gemini SDK error',
    });
  }
});

export default router;
