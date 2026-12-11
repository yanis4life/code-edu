import hashlib
import re


FEATURE_WIDTH = 16384
TOKEN_PATTERN = re.compile(r'[A-Za-z_$][\w$]*|\d+|[^\s]', re.UNICODE)


def code_features(source):
    tokens = TOKEN_PATTERN.findall(str(source or '').lower())
    width = 3 if len(tokens) >= 3 else 1
    units = [' '.join(tokens[index:index + width]) for index in range(len(tokens) - width + 1)]
    if not units:
        units = tokens
    features = set()
    for unit in units:
        digest = hashlib.blake2b(unit.encode(), digest_size=8).digest()
        features.add(int.from_bytes(digest, 'big') % FEATURE_WIDTH)
    return features


def analyze_code_similarity(sources):
    features = [code_features(source) for source in sources]
    matches = []
    for left in range(len(features)):
        for right in range(left + 1, len(features)):
            union = features[left] | features[right]
            if not union:
                continue
            score = len(features[left] & features[right]) / len(union)
            if score >= 0.6:
                matches.append({'left': left, 'right': right, 'score': score})
    matches.sort(key=lambda item: item['score'], reverse=True)
    return {'matches': matches[:30], 'accelerator': 'cpu'}
