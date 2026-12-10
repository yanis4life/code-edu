import { FOUNDATIONS } from './foundations.mjs';
import { BASE_CURRICULUM } from './curriculum-source.mjs';
import javascript from './projects/javascript.mjs';
import python from './projects/python.mjs';
import html from './projects/html.mjs';
import css from './projects/css.mjs';
import sql from './projects/sql.mjs';
import php from './projects/php.mjs';
import java from './projects/java.mjs';
import kotlin from './projects/kotlin.mjs';
import xml from './projects/xml.mjs';

export const PROJECTS = { javascript, python, html, css, sql, php, java, kotlin, xml };

function projectLessons(language, projects) {
  return projects.flatMap(raw => {
    const project = Array.isArray(raw) ? {
      title: raw[0], overview: raw[1], code: raw[2],
      steps: raw[3].map((fragment, index) => {
        const line = raw[2].split('\n').find(line => line.includes(fragment));
        if (!line) throw new Error(`${language}: missing project checkpoint ${fragment}`);
        return [`Checkpoint ${index + 1}`, line.trim(), `Restore the line containing ${fragment}. Read the surrounding control flow and explain how this line contributes to the complete program.`];
      })
    } : raw;
    return project.steps.map(([title, required, explanation], index) => {
      if (!project.code.includes(required)) throw new Error(`${language}: checkpoint absent from ${project.title}: ${required}`);
      const starter = project.code.replace(required, '');
      return {
        title: `${project.title}: ${title}`,
        theory: `${project.overview}\n\n${explanation}\n\nProject checkpoint ${index + 1} of ${project.steps.length}. Start from the provided program, restore the missing behavior, and run the complete example in the appropriate runtime. After it works, test an empty input and a rejected input where the program accepts user data. The pattern checks verify the requested implementation; they do not replace running the program.`,
        example: project.code,
        project: project.title,
        challenge: {
          type: 'complete',
          prompt: `Restore the missing implementation for ${title.toLowerCase()} in ${project.title}. Preserve the rest of the program.`,
          payload: { starter },
          solution: { reference_code: project.code },
          tests: [{ mode: 'includes', value: required }],
          hint: explanation,
          xpReward: 50, hintCost: 25
        }
      };
    });
  });
}

function practice(lesson, round) {
  const lines = lesson.example.split('\n');
  const candidates = lines.map(line => line.trim()).filter(line => line.length >= 12 && !/^(?:[{}]|[<]\/?(?:html|head|body)[>])$/.test(line) && !line.startsWith('//') && !line.startsWith('#'));
  const target = candidates[Math.min(round, candidates.length - 1)];
  if (!target) return null;
  const common = `${lesson.theory}\n\nStudy the complete example before changing it. Focus on this line: ${target}\n\nTrace what is available before this line and what later code depends on it. Keep the surrounding structure intact. Compare the repaired program with the reference, then explain the dependency in your own words.`;
  if (round === 1 && lines.length > 2 && lines.length <= 16) {
    const items = lines.filter(line => line.trim());
    return {
      title: `${lesson.title}: reconstruct the program`, theory: common + '\n\nReconstruct the original statement order, including block boundaries. Indentation and opening and closing delimiters are part of the program structure.', example: lesson.example,
      challenge: { type: 'order', prompt: `Arrange the lines to reconstruct the ${lesson.title} example.`, payload: { items }, solution: { order: items.map((_, i) => i) }, tests: [], hint: 'Follow the order of declarations, uses and block boundaries in the reference example.' }
    };
  }
  const broken = target + ' @';
  const fix = round === 2;
  return {
    title: `${lesson.title}: ${fix ? 'repair the syntax boundary' : round === 1 ? 'restore a dependent statement' : 'implement the missing statement'}`,
    theory: common + (fix ? '\n\nAn unexpected @ has been appended to one statement. Remove the invalid token while keeping the original operation. Do not remove the statement itself.' : '\n\nOne statement has been removed from the starter. Rebuild it in the same scope; moving it outside its block can change the program behavior.'),
    example: lesson.example,
    challenge: {
      type: fix ? 'fix' : 'complete',
      prompt: fix ? `Repair the extra token in the ${lesson.title} program without changing its behavior.` : `Restore the missing statement in the ${lesson.title} program.`,
      payload: fix ? { buggy: lesson.example.replace(target, broken) } : { starter: lesson.example.replace(target, '') },
      solution: { reference_code: lesson.example },
      tests: [{ mode: 'includes', value: target }, ...(fix ? [{ mode: 'excludes', value: broken }] : [])],
      hint: `Use the reference statement in its original scope: ${target}`
    }
  };
}

export const FULL_CURRICULUM = BASE_CURRICULUM.map(group => {
  const original = [...(FOUNDATIONS[group.language] || []), ...group.lessons].map(lesson => ({ ...lesson, challenge: { ...lesson.challenge, payload: { ...lesson.challenge.payload } } }));
  const seenTitles = new Map();
  for (const lesson of original) {
    const count = (seenTitles.get(lesson.title) || 0) + 1;
    seenTitles.set(lesson.title, count);
    if (count > 1) lesson.title += ': applied scope';
    if (lesson.challenge.payload.code === '???') lesson.challenge.payload.code = lesson.example;
  }
  const lessons = [...original];
  for (let round = 0; lessons.length < 350 && round < 3; round++) {
    for (const lesson of original) {
      if (lessons.length >= 350) break;
      const drill = practice(lesson, round);
      if (drill) lessons.push(drill);
    }
  }
  if (lessons.length !== 350) throw new Error(`${group.language}: not enough substantive practice material`);
  lessons.push(...projectLessons(group.language, PROJECTS[group.language]));
  if (lessons.length !== 400) throw new Error(`${group.language}: expected 400 lessons, got ${lessons.length}`);
  return { language: group.language, lessons: lessons.map((lesson, index) => ({ ...lesson, level: index + 1, difficulty: index < 40 ? 'beginner' : index < 120 ? 'easy' : index < 240 ? 'medium' : index < 350 ? 'hard' : 'expert' })) };
});
