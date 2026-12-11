import os
import secrets
import threading
from pathlib import Path

import gradio as gr
import spaces
import torch
import uvicorn
from fastapi import FastAPI
from gradio_client import Client
from starlette.middleware.wsgi import WSGIMiddleware

from app import make_app
from code_similarity import FEATURE_WIDTH, code_features


PORT = int(os.environ.get('PORT', '7860'))
STORAGE_ROOT = Path(os.environ.get('CODEEDU_STORAGE_PATH', '/data')).expanduser().resolve()
STORAGE_ROOT.mkdir(parents=True, exist_ok=True)
DATABASE_PATH = os.environ.get('CODEEDU_DATABASE', str(STORAGE_ROOT / 'codeedu.sqlite3'))
UPLOAD_PATH = os.environ.get('CODEEDU_UPLOAD_DIR', str(STORAGE_ROOT / 'uploads'))
GPU_USERNAME = 'codeedu-internal'
GPU_PASSWORD = os.environ.get('CODEEDU_GPU_PASSWORD') or secrets.token_urlsafe(36)
GPU_CLIENT_URL = 'http://127.0.0.1:{}/gpu'.format(PORT)
GPU_CLIENT = None
GPU_CLIENT_LOCK = threading.Lock()


@spaces.GPU(duration=30)
def compare_on_gpu(sources):
    signatures = [code_features(source) for source in sources]
    device = torch.device('cuda' if torch.cuda.is_available() else 'cpu')
    matrix = torch.zeros((len(signatures), FEATURE_WIDTH), dtype=torch.float32, device=device)
    for row, signature in enumerate(signatures):
        if signature:
            columns = torch.tensor(tuple(signature), dtype=torch.long, device=device)
            matrix[row, columns] = 1
    intersections = matrix @ matrix.T
    counts = matrix.sum(dim=1)
    unions = counts[:, None] + counts[None, :] - intersections
    scores = torch.where(unions > 0, intersections / unions.clamp_min(1), 0).to('cpu').tolist()
    matches = []
    for left in range(len(signatures)):
        for right in range(left + 1, len(signatures)):
            score = scores[left][right]
            if score >= 0.6:
                matches.append({'left': left, 'right': right, 'score': score})
    matches.sort(key=lambda item: item['score'], reverse=True)
    return {'matches': matches[:30], 'accelerator': device.type}


gpu_demo = gr.Interface(
    fn=compare_on_gpu,
    inputs=gr.JSON(label='Successful CodeEdu submissions'),
    outputs=gr.JSON(label='Similar submission pairs'),
    title='CodeEdu submission analysis',
    description='Internal GPU service for the CodeEdu administrator similarity report.',
    api_name='compare'
)


def call_gpu_similarity(sources):
    global GPU_CLIENT
    try:
        if GPU_CLIENT is None:
            with GPU_CLIENT_LOCK:
                if GPU_CLIENT is None:
                    GPU_CLIENT = Client(GPU_CLIENT_URL, auth=(GPU_USERNAME, GPU_PASSWORD), verbose=False)
        result = GPU_CLIENT.predict(sources, api_name='/compare')
    except Exception as error:
        raise RuntimeError('GPU service request failed') from error
    if not isinstance(result, dict) or not isinstance(result.get('matches'), list):
        raise RuntimeError('GPU service returned an invalid result')
    return result


codeedu_app = make_app({
    'DATABASE': DATABASE_PATH,
    'UPLOAD_DIR': UPLOAD_PATH,
    'CODE_SIMILARITY_ANALYZER': call_gpu_similarity
})

asgi_app = FastAPI()
asgi_app = gr.mount_gradio_app(asgi_app, gpu_demo, path='/gpu', auth=(GPU_USERNAME, GPU_PASSWORD))
asgi_app.mount('/', WSGIMiddleware(codeedu_app))


if __name__ == '__main__':
    uvicorn.run(asgi_app, host='0.0.0.0', port=PORT, proxy_headers=True)
