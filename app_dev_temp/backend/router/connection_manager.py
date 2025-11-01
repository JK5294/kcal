from fastapi import WebSocket
from typing import List

# 管理多个 WebSocket 连接的管理器
class ConnectionManager:
    def __init__(self):
        self.active_connections: dict[int, WebSocket] = {}

    # 添加新连接
    async def connect(self, websocket: WebSocket,client_id: str):
        await websocket.accept()
        self.active_connections[client_id] = websocket

    # 移除断开的连接
    def disconnect(self, client_id: str):
        self.active_connections.pop(client_id, None)

    # 向所有连接广播消息
    async def broadcast(self, message: str):
        for connection in self.active_connections:
            await connection.send_text(message)

    async def send_personal_message(self, message: str, client_id: str):
        websocket = self.active_connections.get(client_id)
        if websocket:
            await websocket.send_text(message)
