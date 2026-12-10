import asyncio
import importlib.util
import json
from pathlib import Path
import struct
import sys
import types
import unittest

ROOT = Path(__file__).resolve().parents[1]
workers = types.ModuleType('workers')
class TestResponse:
    def __init__(self, body=None, status=200, headers=None):
        self.body = body
        self.status = status
        self.headers = headers

workers.Response = TestResponse
workers.WorkerEntrypoint = object
workers.Request = lambda request: request
sys.modules.setdefault('workers', workers)
js = types.ModuleType('js')
class TestArray:
    @staticmethod
    def new(buffer):
        return types.SimpleNamespace(to_py=lambda: list(buffer))

js.Uint8Array = TestArray
sys.modules.setdefault('js', js)

def load(name, path):
    spec = importlib.util.spec_from_file_location(name, ROOT / path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module

image = load('image_worker_test', 'services/image-worker/src/entry.py')
renderer = load('pdf_renderer_test', 'services/pdf-worker/src/renderer.py')
analysis = load('analysis_worker_test', 'services/code-analysis-worker/src/entry.py')

class ServiceTests(unittest.TestCase):
    def test_image_http_entrypoint_accepts_bytes_and_uses_supported_response_status(self):
        class Request:
            method = 'POST'
            def __init__(self, body):
                self.body = body
            async def buffer(self):
                return self.body
        valid = b'\x89PNG\r\n\x1a\n' + struct.pack('>I', 13) + b'IHDR' + struct.pack('>II', 100, 80) + b'\0' * 16
        for body, status in [(valid, 200), (b'invalid', 400), (b'', 400)]:
            response = asyncio.run(image.Default().fetch(Request(body)))
            self.assertEqual(response.status, status)
            self.assertIn('application/json', response.headers['Content-Type'])

    def test_truncated_images_are_rejected(self):
        for data in [b'', b'\x89PNG\r\n\x1a\n', b'RIFF' + b'\0' * 40, b'\xff\xd8' + b'\0' * 40]:
            with self.subTest(data_length=len(data)):
                self.assertFalse(image.inspect(data)['valid'])

    def test_png_dimensions(self):
        def png(width, height):
            return b'\x89PNG\r\n\x1a\n' + struct.pack('>I', 13) + b'IHDR' + struct.pack('>II', width, height) + b'\0' * 16
        self.assertTrue(image.inspect(png(100, 80))['valid'])
        self.assertFalse(image.inspect(png(0, 80))['valid'])
        self.assertFalse(image.inspect(png(9000, 80))['valid'])

    def test_webp_requires_a_supported_header(self):
        invalid = b'RIFF' + b'\0' * 4 + b'NOTP' + b'VP8X' + b'\0' * 20
        self.assertFalse(image.inspect(invalid)['valid'])
        valid = b'RIFF' + b'\0' * 4 + b'WEBPVP8X' + b'\0' * 20
        self.assertTrue(image.inspect(valid)['valid'])

    def test_jpeg_bad_segment_does_not_loop(self):
        self.assertFalse(image.inspect(b'\xff\xd8\xff\xe0\x00\x00' + b'\0' * 50)['valid'])

    def test_pdf_cross_references_and_page_tree(self):
        report = {'username': 'Ada (test)', 'stats': {'xp': 100, 'level': 2}, 'languages': [], 'achievements': []}
        data = renderer.render_pdf(report)
        self.assertTrue(data.startswith(b'%PDF-1.4'))
        self.assertTrue(data.endswith(b'%%EOF\n'))
        self.assertIn(b'/Kids [3 0 R]', data)
        self.assertIn(b'/F1 5 0 R', data)
        self.assertIn(b'3 0 obj\n<< /Type /Page ', data)
        self.assertIn(b'5 0 obj\n<< /Type /Font', data)
        xref = int(data.split(b'startxref\n')[1].splitlines()[0])
        self.assertTrue(data[xref:].startswith(b'xref\n'))

    def test_scanner_finds_dangerous_operations(self):
        result = analysis.scan('eval(input); subprocess.run(command); DROP TABLE users;')
        self.assertEqual(result['verdict'], 'blocked')
        self.assertGreaterEqual(result['risk_score'], 80)
        self.assertEqual(analysis.scan('const total = 2 + 3;')['verdict'], 'clean')

if __name__ == '__main__':
    unittest.main(verbosity=2)
