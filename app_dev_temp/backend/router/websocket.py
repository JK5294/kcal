from fastapi import APIRouter, WebSocket, WebSocketDisconnect, Depends, Query, status
# from fastapi.websockets import WebSocketException
from .connection_manager import ConnectionManager

manager = ConnectionManager()
router = APIRouter()
@router.websocket("/ws/{client_id}")
async def websocket_endpoint(websocket: WebSocket, client_id: str):
    await manager.connect(websocket,client_id)
    try:
        while True:
            data = await websocket.receive_bytes()
            await websocket.send_text(f"{data}")

    except WebSocketDisconnect:
        manager.disconnect(websocket)
