import json


def render_pdf(report: dict) -> bytes:
    lines = build_lines(report)
    objects = []
    objects.append(b"<< /Type /Catalog /Pages 2 0 R >>")
    page_ids_start = 3
    content_id = page_ids_start + len(lines)
    pages_kids = " ".join(f"{page_ids_start + i} 0 R" for i in range(len(lines)))
    objects.append(f"<< /Type /Pages /Kids [{pages_kids}] /Count {len(lines)} >>".encode())
    for index, line_blocks in enumerate(lines):
        objects.append(
            f"<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] "
            f"/Contents {content_id + index} 0 R /Resources << /Font << /F1 {3 + len(lines) * 2} 0 R >> >> >>".encode()
        )
    for index, text_ops in enumerate(lines):
        stream = "\n".join(text_ops).encode("latin-1", "replace")
        objects.append(b"<< /Length " + str(len(stream)).encode() + b" >>\nstream\n" + stream + b"\nendstream")
    objects.append(b"<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>")

    out = bytearray()
    out.extend(b"%PDF-1.4\n")
    offsets = [0]
    for obj_num, body in enumerate(objects, start=1):
        offsets.append(len(out))
        out.extend(f"{obj_num} 0 obj\n".encode())
        out.extend(body)
        out.extend(b"\nendobj\n")
    xref_pos = len(out)
    out.extend(f"xref\n0 {len(objects) + 1}\n".encode())
    out.extend(b"0000000000 65535 f \n")
    for offset in offsets[1:]:
        out.extend(f"{offset:010d} 00000 n \n".encode())
    out.extend(
        f"trailer\n<< /Size {len(objects) + 1} /Root 1 0 R >>\nstartxref\n{xref_pos}\n%%EOF\n".encode()
    )
    return bytes(out)


def build_lines(report: dict):
    pages = [[]]
    max_y = 800

    def new_page():
        pages.append([])
        return pages[-1]

    def add(page, y, size, text):
        safe = str(text).replace("\\", r"\\").replace("(", r"\(").replace(")", r"\)")
        page.append(f"BT /F1 {size} Tf 50 {y} Td ({safe}) Tj ET")

    def heading(text):
        page = pages[-1]
        if len(page) > 34:
            page = new_page()
        add(page, max_y - len(page) * 22, 18, text)

    def body(text):
        page = pages[-1]
        if len(page) > 36:
            page = new_page()
        add(page, max_y - len(page) * 20 - 10, 11, text)

    stats = report.get("stats") or {}
    heading("CodeQuest Progress Resume")
    body(f"Player: {report.get('username', 'unknown')}")
    body(f"Generated: {report.get('generated_at', '')}")
    body(f"Level {stats.get('level', 1)} with {stats.get('xp', 0)} XP (streak {report.get('streak', 0)} days)")
    body("")
    heading("Language mastery")
    for lang in report.get("languages", []):
        passed = lang.get("passed", 0)
        total = lang.get("total", 0)
        pct = round(100.0 * passed / total, 1) if total else 0
        body(f"- {lang.get('language')}: {passed}/{total} levels ({pct}%)")
    body("")
    heading("Achievements")
    achievements = report.get("achievements", [])
    if not achievements:
        body("- None yet")
    for a in achievements:
        body(f"- {a.get('name')}: {a.get('description')}")

    return pages


def handler(request):
    try:
        report = json.loads(request.body or "{}")
    except Exception:
        return {"statusCode": 400}
    pdf_bytes = render_pdf(report)
    return {
        "statusCode": 200,
        "headers": {"Content-Type": "application/pdf"},
        "body": pdf_bytes,
    }
