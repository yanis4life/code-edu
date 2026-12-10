import { PROJECTS } from './expand-curriculum.mjs';
console.log(JSON.stringify(Object.fromEntries(Object.entries(PROJECTS).map(([language, projects]) => [language, projects.map(project => Array.isArray(project) ? { title: project[0], code: project[2] } : { title: project.title, code: project.code })]))));
