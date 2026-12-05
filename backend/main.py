import os
from typing import Any

import httpx
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field

app = FastAPI(title="NEXORA AI API", version="1.0.0")
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["POST", "GET"],
    allow_headers=["*"],
)

class ChatRequest(BaseModel):
    message: str = Field(min_length=1, max_length=6000)

@app.get("/health")
async def health() -> dict[str, str]:
    return {"status": "ok", "service": "NEXORA AI"}

@app.post("/chat")
async def chat(payload: ChatRequest) -> dict[str, Any]:
    api_key = os.getenv("GEMINI_API_KEY")
    if not api_key:
        raise HTTPException(status_code=503, detail="AI server setup is incomplete.")
    url = "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent"
    body = {
        "systemInstruction": {
            "parts": [{"text": "You are NEXORA AI, a helpful, safe, respectful multilingual assistant. Reply naturally in the language used by the user. Do not claim to perform actions you cannot perform."}]
        },
        "contents": [{"role": "user", "parts": [{"text": payload.message}]}],
        "generationConfig": {"temperature": 0.7, "maxOutputTokens": 1200},
    }
    try:
        async with httpx.AsyncClient(timeout=40) as client:
            response = await client.post(url, params={"key": api_key}, json=body)
        if response.status_code != 200:
            raise HTTPException(status_code=502, detail="The AI provider did not accept the request. Check the server key and quota.")
        data = response.json()
        reply = data["candidates"][0]["content"]["parts"][0]["text"]
        return {"reply": reply}
    except HTTPException:
        raise
    except (httpx.HTTPError, KeyError, IndexError, ValueError):
        raise HTTPException(status_code=502, detail="Could not get a response from the AI service.")
