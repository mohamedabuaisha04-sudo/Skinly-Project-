import { Router } from 'express';
import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';

import { config } from '../config.js';
import nodemailer from 'nodemailer';
import { authGuard } from '../middleware/auth.js';
import {
  clearUserResetCode,
  createUser,
  findUserByEmail,
  findUserById,
  deleteUserById,
  setUserResetCode,
  setUserResetVerified,
  updateUserPasswordByEmail,
} from '../store/userStore.js';

const router = Router();

function isValidEmail(email) {
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email);
}

function publicUser(user) {
  return {
    id: user.id,
    name: user.name,
    email: user.email,
    role: user.role,
  };
}

function generateResetCode() {
  return String(Math.floor(100000 + Math.random() * 900000));
}

function isResetCodeExpired(user) {
  if (!user?.resetCodeExpiresAt) return true;
  return new Date(user.resetCodeExpiresAt).getTime() < Date.now();
}

router.post('/register', async (req, res, next) => {
  try {
    const { name, email, password, role } = req.body ?? {};

    if (!name || !email || !password) {
      return res.status(400).json({ message: 'name, email and password are required' });
    }

    if (!isValidEmail(email)) {
      return res.status(400).json({ message: 'Invalid email format' });
    }

    if (String(password).length < 6) {
      return res.status(400).json({ message: 'Password must be at least 6 characters' });
    }

    const existing = await findUserByEmail(email);
    if (existing) {
      return res.status(409).json({ message: 'Email is already registered' });
    }

    const passwordHash = await bcrypt.hash(password, 10);

    const user = await createUser({
      name,
      email,
      passwordHash,
      role: role === 'doctor' ? 'doctor' : 'patient',
    });

    const token = jwt.sign({ sub: user.id, email: user.email }, config.jwtSecret, {
      expiresIn: '7d',
    });

    return res.status(201).json({
      message: 'Account created successfully',
      token,
      user: publicUser(user),
    });
  } catch (error) {
    return next(error);
  }
});

router.post('/login', async (req, res, next) => {
  try {
    const { email, password } = req.body ?? {};

    if (!email || !password) {
      return res.status(400).json({ message: 'email and password are required' });
    }

    const user = await findUserByEmail(email);
    if (!user) {
      return res.status(401).json({ message: 'Invalid email or password' });
    }

    const matches = await bcrypt.compare(password, user.passwordHash);
    if (!matches) {
      return res.status(401).json({ message: 'Invalid email or password' });
    }

    const token = jwt.sign({ sub: user.id, email: user.email }, config.jwtSecret, {
      expiresIn: '7d',
    });

    return res.json({
      message: 'Login successful',
      token,
      user: publicUser(user),
    });
  } catch (error) {
    return next(error);
  }
});

router.post('/forgot-password', async (req, res, next) => {
  try {
    const { email } = req.body ?? {};

    if (!email) {
      return res.status(400).json({ message: 'email is required' });
    }

    if (!isValidEmail(email)) {
      return res.status(400).json({ message: 'Invalid email format' });
    }

    const user = await findUserByEmail(email);
    if (!user) {
      return res.status(404).json({ message: 'User not found' });
    }

    const resetCode = generateResetCode();
    const resetCodeExpiresAt = new Date(Date.now() + 10 * 60 * 1000).toISOString();
    const resetCodeHash = await bcrypt.hash(resetCode, 10);
    await setUserResetCode(email, resetCodeHash, resetCodeExpiresAt);

    // If SMTP configured, send the code by email. Otherwise keep returning demoCode for local testing.
    if (config.smtpHost && config.smtpUser && config.smtpPass) {
      try {
        const transporter = nodemailer.createTransport({
          host: config.smtpHost,
          port: config.smtpPort || 587,
          secure: Number(config.smtpPort) === 465,
          auth: {
            user: config.smtpUser,
            pass: config.smtpPass,
          },
        });

        const mailOptions = {
          from: config.smtpFrom || 'no-reply@skinly.app',
          to: user.email,
          subject: 'Skinly Password Reset Code',
          text: `Your Skinly password reset code is: ${resetCode}. It expires at ${resetCodeExpiresAt}`,
        };

        await transporter.sendMail(mailOptions);

        return res.json({ message: 'Reset code generated and emailed', expiresAt: resetCodeExpiresAt });
      } catch (mailErr) {
        // If email sending fails, still return demo code for local debugging but log the error
        console.error('Failed to send reset email', mailErr);
        return res.json({ message: 'Reset code generated (email failed)', demoCode: resetCode, expiresAt: resetCodeExpiresAt });
      }
    }

    return res.json({
      message: 'Reset code generated successfully',
      demoCode: resetCode,
      expiresAt: resetCodeExpiresAt,
    });
  } catch (error) {
    return next(error);
  }
});

