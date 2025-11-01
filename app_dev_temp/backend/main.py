import uvicorn
from fastapi import FastAPI
from router import websocket, upload

app = FastAPI()

app.include_router(websocket.router)
app.include_router(upload.router)

if __name__ == "__main__":
    uvicorn.run("main:app", host="127.0.0.1", port=8000, reload=True)
