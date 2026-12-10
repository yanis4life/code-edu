import json

from workers import Response, WorkerEntrypoint, Request


def build_insights(payload):
    stats = payload.get("stats") or {}
    languages = payload.get("languages") or []
    level = int(stats.get("level", 1))
    streak = int(stats.get("streak", 0))

    strongest = max(languages, key=lambda l: (l.get("passed", 0), l.get("percent", 0)), default=None)
    weakest = min((l for l in languages if l.get("total")), key=lambda l: l.get("passed", 0) / max(1, l["total"]), default=None)

    insights = []
    if streak >= 7:
        insights.append({"kind": "streak", "message": f"Impressive {streak} day streak. Protect it with one daily challenge."})
    elif streak == 0:
        insights.append({"kind": "streak", "message": "Start a streak today. One lesson is enough."})
    if level >= 10:
        insights.append({"kind": "level", "message": "You are a rising star. Try a timed duel for bonus XP."})
    if weakest:
        insights.append({"kind": "recommendation", "message": f"Recommended next course: {weakest['language']} ({weakest['passed']}/{weakest['total']} levels)."})
    if strongest and strongest.get("percent", 0) >= 100:
        insights.append({"kind": "mastery", "message": f"{strongest['language']} fully mastered. Badge unlocked territory."})

    weekly_goal = max(3, level * 2)
    return {
        "generated_at": payload.get("generated_at"),
        "weekly_lesson_goal": weekly_goal,
        "insights": insights,
        "focus_language": weakest["language"] if weakest else None,
    }


class Default(WorkerEntrypoint):
    async def fetch(self, request):
        request = Request(request)
        if request.method == "GET":
            return Response('{"status":"ok","service":"code-edu-analytics-worker"}', headers={"Content-Type": "application/json"})
        try:
            payload = await request.json()
            result = build_insights(payload)
            return Response(json.dumps(result), headers={"Content-Type": "application/json"})
        except Exception as exc:
            return Response(json.dumps({"error": str(exc)}), status_code=400, headers={"Content-Type": "application/json"})