router.post('/verify-reset-code', async (req, res, next) => {
  try {
    const { email, code } = req.body ?? {};

    if (!email || !code) {
      return res.status(400).json({ message: 'email and code are required' });
    }

    const user = await findUserByEmail(email);
    if (!user || !user.resetCodeHash) {
      return res.status(400).json({ message: 'Invalid or expired reset code' });
    }

    if (isResetCodeExpired(user)) {
      await clearUserResetCode(email);
      return res.status(400).json({ message: 'Invalid or expired reset code' });
    }

    const matches = await bcrypt.compare(String(code).trim(), user.resetCodeHash);
    if (!matches) {
      return res.status(400).json({ message: 'Invalid or expired reset code' });
    }

    await setUserResetVerified(email);

    return res.json({ message: 'Reset code verified' });
  } catch (error) {
    return next(error);
  }
});

router.post('/reset-password', async (req, res, next) => {
  try {
    const { email, code, password, confirmPassword } = req.body ?? {};

    if (!email || !code || !password || !confirmPassword) {
      return res.status(400).json({ message: 'email, code, password and confirmPassword are required' });
    }

    if (String(password).length < 6) {
      return res.status(400).json({ message: 'Password must be at least 6 characters' });
    }

    if (password !== confirmPassword) {
      return res.status(400).json({ message: 'Passwords do not match' });
    }

    const user = await findUserByEmail(email);
    if (!user || !user.resetCodeHash) {
      return res.status(400).json({ message: 'Invalid or expired reset code' });
    }

    if (isResetCodeExpired(user)) {
      await clearUserResetCode(email);
      return res.status(400).json({ message: 'Invalid or expired reset code' });
    }

    const matches = await bcrypt.compare(String(code).trim(), user.resetCodeHash);
    if (!matches) {
      return res.status(400).json({ message: 'Invalid or expired reset code' });
    }

    const passwordHash = await bcrypt.hash(password, 10);
    await updateUserPasswordByEmail(email, passwordHash);
    await clearUserResetCode(email);

    return res.json({ message: 'Password updated successfully' });
  } catch (error) {
    return next(error);
  }
});

router.get('/me', authGuard, async (req, res, next) => {
  try {
    const user = await findUserById(req.user.sub);

    if (!user) {
      return res.status(404).json({ message: 'User not found' });
    }

    return res.json({ user: publicUser(user) });
  } catch (error) {
    return next(error);
  }
});

router.delete('/delete-account', authGuard, async (req, res, next) => {
  try {
    const userId = req.user?.sub;
    if (!userId) return res.status(400).json({ message: 'Invalid user' });

    const user = await findUserById(userId);
    if (!user) return res.status(404).json({ message: 'User not found' });

    const removed = await deleteUserById(userId);
    if (!removed) return res.status(500).json({ message: 'Failed to delete user' });

    return res.json({ message: 'Account deleted' });
  } catch (error) {
    return next(error);
  }
});

export default router;
