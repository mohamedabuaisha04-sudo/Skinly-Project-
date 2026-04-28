import { Router } from 'express';
import { GoogleGenAI } from '@google/genai';

import { config } from '../config.js';

const router = Router();
let ai = null;
if (config.aiProvider === 'google') {
  ai = new GoogleGenAI({ apiKey: config.aiApiKey || config.geminiApiKey });
}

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

function generateFallbackReply(prompt) {
  const clean = String(prompt || '').trim();
  const short = clean.length > 120 ? `${clean.slice(0,120)}...` : clean;
  // Helpful, non-technical fallback that invites clarification
  return `I can't reach the AI service right now. I received: "${short}". ` +
    'Please provide a bit more detail or try again shortly; meanwhile, how can I help further?';
}

router.post('/message', async (req, res, next) => {
  try {
    console.log('Incoming chat request body:', req.body);
    console.log('Config provider/key prefix:', config.aiProvider, (config.aiApiKey||config.geminiApiKey||'').slice(0,10));
    const { message, history, attachment } = req.body ?? {};
    const prompt = typeof message === 'string' ? message.trim() : '';

    if (!prompt) {
      return res.status(400).json({ message: 'message is required' });
    }

    if (!config.aiApiKey && !config.geminiApiKey) {
      return res.status(500).json({ message: 'AI API key is not configured' });
    }

    // If FORCE_FALLBACK is enabled, return a canned safe reply immediately.
    if (config.forceFallback) {
      const fb = generateFallbackReply(prompt);
      return res.json({ reply: fb, source: 'fallback' });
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

    // Support multiple providers: google (Gemini), openai, openrouter
    const provider = config.aiProvider || 'google';

    // Convert normalized history into a simple messages array for OpenAI-like APIs
    const toOpenAIMessages = (normalized) => {
      const out = [];
      for (const item of normalized) {
        const role = item.role === 'model' ? 'assistant' : 'user';
        const text = Array.isArray(item.parts) ? item.parts.map(p => p.text || '').join('\n') : '';
        if (text) out.push({ role, content: text });
      }
      return out;
    };

    if (provider === 'google') {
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
        console.error('Gemini returned empty response, using fallback.');
        const fb = generateFallbackReply(prompt);
        return res.json({ reply: fb, source: 'fallback' });
      }

      return res.json({ reply, source: 'gemini' });
    }

    // For OpenAI / OpenRouter-style APIs we'll call the HTTP chat completions endpoint.
    const messages = [
      { role: 'system', content: SYSTEM_PROMPT },
      ...toOpenAIMessages(normalizeHistory(history)),
      { role: 'user', content: prompt },
    ];

    // If there's an attachment, include a short descriptor in the messages
    // and pass the attachment inline in the HTTP payload under `attachment`.
    if (attachmentPart) {
      messages.push({ role: 'user', content: `Attachment: ${attachmentPart.inlineData?.mimeType || 'file'} - ${attachmentPart.inlineData ? 'inline' : ''}. Please analyze the attached data.` });
    }

    console.log('Chatbot provider:', provider, 'aiModel:', config.aiModel);
    console.log('Masked key prefix:', (config.aiApiKey || config.geminiApiKey || '').slice(0,10));
    console.log('Messages count:', messages.length);

    try {
      let url = '';
      const key = config.aiApiKey || config.geminiApiKey;
      let bodyPayload = {};

      if (provider === 'openai') {
        url = 'https://api.openai.com/v1/chat/completions';
        bodyPayload = {
          model: config.aiModel || 'gpt-3.5-turbo',
          messages,
          temperature: 0.4,
          max_tokens: 500,
        };
        i// ده الكود اللي هيخلي أي طلب يروح لـ Together AI فوراً
let url = "https://api.together.xyz/v1/chat/completions";
let key = process.env.AI_API_KEY;
        bodyPayload = {
          model: config.aiModel || 'gpt-3.5-turbo',
          input: messages.map(m => ({ role: m.role, content: m.content })),
          temperature: 0.4,
          max_tokens: 500,
        };
        if (attachmentPart) bodyPayload.attachment = attachmentPart.inlineData;
      } else {
        return res.status(500).json({ message: `Unsupported AI provider: ${provider}` });
      }

      const response = await fetch(url, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${key}`,
        },
        body: JSON.stringify(bodyPayload),
      });

      let result;
      try {
        result = await response.json();
      } catch (parseErr) {
        const bodyText = await response.text().catch(() => '<unreadable>');
        console.error('Failed to parse provider JSON:', parseErr, bodyText);
        return res.status(502).json({ message: `${provider} returned invalid JSON`, details: bodyText });
      }

      if (!response.ok) {
        console.error('Provider HTTP error', response.status, result);
        const fb = generateFallbackReply(prompt);
        return res.json({ reply: fb, source: 'fallback' });
      }

      // Parse OpenAI-style response
      let replyText = '';
      if (result?.choices && result.choices.length) {
        const choice = result.choices[0];
        if (choice.message?.content) replyText = choice.message.content;
        else if (choice.text) replyText = choice.text; // fallback
      }

      // OpenRouter sometimes nests output differently
      if (!replyText && result?.output?.length) {
        replyText = result.output.map(o => o.content || '').join('\n');
      }

      if (!replyText) {
        console.error(`${provider} returned empty response, using fallback.`, result);
        const fb = generateFallbackReply(prompt);
        return res.json({ reply: fb, source: 'fallback' });
      }

      return res.json({ reply: replyText.trim(), source: provider });
    } catch (err) {
      console.error('Provider request error:', err);
      const fb = generateFallbackReply(prompt);
      return res.json({ reply: fb, source: 'fallback' });
    }
  } catch (error) {
    console.error('Top-level chatbot error:', error);
    const fb = generateFallbackReply((req.body && req.body.message) || '');
    return res.json({ reply: fb, source: 'fallback' });
  }
});

export default router;
