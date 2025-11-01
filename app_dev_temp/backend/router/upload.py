from fastapi import APIRouter, File, UploadFile, Depends, Request, HTTPException, status, WebSocket
from services.asny_photo import AIPhotoAnalyzer
from .websocket import manager
from typing import Annotated

router = APIRouter()

@router.post('/loadFile/')
async def create_file(file: Annotated[bytes, File()], request: Request, client_id: str):
    result =  AIPhotoAnalyzer.analyze_image(file)
    # print(request)
    # print(result.text)
    # re_toStr = str(result.text)
    print(type(result.text))
    req = await manager.send_personal_message(result.text, client_id)
    print(type(req))
    return    # return result.text

# @router.post("/upload/")
# async def create_file(file: UploadFile, request: Request):
#     # print(file)
#     content = await file.read()
#     result = AIPhotoAnalyzer.analyze_image(content)
#     # print(request)
#     await manager.send_personal_message(f"File processed successfully: {result}", client_id=1)

#     return {"message": "File uploaded successfully"}
