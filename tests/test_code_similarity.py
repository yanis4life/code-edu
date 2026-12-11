import unittest

from code_similarity import analyze_code_similarity


class CodeSimilarityTest(unittest.TestCase):
    def test_reports_repeated_source_without_returning_code(self):
        original = 'function total(items) { const sum = items.reduce((value, item) => value + item, 0); return sum; }'
        copied = 'function total(items) { const sum = items.reduce((value, item) => value + item, 0); return sum; }'
        unrelated = 'class Planet { constructor(name) { this.name = name; } rotate(hours) { return hours / 24; } }'
        result = analyze_code_similarity([original, copied, unrelated])
        self.assertEqual(result['accelerator'], 'cpu')
        self.assertEqual(len(result['matches']), 1)
        self.assertEqual(result['matches'][0]['left'], 0)
        self.assertEqual(result['matches'][0]['right'], 1)
        self.assertGreaterEqual(result['matches'][0]['score'], 0.6)
        self.assertNotIn('source', result)


if __name__ == '__main__':
    unittest.main()
