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

async function updateUsers(mutator) {
  const users = await readUsers();
  const updatedUsers = await mutator(users);
  await writeUsers(updatedUsers);
  return updatedUsers;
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

export async function updateUserByEmail(email, updater) {
  const normalizedEmail = email.toLowerCase().trim();
  let updatedUser = null;

  await updateUsers((users) => {
    const index = users.findIndex((user) => user.email.toLowerCase() === normalizedEmail);
    if (index === -1) {
      return users;
    }

    const nextUser = updater({ ...users[index] });
    users[index] = nextUser;
    updatedUser = nextUser;
    return users;
  });

  return updatedUser;
}

export async function updateUserPasswordByEmail(email, passwordHash) {
  return updateUserByEmail(email, (user) => ({
    ...user,
    passwordHash,
  }));
}

export async function setUserResetCode(email, resetCodeHash, resetCodeExpiresAt) {
  return updateUserByEmail(email, (user) => ({
    ...user,
    resetCodeHash,
    resetCodeExpiresAt,
    resetCodeVerifiedAt: null,
  }));
}

export async function clearUserResetCode(email) {
  return updateUserByEmail(email, (user) => {
    const nextUser = { ...user };
    delete nextUser.resetCodeHash;
    delete nextUser.resetCodeExpiresAt;
    delete nextUser.resetCodeVerifiedAt;
    return nextUser;
  });
}

export async function setUserResetVerified(email) {
  return updateUserByEmail(email, (user) => ({
    ...user,
    resetCodeVerifiedAt: new Date().toISOString(),
  }));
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

export async function deleteUserById(id) {
  let removed = false;
  await updateUsers((users) => {
    const filtered = users.filter((u) => u.id !== id);
    removed = filtered.length !== users.length;
    return filtered;
  });
  return removed;
}
