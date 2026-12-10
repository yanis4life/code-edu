import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { FULL_CURRICULUM, PROJECTS } from '../scripts/expand-curriculum.mjs';
import { grade, publicChallengeView } from '../src/services/grader.js';
import { database } from './helpers.mjs';

for (const group of FULL_CURRICULUM) {
  test(`${group.language}: 400 lessons with complete exercise contracts and 50 project checkpoints`, () => {
    assert.equal(group.lessons.length, 400);
    assert.equal(new Set(group.lessons.map(lesson => lesson.title)).size, 400);
    assert.equal(PROJECTS[group.language].length, 10);
    assert.equal(group.lessons.filter(lesson => lesson.project).length, 50);
    for (const [index, lesson] of group.lessons.entries()) {
      const label = `${group.language} ${index + 1}: ${lesson.title}`;
      assert.equal(lesson.level, index + 1, label);
      assert.ok(lesson.title.length > 3 && lesson.theory.length > 20 && lesson.example.length > 3, label);
      assert.ok(!/coming soon|lorem ipsum|TODO:|FIXME:/i.test(lesson.title + lesson.theory), label);
      const challenge = lesson.challenge;
      assert.ok(challenge.prompt && challenge.hint, label);
      if (challenge.type === 'mcq') {
        assert.ok(Array.isArray(challenge.payload.options) && challenge.payload.options.length >= 2, label);
        assert.ok(Number.isInteger(challenge.solution.answer), label);
        assert.ok(challenge.solution.answer >= 0 && challenge.solution.answer < challenge.payload.options.length, label);
      } else if (challenge.type === 'output') {
        assert.notEqual(challenge.payload.code, '???', label);
        assert.notEqual(challenge.solution.answer, undefined, label);
      } else if (challenge.type === 'order') {
        assert.ok(Array.isArray(challenge.payload.items) && challenge.payload.items.length > 1, label);
        assert.equal(challenge.payload.items.length, challenge.solution.order.length, label);
      } else {
        assert.ok(challenge.tests.length > 0, label);
        if (challenge.solution.reference_code) {
          const row = { ...challenge, solution_json: JSON.stringify(challenge.solution), tests_json: JSON.stringify(challenge.tests) };
          assert.equal(grade(row, { code: challenge.solution.reference_code }).passed, true, label);
          assert.equal(grade(row, { code: '' }).passed, false, label);
        }
      }
      const view = publicChallengeView({ id: index + 1, type: challenge.type, payload_json: JSON.stringify(challenge.payload), solution_json: JSON.stringify(challenge.solution) });
      assert.equal(view.solution, undefined, label);
      assert.equal(view.reference_code, undefined, label);
    }
  });
}

test('curriculum migration is repeatable and preserves lesson IDs, progress and submissions', () => {
  const db = database().raw;
  const seed = readFileSync(new URL('../schema/seed.sql', import.meta.url), 'utf8');
  assert.ok(!/^(?:DELETE\s+FROM|DROP\s+TABLE|INSERT OR REPLACE)/im.test(seed));
  db.exec(seed);
  assert.equal(db.prepare('SELECT COUNT(*) AS n FROM lessons').get().n, 3600);
  assert.equal(db.prepare('SELECT COUNT(*) AS n FROM challenges').get().n, 3600);
  const lesson = db.prepare("SELECT id FROM lessons WHERE language = 'javascript' AND level_num = 1").get();
  const challenge = db.prepare('SELECT id FROM challenges WHERE lesson_id = ?').get(lesson.id);
  db.exec("INSERT INTO users(id, username, email, password_hash) VALUES ('yanis4life','yanis4life','test@example.test','test-only')");
  db.prepare("INSERT INTO progress(user_id, lesson_id, passed) VALUES ('yanis4life', ?, 1)").run(lesson.id);
  db.prepare("INSERT INTO submissions(user_id, challenge_id, passed) VALUES ('yanis4life', ?, 1)").run(challenge.id);
  db.exec(seed);
  assert.equal(db.prepare("SELECT id FROM lessons WHERE language='javascript' AND level_num=1").get().id, lesson.id);
  assert.equal(db.prepare('SELECT id FROM challenges WHERE lesson_id = ?').get(lesson.id).id, challenge.id);
  assert.equal(db.prepare('SELECT passed FROM progress').get().passed, 1);
  assert.equal(db.prepare('SELECT COUNT(*) AS n FROM submissions').get().n, 1);
  assert.equal(db.prepare('PRAGMA foreign_key_check').all().length, 0);
  assert.equal(db.prepare('PRAGMA integrity_check').get().integrity_check, 'ok');
});
