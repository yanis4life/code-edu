import { writeFileSync } from 'node:fs';
import { FULL_CURRICULUM } from './expand-curriculum.mjs';
import { ACHIEVEMENTS } from './curriculum.mjs';

const escape = value => String(value ?? '').replace(/[ \t]+$/gm, '').replaceAll("'", "''");
const json = value => escape(JSON.stringify(value ?? {}));
const out = ["UPDATE lessons SET level_num = 1000000 + id WHERE language IN ('javascript','python','html','css','sql','php','java','kotlin','xml');"];
for (const achievement of ACHIEVEMENTS) {
  const [code, name, description, icon, xp] = achievement;
  out.push(`INSERT INTO achievements (code,name,description,icon,xp_bonus) VALUES ('${escape(code)}','${escape(name)}','${escape(description)}','${escape(icon)}',${xp}) ON CONFLICT(code) DO UPDATE SET name=excluded.name,description=excluded.description,icon=excluded.icon,xp_bonus=excluded.xp_bonus;`);
}
for (const group of FULL_CURRICULUM) {
  for (const lesson of group.lessons) {
    const c = lesson.challenge;
    const xp = c.xpReward || Math.max(10, Math.min(50, 5 + lesson.level * 2));
    out.push(`UPDATE lessons SET level_num=${lesson.level},theory='${escape(lesson.theory)}',example_code='${escape(lesson.example)}',difficulty='${lesson.difficulty}' WHERE id=(SELECT id FROM lessons WHERE language='${group.language}' AND title='${escape(lesson.title)}' ORDER BY id LIMIT 1);`);
    out.push(`INSERT INTO lessons (language,level_num,title,theory,example_code,difficulty) VALUES ('${group.language}',${lesson.level},'${escape(lesson.title)}','${escape(lesson.theory)}','${escape(lesson.example)}','${lesson.difficulty}') ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title,theory=excluded.theory,example_code=excluded.example_code,difficulty=excluded.difficulty;`);
    out.push(`INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward) VALUES ((SELECT id FROM lessons WHERE language='${group.language}' AND level_num=${lesson.level}),'${c.type}','${escape(c.prompt)}','${json(c.payload)}','${json(c.solution)}','${json(c.tests || [])}','${escape(c.hint)}',${c.hintCost || Math.round(xp / 2)},${xp}) ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type,prompt=excluded.prompt,payload_json=excluded.payload_json,solution_json=excluded.solution_json,tests_json=excluded.tests_json,hint=excluded.hint,hint_cost=excluded.hint_cost,xp_reward=excluded.xp_reward;`);
  }
}
writeFileSync(new URL('../schema/seed.sql', import.meta.url), out.join('\n') + '\n');
console.log(`Curriculum: ${FULL_CURRICULUM.map(group => `${group.language}:${group.lessons.length}`).join(' ')}. Progress-preserving seed generated.`);
