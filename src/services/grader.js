function normalizeCode(text) {
  return String(text ?? '').replace(/\r\n/g, '\n').replace(/[ \t]+$/gm, '').trim();
}

function normalizeAnswer(text) {
  return String(text ?? '').replace(/\r\n/g, '\n').trim().replace(/\s+/g, ' ').toLowerCase();
}

export function runTests(tests, candidateText) {
  const normalized = normalizeCode(candidateText);
  return (tests || []).map(test => {
    let passed = false;
    try {
      if (test.mode === 'includes') {
        passed = normalized.includes(normalizeCode(test.value));
      } else if (test.mode === 'excludes') {
        passed = !normalized.includes(normalizeCode(test.value));
      } else if (test.mode === 'regex') {
        const re = new RegExp(test.value, test.flags || '');
        passed = re.test(normalized);
      } else if (test.mode === 'exact') {
        passed = normalizeAnswer(candidateText) === normalizeAnswer(test.value);
      }
    } catch {
      passed = false;
    }
    return { mode: test.mode, value: test.value, passed };
  });
}

export function grade(challenge, submission) {
  const { type } = challenge;
  let solution = {};
  let tests = [];
  try {
    solution = JSON.parse(challenge.solution_json || '{}');
    tests = JSON.parse(challenge.tests_json || '[]');
  } catch {}

  if (type === 'mcq') {
    if (typeof submission.answer !== 'string' || !/^\d+$/.test(submission.answer.trim()) || !Number.isInteger(solution.answer)) return { passed: false, results: [] };
    const chosen = Number(submission.answer);
    return { passed: Number.isInteger(chosen) && chosen === Number(solution.answer), results: [] };
  }

  if (type === 'output') {
    if (solution.answer === undefined || submission.answer === undefined) return { passed: false, results: [] };
    const passed = normalizeAnswer(submission.answer) === normalizeAnswer(solution.answer);
    return { passed, results: [] };
  }

  if (type === 'order') {
    const submitted = Array.isArray(submission.order) ? submission.order.map(Number) : null;
    const expected = solution.order;
    const passed =
      Array.isArray(expected) &&
      Array.isArray(submitted) &&
      submitted.length === expected.length &&
      expected.every((v, i) => submitted[i] === v);
    return { passed, results: [] };
  }

  const results = runTests(tests, submission.code);
  const passed = results.length > 0 && results.every(r => r.passed);
  return { passed, results };
}

export function shuffledIndices(n) {
  const indices = [...Array(n).keys()];
  for (let i = n - 1; i > 0; i--) {
    const j = crypto.getRandomValues(new Uint32Array(1))[0] % (i + 1);
    [indices[i], indices[j]] = [indices[j], indices[i]];
  }
  return indices;
}

export function publicChallengeView(row) {
  let payload = {};
  try {
    payload = JSON.parse(row.payload_json || '{}');
  } catch {}
  const view = {
    id: row.id,
    lesson_id: row.lesson_id,
    type: row.type,
    prompt: row.prompt,
    hint_cost: row.hint_cost
  };
  if (row.type === 'mcq') {
    view.options = payload.options || [];
  } else if (row.type === 'output') {
    view.code = payload.code || '';
    view.question_hint = payload.question || '';
  } else if (row.type === 'complete' || row.type === 'fix') {
    view.starter = row.type === 'fix' ? payload.buggy : payload.starter;
  } else if (row.type === 'order') {
    view.items = payload.items || [];
    view.shuffled = shuffledIndices((payload.items || []).length);
  }
  return view;
}
