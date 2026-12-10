import json
import re

from workers import Response, WorkerEntrypoint, Request

SUSPICIOUS_PATTERNS = [
    (r"eval\s*\(", "dynamic eval usage"),
    (r"exec\s*\(", "dynamic exec usage"),
    (r"child_process|subprocess", "process spawning"),
    (r"os\.system|shell=True", "shell execution"),
    (r"<script[^>]*src=", "external script loading"),
    (r"document\.cookie", "cookie access"),
    (r"localStorage\.clear\s*\(\s*\)", "storage wipe"),
    (r"(?i)(drop\s+table|delete\s+from)\s", "destructive SQL"),
    (r"\.\./", "path traversal attempt"),
]

STYLE_PATTERNS = [
    (r"\bTODO\b|\bFIXME\b|\bHACK\b", "unfinished markers present"),
]


def scan(content, language=""):
    issues = []
    risk_score = 0
    for pattern, label in SUSPICIOUS_PATTERNS:
        if re.search(pattern, content):
            issues.append({"severity": "high", "label": label})
            risk_score += 40
    for pattern, label in STYLE_PATTERNS:
        if re.search(pattern, content):
            issues.append({"severity": "low", "label": label})
            risk_score += 5
    line_count = content.count("\n") + 1
    if line_count > 400:
        issues.append({"severity": "low", "label": "very long snippet"})
        risk_score += 10
    nesting = content.count("{") - content.count("}")
    if abs(nesting) > 2:
        issues.append({"severity": "info", "label": "unbalanced braces"})
    verdict = "clean" if not issues else ("review" if risk_score < 80 else "blocked")
    return {"verdict": verdict, "risk_score": min(100, risk_score), "issues": issues}


class Default(WorkerEntrypoint):
    async def fetch(self, request):
        request = Request(request)
        if request.method == "GET":
            return Response('{"status":"ok","service":"code-edu-code-analysis-worker"}', headers={"Content-Type": "application/json"})
        try:
            payload = await request.json()
            result = scan(str(payload.get("content", "")), payload.get("language", ""))
            return Response(json.dumps(result), headers={"Content-Type": "application/json"})
        except Exception as exc:
            return Response(json.dumps({"error": str(exc)}), status_code=400, headers={"Content-Type": "application/json"})
