import json

from workers import Response, WorkerEntrypoint

from renderer import render_pdf


class Default(WorkerEntrypoint):
    async def fetch(self, request):
        if request.method == "GET":
            return Response('{"status":"ok","service":"code-edu-pdf-worker"}', headers={"Content-Type": "application/json"})
        try:
            report = await request.json()
            pdf_bytes = render_pdf(report)
            return Response(pdf_bytes, headers={"Content-Type": "application/pdf"})
        except Exception as exc:
            return Response(
                json.dumps({"error": str(exc)}),
                status_code=400,
                headers={"Content-Type": "application/json"},
            )
