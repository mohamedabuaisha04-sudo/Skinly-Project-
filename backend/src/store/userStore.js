import fs from 'fs/promises';
import path from 'path';
import { v4 as uuidv4 } from 'uuid';

import { config } from '../config.js';

const dataDir = path.resolve(config.dataDir);
const usersFile = path.join(dataDir, 'users.json');

export async function initStore() {
  await fs.mkdir(dataDir, { recursive: true });

  try {
    await fs.access(usersFile);
  } catch {
    await fs.writeFile(usersFile, '[]', 'utf8');
  }
}

async function readUsers() {
  const raw = await fs.readFile(usersFile, 'utf8');
  return JSON.parse(raw);
}

async function writeUsers(users) {
  await fs.writeFile(usersFile, JSON.stringify(users, null, 2), 'utf8');
}

export async function findUserByEmail(email) {
  const users = await readUsers();
  const normalizedEmail = email.toLowerCase().trim();
  return users.find((u) => u.email.toLowerCase() === normalizedEmail) || null;
}

export async function findUserById(id) {
  const users = await readUsers();
  return users.find((u) => u.id === id) || null;
}

export async function createUser({ name, email, passwordHash, role = 'patient' }) {
  const users = await readUsers();

  const user = {
    id: uuidv4(),
    name: name.trim(),
    email: email.toLowerCase().trim(),
    passwordHash,
    role,
    createdAt: new Date().toISOString(),
  };

  users.push(user);
  await writeUsers(users);

  return user;
}
