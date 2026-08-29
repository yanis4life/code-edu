import { writeFileSync } from 'node:fs';
import { CURRICULUM, ACHIEVEMENTS } from './curriculum.mjs';
import { LESSONS_CSS } from './ext-css.mjs';
import { LESSONS_HTML } from './ext-html.mjs';
import { LESSONS_JS } from './ext-js.mjs';
import { LESSONS_PY } from './ext-py.mjs';
import { LESSONS_JAVA } from './ext-java.mjs';
import { LESSONS_PHP } from './ext-php.mjs';
import { LESSONS_SQL } from './ext-sql.mjs';
import { LESSONS_KT } from './ext-kt.mjs';
import { LESSONS_XML } from './ext-xml.mjs';
import { LESSONS_CSS2 } from './ext2-css.mjs';
import { LESSONS_HTML2 } from './ext2-html.mjs';
import { LESSONS_JS2A } from './ext2-js.mjs';
import { LESSONS_JS2B } from './ext2-jsb.mjs';
import { LESSONS_PY2 } from './ext2-py.mjs';
import { LESSONS_JAVA2 } from './ext2-java.mjs';
import { LESSONS_PHP2 } from './ext2-php.mjs';
import { LESSONS_SQL2 } from './ext2-sql.mjs';
import { LESSONS_KT2 } from './ext2-kt.mjs';
import { LESSONS_XML2 } from './ext2-xml.mjs';
import { LESSONS_CSS3 } from './ext3-css.mjs';
import { LESSONS_HTML3 } from './ext3-html.mjs';
import { LESSONS_JAVASCRIPT3 } from './ext3-js.mjs';
import { LESSONS_PYTHON3 } from './ext3-py.mjs';
import { LESSONS_JAVA3 } from './ext3-java.mjs';
import { LESSONS_PHP3 } from './ext3-php.mjs';
import { LESSONS_SQL3 } from './ext3-sql.mjs';
import { LESSONS_KOTLIN3 } from './ext3-kt.mjs';
import { LESSONS_XML3 } from './ext3-xml.mjs';

const norm = l => Array.isArray(l)
  ? { level:l[0], title:l[1], theory:l[2], example:l[3], challenge:l[4] }
  : l;
const byLang = Object.fromEntries(CURRICULUM.map(l => [l.language, [...l.lessons]]));
const add = (language, lessons) => {
  if (!byLang[language]) byLang[language] = [];
  byLang[language].push(...lessons.map(norm));
};
add('css', LESSONS_CSS); add('css', LESSONS_CSS2); add('css', LESSONS_CSS3);
add('html', LESSONS_HTML); add('html', LESSONS_HTML2); add('html', LESSONS_HTML3);
add('javascript', LESSONS_JS); add('javascript', LESSONS_JS2A); add('javascript', LESSONS_JS2B); add('javascript', LESSONS_JAVASCRIPT3);
add('python', LESSONS_PY); add('python', LESSONS_PY2); add('python', LESSONS_PYTHON3);
add('java', LESSONS_JAVA); add('java', LESSONS_JAVA2); add('java', LESSONS_JAVA3);
add('php', LESSONS_PHP); add('php', LESSONS_PHP2); add('php', LESSONS_PHP3);
add('sql', LESSONS_SQL); add('sql', LESSONS_SQL2); add('sql', LESSONS_SQL3);
add('kotlin', LESSONS_KT); add('kotlin', LESSONS_KT2); add('kotlin', LESSONS_KOTLIN3);
add('xml', LESSONS_XML); add('xml', LESSONS_XML2); add('xml', LESSONS_XML3);

const FULL = Object.entries(byLang)
  .map(([language, lessons]) => ({
    language,
    lessons: (() => {
      const diff = { 'mcq': 1, 'output': 2, 'order': 3, 'complete': 4, 'fix': 5 };
      const tierSize = 10;
      const byType = {};
      for (const l of lessons) {
        const d = diff[l.challenge.type] || 3;
        if (!byType[d]) byType[d] = [];
        byType[d].push(l);
      }
      for (const t of Object.keys(byType)) {
        byType[t].sort((a, b) => a.level - b.level);
      }
      const tiers = [
        [1, 1, 1, 1, 1, 2, 2, 2, 2, 2],
        [1, 1, 2, 2, 2, 2, 3, 3, 3, 3],
        [2, 2, 2, 3, 3, 3, 3, 4, 4, 4],
        [2, 3, 3, 3, 4, 4, 4, 4, 5, 5],
        [3, 3, 4, 4, 4, 5, 5, 5, 5, 5],
        [4, 4, 4, 5, 5, 5, 5, 5, 5, 5],
        [4, 5, 5, 5, 5, 5, 5, 5, 5, 5],
        [5, 5, 5, 5, 5, 5, 5, 5, 5, 5],
        [5, 5, 5, 5, 5, 5, 5, 5, 5, 5],
        [5, 5, 5, 5, 5, 5, 5, 5, 5, 5],
      ];
      const result = [];
      const used = { 1: 0, 2: 0, 3: 0, 4: 0, 5: 0 };
      for (let t = 0; t < tiers.length; t++) {
        for (const d of tiers[t]) {
          if (used[d] < (byType[d] || []).length) {
            result.push(byType[d][used[d]]);
            used[d]++;
          }
        }
      }
      for (const d of [1, 2, 3, 4, 5]) {
        while (used[d] < (byType[d] || []).length) {
          result.push(byType[d][used[d]]);
          used[d]++;
        }
      }
      result.forEach((l, i) => l.level = i + 1);
      return result;
    })()
  }));

const sql = emitSqlFrom(FULL);
writeFileSync(new URL('../schema/seed.sql', import.meta.url), sql);

const total = FULL.reduce((n, l) => n + l.lessons.length, 0);
const counts = FULL.map(f => `${f.language}:${f.lessons.length}`).join(' ');
console.log(`seed.sql written: ${FULL.length} languages, ${total} lessons total (${counts})`);

function emitSqlFrom(langs) {
  const esc = s => String(s).replace(/'/g, "''");
  const j = o => esc(JSON.stringify(o));
  const out = ['DELETE FROM challenges;', 'DELETE FROM lessons;'];
  for (const a of ACHIEVEMENTS) {
    out.push(`INSERT OR IGNORE INTO achievements (code,name,description,icon,xp_bonus) VALUES ('${esc(a[0])}','${esc(a[1])}','${esc(a[2])}','${esc(a[3])}',${a[4]});`);
  }
  for (const lang of langs) {
    for (const l of lang.lessons) {
      out.push(`INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('${lang.language}',${l.level},'${esc(l.title)}','${esc(l.theory)}','${esc(l.example)}');`);
      const c = l.challenge;
      const xp = Math.max(10, Math.min(50, 5 + l.level * 2));
      const hint = Math.round(xp * 0.5);
      out.push(`INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward) VALUES ((SELECT id FROM lessons WHERE language='${lang.language}' AND level_num=${l.level}),'${c.type}','${esc(c.prompt)}','${j(c.payload)}','${j(c.solution)}','${j(c.tests)}','${esc(c.hint)}',${hint},${xp});`);
    }
  }
  return out.join('\n') + '\n';
}