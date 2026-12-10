import json
import struct

from workers import Response, WorkerEntrypoint, Request
from js import Uint8Array

PNG_MAGIC = b"\x89PNG\r\n\x1a\n"
JPEG_SOI = b"\xff\xd8"
WEBP_RIFF = b"RIFF"
ALLOWED_MAX_DIMENSION = 8192


def inspect_png(data):
    width, height = struct.unpack(">II", data[16:24])
    return {"format": "png", "width": width, "height": height}


def inspect_jpeg(data):
    index = 2
    while index < len(data) - 9:
        if data[index] != 0xFF:
            index += 1
            continue
        marker = data[index + 1]
        if marker in (0xC0, 0xC1, 0xC2, 0xC3):
            height, width = struct.unpack(">HH", data[index + 5:index + 9])
            return {"format": "jpeg", "width": width, "height": height}
        seg_len = struct.unpack(">H", data[index + 2:index + 4])[0]
        if seg_len < 2 or index + 2 + seg_len > len(data):
            break
        index += 2 + seg_len
    return {"format": "jpeg", "width": 0, "height": 0}


def inspect_webp(data):
    if data[12:16] == b"VP8X":
        width = 1 + int.from_bytes(data[24:27], "little")
        height = 1 + int.from_bytes(data[27:30], "little")
        return {"format": "webp", "width": width, "height": height}
    return {"format": "webp", "width": 0, "height": 0}


def inspect(data):
    if len(data) < 30:
        return {"valid": False, "reason": "truncated image"}
    if data[:8] == PNG_MAGIC and data[12:16] == b"IHDR":
        meta = inspect_png(data)
    elif data[:2] == JPEG_SOI:
        meta = inspect_jpeg(data)
    elif data[:4] == WEBP_RIFF and data[8:12] == b"WEBP":
        meta = inspect_webp(data)
    else:
        return {"valid": False, "reason": "unsupported image format"}
    if not 0 < meta["width"] <= ALLOWED_MAX_DIMENSION or not 0 < meta["height"] <= ALLOWED_MAX_DIMENSION:
        return {**meta, "valid": False, "reason": "image dimensions exceed limits"}
    return {**meta, "valid": True}


class Default(WorkerEntrypoint):
    async def fetch(self, request):
        request = Request(request)
        path = getattr(request, "path", "") or ""
        if request.method == "GET":
            return Response('{"status":"ok","service":"code-edu-image-worker"}', headers={"Content-Type": "application/json"})
        buffer = await request.buffer()
        body = bytes(Uint8Array.new(buffer).to_py())
        if not body:
            return Response(json.dumps({"error": "empty body"}), status_code=400, headers={"Content-Type": "application/json"})

        result = inspect(body)
        status_code = 200 if result.get("valid") else 400
        return Response(json.dumps({**result, "bytes": len(body)}), status_code=status_code, headers={"Content-Type": "application/json"})
