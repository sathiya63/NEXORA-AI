# NEXORA AI backend

FastAPI service for live Gemini chat.

Set `GEMINI_API_KEY` as a private environment variable on the hosting provider. Never commit the key or place it inside the APK.

Start command: `uvicorn main:app --host 0.0.0.0 --port $PORT`

Health check: `/health`; chat endpoint: `POST /chat` with JSON `{"message":"Hello"}`.
