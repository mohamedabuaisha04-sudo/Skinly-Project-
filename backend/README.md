# Skinly Backend

Simple Node.js auth backend for the Flutter app.

## Tech
- Express
- JWT authentication
- bcrypt password hashing
- JSON file storage (`backend/data/users.json`)

## Setup
1. Open terminal in `backend` folder.
2. Install dependencies:

```bash
npm install
```

3. Create env file:

```bash
copy .env.example .env
```

4. Start server:

```bash
npm start
```

Server runs on `http://localhost:4000` by default.

## Endpoints
### Health
- `GET /api/health`

### Register
- `POST /api/auth/register`

Request body:
```json
{
  "name": "Menna",
  "email": "menna@example.com",
  "password": "123456",
  "role": "patient"
}
```

### Login
- `POST /api/auth/login`

Request body:
```json
{
  "email": "menna@example.com",
  "password": "123456"
}
```

### Current user
- `GET /api/auth/me`
- Header: `Authorization: Bearer <token>`

## Notes
- This is a local development backend.
- User data is stored in `backend/data/users.json`.
- For production, move to a real database and stronger security settings.
