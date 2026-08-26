INSERT OR IGNORE INTO achievements (code,name,description,icon,xp_bonus) VALUES ('FIRST_CODE','First Code','Pass your very first challenge','code',50);
INSERT OR IGNORE INTO achievements (code,name,description,icon,xp_bonus) VALUES ('CHALLENGER_10','Challenge Cadence','Pass 10 challenges','target',100);
INSERT OR IGNORE INTO achievements (code,name,description,icon,xp_bonus) VALUES ('POLYGLOT','Polyglot','Reach mid mastery in three different languages','globe',200);
INSERT OR IGNORE INTO achievements (code,name,description,icon,xp_bonus) VALUES ('LANGUAGE_MASTER','Language Master','Complete every level of one language','crown',300);
INSERT OR IGNORE INTO achievements (code,name,description,icon,xp_bonus) VALUES ('STREAK_7','Week Warrior','Maintain a 7 day streak','flame',150);
INSERT OR IGNORE INTO achievements (code,name,description,icon,xp_bonus) VALUES ('SOCIAL_5','Social Butterfly','Have 5 accepted friendships','users',100);
INSERT OR IGNORE INTO achievements (code,name,description,icon,xp_bonus) VALUES ('DUEL_WIN_1','Duelist','Win your first timed duel','swords',120);
INSERT OR IGNORE INTO achievements (code,name,description,icon,xp_bonus) VALUES ('SNIPPET_5','Curator','Publish 5 public snippets','bookmark',120);
INSERT OR IGNORE INTO achievements (code,name,description,icon,xp_bonus) VALUES ('CONTEST_TOP3','Podium','Finish top 3 in a weekly contest','medal',250);
INSERT OR IGNORE INTO achievements (code,name,description,icon,xp_bonus) VALUES ('LEVEL_10','Rising Star','Reach platform level 10','star',200);
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',1,'Selectors and Rules','A CSS rule pairs a selector with a declaration block. Element selectors target tags, classes target anything with the matching class attribute, and ids target one unique element. Declarations are property and value pairs separated by semicolons.','p {
  color: #333333;
}

.card {
  border-radius: 8px;
  padding: 16px;
}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=1),'mcq','Which selector targets every paragraph element?','{"options":["#p",".p","p","*"]}','{"answer":2}','[]','Element selectors are bare tag names.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',2,'Colors and Units','Colors can be written as names, hex values, rgb() or hsl(). HSL makes lightness adjustments easy. Units include px for fixed pixels, percent relative to the parent, em relative to the current font size and rem relative to the root font size. Prefer rem for typography.','hsl(210, 80%, 45%)
rgb(20, 120, 220)

body {
  font-size: 1rem;
}
h2 {
  font-size: 1.75rem;
}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=2),'output','Which functional notation sets a color by hue, saturation and lightness?','{"code":"background: ???"}','{"answer":"hsl(210, 80%, 45%)"}','[]','Three comma separated values inside a function named after the initials.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',3,'The Box Model','Every element is a box made of content, padding, border and margin. Padding is inside space, margin is outside space. By default width only covers content. Setting box-sizing: border-box makes width include padding and border so layout math becomes predictable.','* {
  box-sizing: border-box;
}

.box {
  width: 300px;
  padding: 20px;
  border: 4px solid #2563eb;
}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=3),'fix','This box should be exactly 300px wide including its padding. Add the missing declaration.','{"buggy":".box {\n  width: 300px;\n  padding: 20px;\n}"}','{}','[{"mode":"regex","value":"box-sizing\\s*:\\s*border-box"}]','One property changes how width counts padding.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',4,'Typography','Control reading comfort with font-family stacks ending in a generic family, line-height around 1.5 for paragraphs and letter-spacing for headings. Font-weight selects boldness. Text-align, text-transform and text-decoration handle alignment, casing and underlines.','body {
  font-family: system-ui, sans-serif;
  line-height: 1.5;
}

.page-title {
  font-weight: 700;
  text-transform: uppercase;
}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=4),'complete','Give the body line-height 1.5 and make the title uppercase.','{"starter":"body {\n  font-family: system-ui, sans-serif;\n  ___\n}\n\n.page-title {\n  ___\n}"}','{}','[{"mode":"regex","value":"line-height\\s*:\\s*1\\.5"},{"mode":"regex","value":"text-transform\\s*:\\s*uppercase"}]','Properties are line-height and text-transform.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',5,'Flexbox Layout','display: flex turns an element into a flex container laying children in a row. justify-content positions along the main axis, align-items along the cross axis and gap adds fixed spacing between items. flex-direction: column switches the axes so the same properties stack elements vertically.','nav.menu {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 16px;
}

.column {
  display: flex;
  flex-direction: column;
}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=5),'order','Arrange a horizontal toolbar that spreads its items apart.','{"items":["nav.menu {","  display: flex;","  justify-content: space-between;","  gap: 16px;","}"]}','{"order":[0,1,2,3,4]}','[]','Selector opens, display comes first among declarations.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',6,'Grid Layout','Grid excels at two dimensional layouts. Define tracks with grid-template-columns using repeat() and flexible fr units, then place items automatically or explicitly. A classic page shell is a sidebar plus main area built with two columns.','.layout {
  display: grid;
  grid-template-columns: 240px 1fr;
  gap: 24px;
}

.gallery {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=6),'mcq','Which unit lets a grid track grow relative to free space?','{"options":["px","em","fr","vh"]}','{"answer":2}','[]','It stands for fraction.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',7,'Positioning','Relative keeps flow space and creates a positioning context for children. Absolute removes the element from flow and pins it to the nearest positioned ancestor. Fixed pins to the viewport, sticky toggles between relative and fixed while scrolling, and z-index orders overlapping elements.','.parent {
  position: relative;
}

.tag {
  position: absolute;
  top: 8px;
  right: 8px;
}

.topbar {
  position: sticky;
  top: 0;
}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=7),'output','Which position value keeps an element visible pinned to the viewport while scrolling?','{"code":"position: ???"}','{"answer":"fixed"}','[]','Sticky sticks within its parent, this one ignores scrolling entirely.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',8,'Transitions and Animations','transition animates property changes when a state changes like hover. @keyframes defines a named timeline that animation applies with duration and optional infinite looping. Animate transform and opacity for smooth performance since they skip layout recalculation.','button.cta {
  transition: transform 150ms ease;
}
button.cta:hover {
  transform: scale(1.05);
}

@keyframes pulse {
  0% { opacity: 1; }
  50% { opacity: 0.4; }
}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=8),'complete','Make buttons grow slightly on hover with a transform.','{"starter":"button.cta {\n  transition: transform 150ms ease;\n}\nbutton.cta:hover {\n  ___\n}"}','{}','[{"mode":"regex","value":"transform\\s*:\\s*(scale|translate|rotate)"}]','transform: scale(1.05) works well.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',9,'Responsive Design','Media queries apply styles conditionally based on viewport width. Build mobile first with base styles for small screens then enhance upward with min-width queries. Flexible units like percent, fr and clamp() adapt fluidly between breakpoints.','.cards {
  display: grid;
  grid-template-columns: 1fr;
}

@media (min-width: 720px) {
  .cards {
    grid-template-columns: repeat(3, 1fr);
  }
}

h1 {
  font-size: clamp(1.5rem, 4vw, 2.5rem);
}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=9),'fix','The gallery should gain three columns on wide screens but never does. Fix the media query.','{"buggy":"@media (max-width: 720px) {\n  .cards {\n    grid-template-columns: repeat(3, 1fr);\n  }\n}"}','{}','[{"mode":"regex","value":"min-width\\s*:\\s*720px"}]','Mobile first means enhancing upward.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',10,'Variables and Clean CSS','Custom properties declared on :root cascade everywhere and can be redefined per theme, enabling dark mode with one attribute swap. Combine them with consistent naming and small focused selectors to keep stylesheets maintainable.',':root {
  --bg: #ffffff;
  --text: #111111;
}

[data-theme="dark"] {
  --bg: #0b1020;
  --text: #e6e8ee;
}

body {
  background: var(--bg);
  color: var(--text);
}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=10),'mcq','How do you read a custom property named --brand inside a rule?','{"options":["var(--brand)","$brand","@brand","#brand"]}','{"answer":0}','[]','A function wraps it.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',11,'Attribute Selectors','Attributes can be selected directly: [disabled] matches presence, [type="email"] exact value, [href^="https"] prefix, [src$=".svg"] suffix and [data-role*="slide"] substring.','a[href^="https"] {\n  color: #2563eb;\n}\ninput[disabled] {\n  opacity: .5;\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=11),'mcq','Which selector matches links whose href ends with .pdf?','{"options":["a[href$=\".pdf\"]","a[href^=\".pdf\"]","a[href*=\"pdf\"]","a.pdf"]}','{"answer":0}','[]','Dollar sign means ends with.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',12,'Combinators','Space selects descendants, > direct children, + the next sibling and ~ any later siblings. Precise combinators keep styles resilient when markup shifts.','ul > li + li {\n  border-top: 1px solid #ddd;\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=12),'output','Which single character combinator selects only direct children?','{"code":"div ??? p {}"}','{"answer":">"}','[]','Greater than sign.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',13,'Interaction Pseudo-classes',':hover reacts to pointer, :focus to keyboard focus, :active during press and :focus-visible limits rings to keyboard users for cleaner design without losing accessibility.','button:focus-visible {\n  outline: 3px solid currentColor;\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=13),'complete','Show an outline only for keyboard focus.','{"starter":"button___ {\\n  outline: 3px solid currentColor;\\n}"}','{}','[{"mode":"includes","value":":focus-visible"}]','A pseudo-class designed for keyboard input.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',14,'Structural Pseudo-classes',':nth-child() positions by formula: numbers, odd/even or an+b like 3n+1. Ideal for zebra tables and grids without touching markup.','tr:nth-child(even) {\n  background: #f4f6fb;\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=14),'fix','Stripe should hit every second row. Fix the formula to target even rows.','{"buggy":"tr:nth-child(2n+1) {\\n  background: red;\\n}"}','{}','[{"mode":"regex","value":"nth-child\\s*\\(\\s*(even|2n)\\s*\\)"}]','Even equals 2n.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',15,'Pseudo-elements','::before and ::after insert generated boxes needing the content property, ::placeholder styles hints and ::selection colors highlighted text.','tag::after {\n  content: "new";\n  font-size: 10px;\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=15),'complete','Append generated text after external links.','{"starter":"a.ext::___ {\\n  ___: \"(external)\";\\n}"}','{}','[{"mode":"includes","value":"content"}]','Two colons then the required property.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',16,'Specificity and Cascade','Conflicts resolve by specificity: inline beats id, id beats class, class beats element; equal weights fall to source order. !important wins over everything so keep it rare.','h1 { color: gray; }\n.page h1 { color: blue; }')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=16),'order','Order from weakest to strongest specificity.','{"items":["p",".intro","#top p","inline style attribute"]}','{"order":[0,1,2,3]}','[]','Element, class, id compound, inline.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',17,'Inheritance Control','color and font inherit automatically while box properties do not. The keywords inherit, initial and unset pin values predictably anywhere in the tree.','a { color: inherit; }\n.reset { all: unset; }')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=17),'mcq','Which keyword resets to the specification default ignoring inheritance?','{"options":["inherit","initial","unset","auto"]}','{"answer":1}','[]','Think spec default.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',18,'Viewport Units','vw and vh track viewport width/height while dvh adapts as mobile browser chrome hides and svh uses the smallest viewport, enabling stable full screen heroes.','hero {\n  min-height: 100svh;\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=18),'fix','Mobile heroes leave a gap under browser chrome. Use the dynamic viewport unit.','{"buggy":".hero {\\n  min-height: 100vh;\\n}"}','{}','[{"mode":"regex","value":"100(dvh|svh|lvh)"}]','Dynamic starts with d.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',19,'Backgrounds and Gradients','background-image accepts gradients like linear-gradient(angle or side, stops...) and radial-gradient radiating from a point, both supporting transparent stops for fades.','banner {\n  background-image:\n    linear-gradient(to right, #2563eb, transparent);\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=19),'complete','Fade brand blue into transparent toward the right.','{"starter":"banner {\\n  background-image: linear-gradient(___, #2563eb, transparent);\\n}"}','{}','[{"mode":"regex","value":"(to right|90deg)"}]','A direction keyword or degree value.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',20,'Shadows and Outlines','box-shadow takes x y blur spread color with optional inset and layered commas. outline paints outside layout which makes it ideal for focus indicators.','card {\n  box-shadow: 0 8px 24px rgba(0,0,0,.12);\n}\ninput:focus {\n  outline: 2px solid #2563eb;\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=20),'mcq','Which does NOT consume layout space?','{"options":["border","outline","margin","padding"]}','{"answer":1}','[]','It draws outside the box.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',21,'Overflow and Clipping','overflow values visible hidden scroll auto control escapees. Pair nowrap plus hidden plus text-overflow ellipsis for clean single line truncation.','clip.line {\n  white-space: nowrap;\n  overflow: hidden;\n  text-overflow: ellipsis;\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=21),'complete','Complete single-line ellipsis truncation.','{"starter":".line {\\n  white-space: nowrap;\\n  ___: hidden;\\n  text-overflow: ellipsis;\\n}"}','{}','[{"mode":"includes","value":"overflow"}]','Which property clips?',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',22,'Filters','filter applies GPU effects such as blur(brightness(grayscale()) to any element including images and video, great for dimming backgrounds behind modals.','img.dim { filter: brightness(.6); }\npopup.backdrop { backdrop-filter: blur(4px); }')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=22),'output','Which function blurs what sits behind a translucent overlay?','{"code":"backdrop-filter: ???(4px)"}','{"answer":"blur"}','[]','Same name as the classic fuzzy effect.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',23,'Blend Modes','mix-blend-mode blends an element with its backdrop using painter modes like multiply screen overlay while background-blend-mode mixes stacked backgrounds.','badge {\n  mix-blend-mode: multiply;\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=23),'mcq','Which blend mode darkens like stacking ink?','{"options":["screen","multiply","overlay","lighten"]}','{"answer":1}','[]','Opposite of screen.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',24,'Transforms 2D','transform moves scales rotates or skews elements without triggering layout making animations cheap. Functions compose left to right inside one declaration.','tile:hover {\n  transform: translate(4px, -4px) scale(1.05) rotate(2deg);\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=24),'complete','Slide a card up 4px and grow it 5 percent on hover.','{"starter":"card:hover {\\n  transform: translateY(___) scale(1.05);\\n}"}','{}','[{"mode":"regex","value":"translateY\\\\\\s*\\\\\\(\\\\\\s*-?4px"}]','Negative Y moves upward.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',25,'Transforms 3D','perspective gives depth, rotateY spins around the vertical axis and transform-style preserve-3d keeps children in the same 3d space enabling card flips.','flip {\n  perspective: 800px;\n}\n.flip-inner {\n  transition: transform .5s;\n  transform-style: preserve-3d;\n}\n.flipped {\n  transform: rotateY(180deg);\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=25),'output','Which property value keeps children sharing one 3D space?','{"code":"transform-style: ???"}','{"answer":"preserve-3d"}','[]','Preserve something.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',26,'calc()','calc() mixes units in math: percentages minus fixed widths or rem plus pixels. Spaces around operators are required.','sidebar {\n  width: calc(100% - 240px);\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=26),'fix','This math is invalid CSS syntax. Fix spacing.','{"buggy":".main {\\n  width: calc(100%-240px);\\n}"}','{}','[{"mode":"regex","value":"100%\\\\\\s*-\\\\\\s*240px"}]','Operators need breathing room.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',27,'min max clamp','min() caps growth, max() sets floors and clamp(min, preferred, max) binds fluid values between safe bounds, perfect for fluid type.','h1 {\n  font-size: clamp(1.5rem, 4vw, 3rem);\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=27),'output','In clamp(1rem, 3vw, 2rem), which value wins on a huge screen?','{"code":"font-size: clamp(1rem, 3vw, 2rem)"}','{"answer":"2rem"}','[]','The upper bound.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',28,'Container Queries','Container queries style children based on a parent container width rather than the viewport, unlocking truly reusable components. Declare containers with container-type.','card-wrap {\n  container-type: inline-size;\n}\n@container (min-width: 400px) {\n  .card { display: flex; }\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=28),'mcq','Which at-rule queries a parent component instead of the viewport?','{"options":["@media","@container","@supports","@scope"]}','{"answer":1}','[]','It names its subject directly.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',29,'The :has() Selector',':has() selects parents by their contents finally enabling parent styling like form rows containing errors or grids that react to missing images.','form-row:has(input:invalid) {\n  border-color: red;\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=29),'complete','Highlight any figure that contains an image.','{"starter":"figure:___(img) {\\n  outline: 2px solid blue;\\n}"}','{}','[{"mode":"includes","value":":has("}]','The relational pseudo-class.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',30,'Logical Properties','Logical properties map to writing direction: margin-inline padding-block inset-inline start/end replace physical left/right so layouts survive RTL languages.','menu {\n  padding-inline: 16px;\n  margin-block-end: 8px;\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=30),'mcq','Which logical property replaces margin-left AND margin-right at once?','{"options":["margin-inline","margin-block","inset-x","padding-inline-start"]}','{"answer":0}','[]','Inline axis spans horizontal in LTR.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',31,'Writing Modes','writing-mode vertical-rl stacks text top to bottom right to left for East Asian typography and sideways labels while direction and text-orientation refine flow.','side-label {\n  writing-mode: vertical-rl;\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=31),'fix','Vertical label renders bottom-to-top but design wants top-to-bottom first. Fix the mode.','{"buggy":".label {\\n  writing-mode: vertical-lr;\\n}"}','{}','[{"mode":"includes","value":"vertical-rl"}]','Lines stack right to left in the classic mode.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',32,'aspect-ratio','aspect-ratio reserves shape from width alone preventing layout shift for media embeds like 16:9 video frames before load.','video-frame {\n  aspect-ratio: 16 / 9;\n  width: 100%;\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=32),'complete','Reserve a square avatar box.','{"starter":".avatar-box {\\n  width: 96px;\\n  ___: 1 / 1;\\n}"}','{}','[{"mode":"includes","value":"aspect-ratio"}]','New media property for shapes.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',33,'object-fit','object-fit controls how replaced content fills its box: cover crops to fill, contain letterboxes and position tunes focal point via object-position.','thumb img {\n  width: 100%;\n  height: 100%;\n  object-fit: cover;\n  object-position: center 20%;\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=33),'output','Which value crops the image edge-to-edge filling the box?','{"code":"object-fit: ???"}','{"answer":"cover"}','[]','Instagram style fill.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',34,'List Styling','list-style removes bullets while ::marker customizes them including colors and emoji-free glyphs, and counters number nested structures programmatically.','nav ul {\n  list-style: none;\n}\nli::marker {\n  color: #2563eb;\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=34),'fix','Bullets still show. Remove list markers properly.','{"buggy":".menu li {\\n  bullet: none;\\n}"}','{}','[{"mode":"regex","value":"list-style(-type)?\\\\\\s*:\\\\\\s*none"}]','The real shorthand starts with list-style.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',35,'Table Styling','border-collapse merges cell borders, caption-side positions titles and nth-child stripes rows. Fixed layout speeds wide table rendering.','table.data {\n  border-collapse: collapse;\n}\ntable.data tr:nth-child(odd) {\n  background: var(--bg-hover);\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=35),'mcq','Which property merges adjacent cell borders into one?','{"options":["border-merge","border-collapse","cell-spacing","border-radius"]}','{"answer":1}','[]','Collapse versus separate.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',36,'Form Styling','appearance strips native chrome, accent-color themes checkboxes radios and progress in one line, :focus-within lights whole fields when children gain focus.','input[type="checkbox"] {\n  accent-color: var(--brand);\n}\n.field:focus-within {\n  border-color: var(--brand);\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=36),'complete','Theme every checkbox and radio with the brand variable.','{"starter":"input[type=\"checkbox\"], input[type=\"radio\"] {\\n  ___: var(--brand);\\n}"}','{}','[{"mode":"includes","value":"accent-color"}]','One modern property themes native widgets.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',37,'Scroll Behavior and Snap','scroll-behavior smooth animates anchor jumps, scroll-snap-type plus snap-align create swipeable carousels natively without JavaScript libraries.','gallery {\n  overflow-x: auto;\n  scroll-snap-type: x mandatory;\n}\n.gallery img {\n  scroll-snap-align: center;\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=37),'complete','Enable smooth anchor scrolling page wide.','{"starter":"html {\\n  scroll-behavior: ___;\\n}"}','{}','[{"mode":"includes","value":"smooth"}]','Not auto.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',38,'Animation Performance','Animate transform and opacity only since they skip layout and paint. will-change hints promotion but overuse wastes memory, so apply just before complex animation.','modal {\n  will-change: transform, opacity;\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=38),'mcq','Animating which pair avoids layout thrash?','{"options":["width height","top left","transform opacity","margin padding"]}','{"answer":2}','[]','GPU friendly duo.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',39,'prefers-reduced-motion','Honor user motion settings by wrapping decorative animation in no-preference queries and offering calm alternatives, an essential accessibility practice.','@media (prefers-reduced-motion: reduce) {\n  * { animation-duration: .01ms !important; }\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=39),'complete','Disable big animations for reduced motion users.','{"starter":"@media (___: reduce) {\\n  * { animation: none; }\\n}"}','{}','[{"mode":"includes","value":"prefers-reduced-motion"}]','A media feature about motion.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',40,'Automatic Dark Mode','Combine prefers-color-scheme media queries with custom properties so components retheme themselves without duplicating rules.',':root { --bg: white; --text: black; }\n@media (prefers-color-scheme: dark) {\n  :root { --bg: #111; --text: #eee; }\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=40),'output','Which media feature detects OS dark theme?','{"code":"@media (___: dark) {}"}','{"answer":"prefers-color-scheme"}','[]','Three hyphenated words starting prefers.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',41,'Print Styles','Print media queries strip navigation, expand links with after content showing hrefs and force light backgrounds saving ink for professional documents.','@media print {\n  nav, aside { display: none; }\n  a::after { content: " (" attr(href) ")"; }\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=41),'mcq','Which function injects attribute values inside content?','{"options":["attr()","var()","url()","counter()"]}','{"answer":0}','[]','Short for attribute.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',42,'Cascade Layers','@layer declares ordered layers where earlier layers lose conflicts regardless of specificity, taming third party css versus app css battles.','@layer reset, vendor, app;\n@layer app {\n  .btn { color: blue; }\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=42),'order','Order layers from lowest to highest priority.','{"items":["reset","vendor","app"]}','{"order":[0,1,2]}','[]','Foundation first, product last.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',43,'Feature Queries','@supports guards modern properties behind capability checks letting you ship progressive enhancement safely for older browsers.','@supports (backdrop-filter: blur(4px)) {\n  header { backdrop-filter: blur(4px); }\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=43),'complete','Apply grid only when the browser understands it.','{"starter":"___ (display: grid) {\\n  .layout { display: grid; }\\n}"}','{}','[{"mode":"includes","value":"@supports"}]','An at-rule about support.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',44,'Counters and Content','CSS counters number chapters programmatically: counter-reset on parent, counter-increment per item and counter() inside content for generated numbering.','body { counter-reset: chapter; }\nh2 { counter-increment: chapter; }\nh2::before { content: counter(chapter) ". "; }')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=44),'complete','Show the chapter counter before headings.','{"starter":"h2::before {\\n  content: ___(chapter) \". \";\\n}"}','{}','[{"mode":"includes","value":"counter("}]','A function named after what it prints.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',45,'Clip Paths','clip-path crops elements into circles polygons or paths enabling diagonal sections avatars masks and reveal effects without image editing.','avatar {\n  clip-path: circle(48% at 50% 50%);\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=45),'output','Which basic shape turns any box into a perfect circle?','{"code":"clip-path: ???(50%)"}','{"answer":"circle"}','[]','Roundest shape.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',46,'Masks','mask-image with gradients hides parts selectively with alpha instead of color creating fade-out edges and image reveals that respect transparency.','fade-edge {\n  mask-image: linear-gradient(black, transparent);\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=46),'mcq','Masks hide content using which channel?','{"options":["luminance only","alpha transparency","hue","saturation"]}','{"answer":1}','[]','Think see-through levels.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',47,'Designing Focus Rings','Replace harsh default outlines with layered box-shadows or outlines paired with offset keeping WCAG visible focus while matching brand aesthetics.','btn:focus-visible {\n  outline: 2px solid transparent;\n  box-shadow: 0 0 0 3px var(--brand);\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=47),'complete','Draw a brand ring around focused buttons.','{"starter":"btn:focus-visible {\\n  box-shadow: 0 0 0 3px ___;\\n}"}','{}','[{"mode":"includes","value":"var(--brand)"}]','Read the custom property.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',48,'Selection and User Interaction','user-select disables accidental text selection on UI chrome, touch-action controls gesture handling and cursor communicates affordances on interactive art.','canvas {\n  user-select: none;\n  touch-action: none;\n  cursor: crosshair;\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=48),'mcq','Which property stops users highlighting interface labels?','{"options":["pointer-events","user-select","caret-color","select-none"]}','{"answer":1}','[]','About selection explicitly.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',49,'Reset Strategies','Modern resets zero margins set box-sizing border-box normalize media defaults and rely on cascade layers, replacing bloated legacy normalize sheets.','*, *::before, *::after { box-sizing: border-box; }\nbody { margin: 0; }\nimg, video { max-width: 100%; }')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=49),'fix','Images blow out of columns on small screens. Add the guardrail.','{"buggy":"img {\\n  width: 100%;\\n}"}','{}','[{"mode":"includes","value":"max-width"}]','Cap instead of force.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',50,'Architecture and Naming','BEM prefixes block__element--modifier communicate structure prevent collisions and pair beautifully with utility classes and custom properties for scalable systems.','card__title--highlighted { color: gold; }\n.card__action { cursor: pointer; }')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=50),'order','Order BEM naming parts from outer to inner.','{"items":["block","element","modifier"]}','{"order":[0,1,2]}','[]','Component, part, variant.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',51,':is() and :where()',':is() keeps specificity of most specific argument while :where() adds zero making base resets overridable.',':where(h1,h2,h3){margin-block:0}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=51),'mcq','Which pseudo adds ZERO specificity?','{"options":[":is()",":where()",":has()",":not()"]}','{"answer":1}','[]','The forgetful one.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',52,'Native Nesting','Modern CSS nests selectors natively with & referencing parent removing preprocessor dependency.','card{\n  & h3{color:red}\n  &:hover{lift}\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=52),'complete','Reference parent inside nested hover.','{"starter":"card{\\n  &___:hover{}\\n}"}','{}','[{"mode":"includes","value":"&"}]','Ampersand parent.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',53,'@property Registered Props','@property registers custom properties with types enabling transition animation of variables themselves.','@property --angle{\n syntax:"<angle>";initial-value:0deg;inherits:false\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=53),'mcq','Registered custom properties gain what superpower?','{"options":["namespacing","animatability","inheritance only","scoping"]}','{"answer":1}','[]','Smooth rotation tricks.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',54,'color-mix Mixing','color-mix(in oklab, brand 70%, white) blends colors perceptually generating hover tints from tokens.','bg: color-mix(in oklab, var(--brand) 15%, transparent)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=54),'complete','Blend accent into transparent 30%.','{"starter":"color-mix(in oklab, var(--a) ___%, transparent)"}','{}','[{"mode":"includes","value":"30"}]','Remaining opacity number.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',55,'Relative Color Syntax','Relative colors derive variants: oklch(from var(--brand) calc(l*0.8) c h) programmatic palettes from one token.','--brand-dark: oklch(from var(--brand)\n  calc(l * .7) c h);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=55),'output','Which function enables from-based derived colors?','{"code":"???(from var(--b) ...)"}','{"answer":"oklch"}','[]','Perceptual color space function.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',56,'Subgrid','subgrid lets child cards align rows/columns to parent tracks fixing ragged card internals.','grid-template-rows: subgrid;\ngrid-row: span 3;')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=56),'mcq','Subgrid children inherit what from parent?','{"options":["colors","track sizing","fonts","z-order"]}','{"answer":1}','[]','Shared rhythm.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',57,'Grid Auto Flow Dense','grid-auto-flow:dense backfills gaps with later smaller items maximizing packed masonry-like layouts.','grid-auto-flow:row dense;')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=57),'fix','Grid leaves holes when items vary in size. Enable packing.','{"buggy":"grid-auto-flow:row;"}','{}','[{"mode":"includes","value":"dense"}]','Fill-the-gaps keyword.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',58,'Multi-column Text','columns creates newspaper flows with column-rule dividers and balanced breaks for article bodies.','article{columns:2 280px;column-rule:1px solid #ddd}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=58),'mcq','Which unit pair in columns makes responsive count?','{"options":["fixed px only","ideal width + count","percent","fr"]}','{"answer":1}','[]','columns: <width> <n>.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',59,'text-wrap balance','text-wrap:balance equalizes headline line lengths killing orphans; pretty protects paragraphs last lines.','h1{text-wrap:balance}\np{text-wrap:pretty}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=59),'complete','Equalize multi-line headings.','{"starter":"h1{text-wrap:___}"}','{}','[{"mode":"includes","value":"balance"}]','Scale-balancing word.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',60,'font-variation Variable Fonts','Variable fonts expose weight width slant axes continuously via font-variation-settings with named instances.','@font-face{font-family:I;src:url(I.vf2);\n font-weight:100 900}\nh1{font-weight:750}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=60),'mcq','One variable font file replaces how many static weights?','{"options":["1","2","unlimited axis range","none"]}','{"answer":2}','[]','Continuous axes.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',61,'line-clamp Truncation','Standard line-clamp cuts multi-line text with ellipsis needing box-orientation combo historically now simplified.','p.clamp{display:-webkit-box;-webkit-line-clamp:3;-webkit-box-orient:vertical;overflow:hidden}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=61),'complete','Clamp paragraph to two lines.','{"starter":"-webkit-line-clamp:___"}','{}','[{"mode":"includes","value":"2"}]','Line count.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',62,'@page Print Rules','@page sizes margins and breaks controlling printed output professionally with page-break rules between sections.','@page{size:A4;margin:2cm}\nsection{break-after:page}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=62),'mcq','Which property forces a section onto new paper?','{"options":["page-break-before? no—","break-after:page","new-page:true","sheet:start"]}','{"answer":1}','[]','Fragmentation spec property.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',63,'prefers-contrast','prefers-contrast:more signals users needing stronger borders text contrast letting you thicken UI affordances.','@media(prefers-contrast:more){\n :root{--border:#000}\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=63),'complete','Detect users requesting higher contrast.','{"starter":"@media(___){}"}','{}','[{"mode":"includes","value":"prefers-contrast"}]','Contrast preference feature.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',64,'pointer coarse fine','Media queries detect pointer precision hover capability adapting tap target sizes and hover-only affordances.','@media(pointer:coarse){\n .btn{min-height:48px}\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=64),'mcq','Touchscreens report which pointer class?','{"options":["fine","coarse","none","hybrid always"]}','{"answer":1}','[]','Finger versus mouse.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',65,'scrollbar Styling','scrollbar-color width standardize slim themed bars replacing webkit prefixes progressively.','*{scrollbar-width:thin;\n scrollbar-color:var(--b) transparent}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=65),'complete','Request slim scrollbars.','{"starter":"scrollbar-width:___"}','{}','[{"mode":"includes","value":"thin"}]','Not thick.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',66,'overscroll-behavior','overscroll-behavior:contain stops scroll chaining keeping modal inner scrolls from bouncing the page behind.','modal-scroll{overscroll-behavior:contain}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=66),'mcq','What does contain prevent?','{"options":["elastic bounce render","scroll chaining to ancestors","zoom","text select"]}','{"answer":1}','[]','Parent takeover scrolling.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',67,'touch-action Gestures','touch-action declares which gestures browser handles: pan-y keeps vertical scroll killing pinch zoom selectively on canvases.','canvas{touch-action:pan-y}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=67),'complete','Allow ONLY vertical scrolling gesture.','{"starter":"touch-action:___"}','{}','[{"mode":"regex","value":"pan-(y|down)"}]','Vertical pan value.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',68,'content-visibility Perf','content-visibility:auto skips offscreen render cost with contain-intrinsic-size placeholder sizing huge list wins.','li.cv{content-visibility:auto;\n contain-intrinsic-size:0 48px}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=68),'mcq','content-visibility primarily saves what?','{"options":["bytes","render work","DOM nodes","paint colors"]}','{"answer":1}','[]','Offscreen skipping.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',69,'contain Layout Paint','contain:layout paint isolates subtrees promising internals never leak out enabling optimizer shortcuts.','widget{contain:layout paint style}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=69),'complete','Isolate painting of widget internals.','{"starter":"contain:paint ___"}','{}','[{"mode":"regex","value":"(layout|paint|style)"}]','Any containment value works.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',70,'View Transitions Same-Document','view-transition-name snapshots morphing elements across DOM changes animating state changes cinematically.','thumb{view-transition-name:hero}\ndocument.startViewTransition(()=>swap())')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=70),'mcq','Which property opts an element into morphing?','{"options":["transition-view","view-transition-name","morph-id","vt-name"]}','{"answer":1}','[]','Unique name required.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',71,'Popover Attribute','popover=new declarative top-layer popups with light-dismiss zero JS paired via popovertarget buttons.','<button popovertarget="m">Open</button>\n<div id="m" popover>Menu</div>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=71),'complete','Bind opener button to popover id.','{"starter":"<button popovertarget=\"___\">"}','{}','[{"mode":"includes","value":"menu"}]','Target identifier.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',72,'Anchor Positioning Intro','anchor() positions floating tooltips relative to named anchors resolving the dropdown-clipping-viewport problem natively.','tooltip{position-anchor:btn;\n top:anchor(bottom)}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=72),'mcq','Anchored floats live in which special layer?','{"options":["top layer","z 9999","stacking root","iframe"]}','{"answer":0}','[]','Above everything, no clipping.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',73,'field-sizing Content','field-sizing:content grows inputs to fit typed content killing JS auto-resize hacks.','textarea{field-sizing:content;\n max-height:200px}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=73),'complete','Auto-grow textarea to its contents.','{"starter":"field-sizing:___"}','{}','[{"mode":"includes","value":"content"}]','Fit keyword.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',74,':user-invalid Timing',':user-invalid styles fields only AFTER interaction fixing aggressive red-on-load UX versus plain :invalid.','input:user-invalid{border-color:red}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=74),'mcq','Why prefer :user-invalid over :invalid?','{"options":["broader","fires post-interaction only","faster","legacy"]}','{"answer":1}','[]','No red before touching.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',75,'enterkeyhint inputmode','enterkeyhint labels mobile return keys (search go next) and inputmode picks keyboards numeric decimal without validation semantics.','<input inputmode="decimal" enterkeyhint="go">')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=75),'complete','Show numeric keypad but keep type text.','{"starter":"<input type=\"text\" inputmode=\"___\">"}','{}','[{"mode":"includes","value":"decimal"}]','Keyboard flavor.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',76,'Scroll-driven Animations','animation-timeline:scroll()/view() drives progress from scroll position pure-CSS parallax progress bars reveals.','bar{animation:grow linear;\n animation-timeline:scroll(root)}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=76),'mcq','Which timeline ties animation to scrolling?','{"options":["time-based","scroll()","steps()","delay chain"]}','{"answer":1}','[]','Function timeline.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',77,'@scope Proximity','@scope limits rules to subtree AND weights by proximity letting card titles differ by nesting distance.','@scope (.card) to (.content){\n h3{color:teal}\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=77),'complete','Bound scope INSIDE card stopping at content.','{"starter":"@scope (.card) ___ (.content){}"}','{}','[{"mode":"includes","value":"to"}]','Upper-bound keyword.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',78,'revert-layer','revert-layer rolls back just one cascade layer ideal for theme overrides atop component layers without specificity fights.','@layer base,theme;\n.theme btn{color:revert-layer}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=78),'mcq','revert-layer rolls back how many layers?','{"options":["all","one","two","none"]}','{"answer":1}','[]','Single-step undo.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',79,'inset Logical Shorthand','inset-inline block shorthands set four logical edges concisely matching RTL flips automatically.','overlay{inset:0}\ntip{inset-inline-end:8px}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=79),'complete','Zero all four edges overlaying full area.','{"starter":"position:absolute;inset:___"}','{}','[{"mode":"includes","value":"0"}]','Number.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',80,'Duotone Technique','Stack grayscale filter with blend-mode overlays producing branded two-tone images purely CSS.','img{filter:grayscale(1)}\nwrap::after{mix-blend-mode:screen;background:var(--accent)}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=80),'order','Order duotone layer stack bottom to top.','{"items":["grayscale image","color overlay multiply","highlight screen layer"]}','{"order":[0,1,2]}','[]','Base then shadow tint then light tint.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',81,'Gradient Text','background-clip:text with transparent color paints gradient typography selectable accessible.','h1{background:linear-gradient(..);\n -webkit-background-clip:text;color:transparent}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=81),'complete','Clip gradient INTO glyph shapes.','{"starter":"background-clip:___"}','{}','[{"mode":"includes","value":"text"}]','Clip target.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',82,'Glass Recipe','backdrop-filter blur saturate over translucent bg builds frosted panels cheaply mind contrast.','glass{backdrop-filter:blur(12px) saturate(1.4);\n background:#fff2}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=82),'complete','Blur whatever renders BEHIND panel.','{"starter":"backdrop-filter:___(12px)"}','{}','[{"mode":"includes","value":"blur"}]','Fuzzy fn.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',83,'Custom Cursors','cursor:url(...) with hotspot coordinates ships branded pointers always provide fallback keyword.','el{cursor:url(pen.svg) 2 2,crosshair}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=83),'mcq','Trailing keywords after url() are?','{"options":["sizes","fallbacks","hotspots only","colors"]}','{"answer":1}','[]','Graceful degradation chain.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',84,'Image Set Resolution','image-set() serves 1x 2x art automatically per device pixel ratio like srcset for CSS backgrounds.','bg:image-set(a.png 1x,b@2x.png 2x)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=84),'complete','Mark retina variant descriptor.','{"starter":"image-set(b.png ___x)"}','{}','[{"mode":"includes","value":"2"}]','DPR number.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',85,'Border Images','border-image-slice stretches gradient or artwork borders around boxes ornamental frames pure CSS.','frame{border:8px solid transparent;\n border-image:linear-gradient(gold,pink) 1}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=85),'complete','Slice value filling edges from gradient.','{"starter":"border-image:linear-gradient(..) ___"}','{}','[{"mode":"includes","value":"1"}]','Simplest slice number.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',86,'outline-offset Rings','outline-offset pushes focus rings outward creating double-ring premium states without layout shift.','btn:focus-visible{outline:2px solid b;\n outline-offset:3px}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=86),'complete','Gap ring away from edge.','{"starter":"outline-offset:___px"}','{}','[{"mode":"includes","value":"3"}]','Positive gap.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',87,'resize Handles','resize:both overflow:auto grants user-controlled panels splitters zero JS.','panel{resize:horizontal;overflow:auto;\n min-width:200px;max-width:50vw}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=87),'mcq','resize requires which partner property to show handle?','{"options":["display:flex","overflow:not visible","position:relative","border"]}','{"answer":1}','[]','Scrollable context.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',88,'caret-color Accents','caret-color themes blinking insertion point matching brand in dark inputs where default white blares.','input{caret-color:var(--accent)}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=88),'complete','Theme the text caret.','{"starter":"caret-___:var(--accent)"}','{}','[{"mode":"includes","value":"color"}]','Property suffix.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',89,'Counters Nested','counters() with second argument nests chapter.section numbering automatic through document depth.','body{counter-reset:c}\nh2{counter-increment:c}\nh3{counter-increment:s;counter-reset:ss}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=89),'order','Order counter lifecycle.','{"items":["reset scope","increment per item","render via counters()"]}','{"order":[0,1,2]}','[]','Define, bump, print.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',90,'attr() Content','attr(data-label) injects attribute values into generated content powering labeled icons tooltips print refs.','a[href]::after{content:" ("attr(href)")"}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=90),'complete','Pull href into printed parentheses.','{"starter":"content:\" (\"___(href)\")\""}','{}','[{"mode":"includes","value":"attr"}]','Attribute accessor fn.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',91,'forced-colors Mode','forced-colors:active strips authored colors honoring system palettes keep semantic structure borders visible.','@media(forced-colors:active){\n .btn{border:1px solid ButtonText}}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=91),'mcq','Windows High Contrast maps to which media?','{"options":["prefers-theme","forced-colors","contrast-more","hc-mode"]}','{"answer":1}','[]','Forced palette feature.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',92,'Dynamic Viewport Trio','lvh svh dvh cover largest smallest dynamic viewports pick dvh for app shells eliminating mobile jumpiness.','app{height:100dvh}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=92),'complete','Track browser chrome changes live.','{"starter":"height:100___"}','{}','[{"mode":"includes","value":"dvh"}]','Dynamic unit.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',93,'Container Query Units','cqw cqh cqi units size typography relative to CONTAINER not viewport finishing truly portable components.','card h3{font-size:6cqi}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=93),'complete','Font sized to container INLINE axis.','{"starter":"font-size:5___"}','{}','[{"mode":"includes","value":"cqi"}]','Container-query inline unit.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',94,'has() Form Patterns','form-row:has(input:checked) reveals dependent fields pure CSS state machines.','shipping:has(#diff){display:block}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=94),'complete','Reveal block when checkbox checked.','{"starter":"block:has(input:___){}"}','{}','[{"mode":"includes","value":"checked"}]','Checked pseudo-class.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',95,'Layers Sublayers','Nested @layer inside layer creates ordered sublayer trees refining override precision architectures.','@layer components{\n @layer buttons,inputs;\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=95),'mcq','Later-listed sublayer wins or loses?','{"options":["loses","wins","random","by size"]}','{"answer":1}','[]','Same rule as top layers.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',96,'aspect-ratio Grid Cells','Combine aspect-ratio with grid stretch making uniform galleries without fixed heights or JS measuring.','gal img{aspect-ratio:1;\n object-fit:cover;width:100%}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=96),'complete','Square crop every gallery shot.','{"starter":"aspect-ratio:___"}','{}','[{"mode":"regex","value":"1\\s*/\\s*1|^1$"}]','Ratio one-to-one.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',97,'Print Colors Adjust','print-color-adjust:exact forces brand backgrounds onto paper where browsers strip ink-heavy fills.','badge{-webkit-print-color-adjust:exact;\n print-color-adjust:exact}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=97),'mcq','Browsers strip backgrounds in print unless?','{"options":["important","exact adjust flag","dark theme","user check"]}','{"answer":1}','[]','Exactness request.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',98,'Motion Path','offset-path follows bezier or ray paths animating movement along curves without keyframe xy math.','probe{offset-path:path("M0,0 C..");\n animation:move 3s linear infinite}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=98),'complete','Define travel route via SVG path string.','{"starter":"offset-path:___(\"M..\")"}','{}','[{"mode":"includes","value":"path"}]','Route function.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',99,'Accent System Tokens','Structure tokens as primitive->semantic->component tiers so rebrands change one file not thousand rules.',':root{--brand-500:#4f46e5}\n[data-theme=x]{--button-bg:var(--brand-500)}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=99),'order','Order token tiers broad to specific.','{"items":["primitives","semantic roles","component tokens"]}','{"order":[0,1,2]}','[]','Raw, meaning, usage.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('css',100,'Performance Budget Mindset','Selectors cost little individually; layouts paints composite dominate budgets favor transform/opacity containment and ship less CSS.','ship critical inline, lazy rest')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='css' AND level_num=100),'mcq','Cheapest properties to animate are?','{"options":["margin padding","transform opacity","width height","top left"]}','{"answer":1}','[]','Compositor-only duo.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',1,'Document Structure','Every page starts with a doctype followed by one html element containing head and body. Head holds invisible metadata such as charset and title while body holds visible content. Void elements like img and br wrap nothing and have no closing tag.','<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>My Page</title>
</head>
<body>
  <h1>Hello</h1>
  <img src="cat.png" alt="A cat">
</body>
</html>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=1),'mcq','How many root elements may a well-formed HTML document contain?','{"options":["zero","one","two","unlimited"]}','{"answer":1}','[]','Exactly one html element.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',2,'Working With Text','Headings h1 through h6 establish an outline with exactly one h1 per page. Paragraphs hold prose. strong and em carry meaning for importance and emphasis unlike b and i which are purely visual. span groups inline text and hr draws a thematic break.','<h1>Learning HTML</h1>
<h2>Chapter One</h2>
<p>Text lives in <strong>paragraphs</strong>.</p>
<blockquote>Quoted words stand apart.</blockquote>
<hr>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=2),'output','Which element marks strongly important text with semantic weight?','{"code":"<___>read this</___>"}','{"answer":"strong"}','[]','Not b, the semantic one.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',3,'Links and Images','The anchor element links pages with href and opens new tabs using target="_blank" together with rel="noopener". Images require src plus alt describing the picture for screen readers. Wrap images in figure with figcaption when a visible caption helps.','<a href="https://example.com">Visit example.com</a>
<a href="report.pdf" target="_blank" rel="noopener">Open report</a>

<figure>
  <img src="chart.png" alt="Sales chart for 2025">
  <figcaption>Sales grew 40 percent.</figcaption>
</figure>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=3),'complete','Add accessible alternative text to the image and give the figure a caption element.','{"starter":"<figure>\n  <img src=\"chart.png\" ___>\n  <___>Sales grew.</___>\n</figure>"}','{}','[{"mode":"regex","value":"alt\\s*=\\s*\"[^\"]+\""},{"mode":"includes","value":"<figcaption>"}]','alt attribute plus figcaption element.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',4,'Lists and Tables','Use ul for unordered lists, ol for ordered steps and li for items. Tables arrange two dimensional data: tr makes a row, th marks header cells, td holds data. Group headers with thead and rows with tbody so tools understand structure.','<ul>
  <li>CSS</li>
  <li>JavaScript</li>
</ul>
<table>
  <thead><tr><th>Name</th><th>XP</th></tr></thead>
  <tbody><tr><td>Ada</td><td>900</td></tr></tbody>
</table>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=4),'fix','This table header lost its proper tag. Fix it so browsers see a header cell.','{"buggy":"<table>\n  <thead><tr><td>Name</td></tr></thead>\n</table>"}','{}','[{"mode":"includes","value":"<th>"}]','Headers use th not td.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',5,'Forms and Inputs','Forms collect input. action says where data goes and method chooses GET or POST. Every control needs a label connected through for and id. Input type unlocks keyboards and validation such as email, number and password. textarea allows multiline text and button submits.','<form action="/signup" method="POST">
  <label for="mail">Email</label>
  <input id="mail" name="mail" type="email" required>
  <textarea name="bio"></textarea>
  <button type="submit">Join</button>
</form>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=5),'order','Assemble a labeled email field correctly.','{"items":["<label for=\"mail\">Email</label>","<input","  id=\"mail\"","  name=\"mail\"","  type=\"email\">"]}','{"order":[0,1,2,3,4]}','[]','Label precedes the input it points at.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',6,'Semantic Layout','Semantic elements describe meaning instead of appearance. header introduces content, nav wraps major navigation, main holds the unique content, article is self contained, section groups related content and footer closes things out. Assistive tech navigates these landmarks directly.','<header><h1>Blog</h1></header>
<nav><a href="/">Home</a></nav>
<main>
  <article>
    <h2>Post title</h2>
    <p>Body text.</p>
  </article>
</main>
<footer>Copyright 2026</footer>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=6),'mcq','Which element holds the unique primary content of the page?','{"options":["section","main","aside","div"]}','{"answer":1}','[]','There is exactly one per page.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',7,'Attributes and Metadata','Global attributes work on any element: id must be unique, class groups elements, data-name stores custom values scripts read and title shows tooltips. Inside head, meta charset declares encoding and the viewport meta makes sites responsive on phones.','<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
</head>
<body>
  <div class="widget" data-role="slider">...</div>
</body>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=7),'output','Which meta name value makes a site responsive on mobile?','{"code":"<meta name=\"___\" content=\"width=device-width, initial-scale=1\">"}','{"answer":"viewport"}','[]','It describes the device viewport.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',8,'Audio and Video','audio and video embed media natively. The controls attribute shows play UI, poster sets a preview frame for video and source elements list formats so the browser picks one it supports. Text between the tags renders only when nothing plays.','<video controls poster="cover.jpg" width="480">
  <source src="clip.webm" type="video/webm">
  Your browser does not support video.
</video>
<audio controls src="podcast.mp3"></audio>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=8),'complete','Embed a video with playback UI and a poster image.','{"starter":"<video ___ poster=\"cover.jpg\">\n  <source src=\"clip.webm\" type=\"video/webm\">\n</video>"}','{}','[{"mode":"regex","value":"controls"},{"mode":"regex","value":"poster\\s*=\\s*\"[^\"]+\""}]','controls is a boolean attribute.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',9,'Iframes and Embedding','iframe embeds another document. Always set a title for accessibility plus explicit dimensions for layout. loading="lazy" defers offscreen frames. sandbox restricts what embedded content may do which matters for untrusted sources.','<iframe
  src="https://example.com/map"
  title="Office map"
  width="600" height="400"
  loading="lazy"
  sandbox="allow-scripts">
</iframe>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=9),'fix','This iframe annoys screen readers and slows the page. Add the missing accessibility and performance attributes.','{"buggy":"<iframe src=\"https://maps.example\"></iframe>"}','{}','[{"mode":"regex","value":"title\\s*=\\s*\"[^\"]+\""},{"mode":"includes","value":"loading=\"lazy\""}]','Needs title plus loading lazy.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',10,'Accessibility Essentials','Accessible markup benefits everyone. Give every meaningful image an alt, connect labels to inputs, keep heading hierarchy logical and ensure contrast passes ratios. aria-label fills gaps only when native semantics fall short. Test by navigating with keyboard alone.','<img src="icon.svg" alt="">
<label for="q">Search</label>
<input id="q" type="search">
<nav aria-label="Main">
  <a href="#content" class="skip">Skip to content</a>
</nav>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=10),'order','Order these accessibility wins from document level down to widget level.','{"items":["lang attribute on html","landmark nav with aria-label","visible label for every input","meaningful alt text on photos","focus styles preserved"]}','{"order":[0,1,2,3,4]}','[]','Page structure first, cosmetic last.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',11,'Data Attributes','data-* attributes attach custom data to elements without hacks. dataset in JavaScript reads them camelCased: data-user-id becomes dataset.userId.','<button class="tab" data-panel="stats">Stats</button>\nJS: btn.dataset.panel')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=11),'mcq','In JS, how does btn.dataset expose data-user-id?','{"options":["dataset.userId","dataset.user-id","data.userId","attr userId"]}','{"answer":0}','[]','Dashes drop, next letter capitalizes.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',12,'The template Element','template holds inert markup cloned by JS at runtime. Content inside never renders until imported, perfect for list item scaffolding.','<template id="row"><li class="row"></li></template>\nJS: tpl.content.cloneNode(true)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=12),'output','How many rows render before any JS runs?','{"code":"<ul>\\n  <template id=\"row\"><li>x</li></template>\\n</ul>"}','{"answer":"0"}','[]','Template content is inert.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',13,'details and summary','details builds disclosure widgets natively with zero JS. The open attribute sets default state and toggle events notify scripts.','<details open>\n  <summary>More info</summary>\n  <p>Hidden text.</p>\n</details>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=13),'complete','Make an expanded disclosure with visible title.','{"starter":"<details ___>\\n  <___>Title</___>\\n</details>"}','{}','[{"mode":"includes","value":"open"},{"mode":"includes","value":"<summary>"}]','Attribute plus pairing element.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',14,'The dialog Element','dialog provides modals and popups with focus handling built in. showModal() traps interaction while show() keeps it inline; close() returns a return value.','<dialog id="d">Hi</dialog>\nJS: d.showModal(); d.close("done");')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=14),'output','Which method opens a dialog as a true modal?','{"code":"d.???()"}','{"answer":"showModal"}','[]','Opposite of plain show.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',15,'progress and meter','progress shows task completion toward indeterminate or total work while meter displays a scalar gauge within known min/max with low/high zones.','<progress value="70" max="100"></progress>\n<meter value="0.6" low="0.3" high="0.9"></meter>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=15),'mcq','Which element best shows disk usage against capacity zones?','{"options":["progress","meter","range","gauge"]}','{"answer":1}','[]','It measures within a range, not a task.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',16,'Inline SVG','SVG embeds vector graphics that inherit CSS color and scale losslessly. Shapes are DOM nodes so they can carry classes and event listeners.','<svg viewBox="0 0 24 24" width="24">\n  <circle cx="12" cy="12" r="10"/>\n</svg>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=16),'complete','Draw a full circle centered at 12,12 with radius 10.','{"starter":"<svg viewBox=\"0 0 24 24\">\\n  <circle cx=\"12\" cy=\"12\" ___=\"10\"/>\\n</svg>"}','{}','[{"mode":"regex","value":"r\\s*=\\s*\"10\""}]','One letter attribute.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',17,'Canvas Basics','canvas is a blank pixel bitmap drawn via JavaScript contexts. Unlike SVG it has no scene graph so redraws are manual, trading convenience for speed at scale.','const ctx = cv.getContext("2d");\nctx.fillRect(0, 0, 50, 50);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=17),'output','Which method returns the drawing context object?','{"code":"cv.getContext(\"???\")"}','{"answer":"2d"}','[]','Context id string.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',18,'Image Maps','map plus area defines clickable regions over one image through coordinates and shapes, a lightweight alternative to sliced images.','<img src="map.png" usemap="#m" alt="Office map">\n<map name="m">\n  <area shape="rect" coords="0,0,80,80" href="/a" alt="A">\n</map>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=18),'complete','Connect the image to its map definition.','{"starter":"<img usemap=\"#m\" ___=\"map.png\">\\n<map ___=\"m\">"}','{}','[{"mode":"includes","value":"src="},{"mode":"includes","value":"name="}]','Standard source plus identifier.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',19,'iframe srcdoc and Policies','srcdoc embeds inline HTML documents without a server roundtrip while sandbox tokens and allow attributes constrain embedded capabilities.','<iframe srcdoc="<p>hi</p>"\n  sandbox="allow-scripts"\n  title="demo"></iframe>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=19),'mcq','Which attribute hosts inline HTML inside iframe?','{"options":["content","innerhtml","srcdoc","doc"]}','{"answer":2}','[]','Source document.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',20,'SEO Meta Description','meta name="description" supplies search result summaries under 160 characters. Unique descriptions raise click-through more than keyword stuffing.','<meta name="description"\n  content="Learn nine languages by solving quests.">')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=20),'fix','This description tag lost its type. Fix the name value for search engines.','{"buggy":"<meta name=\"seo\" content=\"Learn code fast.\">"}','{}','[{"mode":"includes","value":"name=\"description\""}]','The classic crawler meta name.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',21,'Open Graph Cards','og:title og:description and og:image control link preview cards on social platforms. Image ratio near 1.91:1 renders largest.','<meta property="og:title" content="CodeQuest">\n<meta property="og:image" content="/card.png">')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=21),'complete','Declare the share card image.','{"starter":"<meta property=\"og:___\" content=\"/card.png\">"}','{}','[{"mode":"includes","value":"og:image"}]','The visual part of the card.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',22,'Canonical and hreflang','rel=canonical consolidates duplicate URLs protecting rankings while hreflang alternates serve language variants to the right locale.','<link rel="canonical" href="https://x.io/p">\n<link rel="alternate" hreflang="de" href="https://x.io/de/p">')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=22),'output','Which rel value merges duplicate page URLs?','{"code":"<link rel=\"???\" href=\"...\">"}','{"answer":"canonical"}','[]','Authoritative version marker.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',23,'JSON-LD Structured Data','script type application/ld+json embeds machine readable entity data enabling rich results like ratings breadcrumbs and FAQ accordions in SERPs.','<script type="application/ld+json">\n{"@type":"Course","name":"HTML Basics"}\n</script>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=23),'complete','Wrap structured data with the correct script type.','{"starter":"<script type=\"application/___+json\">\\n{ \"@type\": \"Course\" }\\n</script>"}','{}','[{"mode":"includes","value":"ld"}]','Linked data abbreviation.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',24,'Favicons and Manifest','Layered icons from 16px to 512px plus web manifest metadata make installable home screen experiences with branded tiles.','<link rel="icon" href="/favicon.svg">\n<link rel="manifest" href="/manifest.json">')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=24),'order','Order PWA shell links from icon to installability.','{"items":["favicon.svg","apple-touch-icon","manifest.json"]}','{"order":[0,1,2]}','[]','Tab, home screen, installable app.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',25,'Resource Hints','preconnect warms DNS TLS to critical origins, preload fetches current-page essentials early and prefetch speculates next pages during idle.','<link rel="preconnect" href="https://api.x.io">\n<link rel="preload" href="/hero.webp" as="image">')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=25),'mcq','Which hint speeds connection setup to third party APIs?','{"options":["preload","prefetch","preconnect","prerender"]}','{"answer":2}','[]','It warms handshake, not bytes.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',26,'Native Lazy Loading','loading="lazy" defers offscreen images and iframes natively saving bandwidth without IntersectionObserver scripts.','<img src="pic.jpg" loading="lazy" alt="Chart">')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=26),'fix','Every image loads eagerly draining mobile data. Add native deferral.','{"buggy":"<img src=\"pic.jpg\" alt=\"p\">"}','{}','[{"mode":"includes","value":"loading=\"lazy\""}]','One attribute pair.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',27,'Responsive srcset','srcset lists candidate widths and sizes describes layout slots letting browsers choose optimal downloads for device pixel ratios.','<img\n  srcset="s.jpg 480w, l.jpg 1080w"\n  sizes="(max-width:600px) 100vw, 50vw"\n  src="l.jpg" alt="">')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=27),'complete','Describe the slot as half viewport on desktop.','{"starter":"sizes=\"(max-width:600px) 100vw, ___\""}','{}','[{"mode":"includes","value":"50vw"}]','Half the viewport unit.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',28,'picture Art Direction','picture wraps multiple source crops so phones can receive tighter compositions rather than merely smaller versions of wide shots.','<picture>\n  <source media="(max-width:600px)" srcset="crop.jpg">\n  <img src="wide.jpg" alt="Team">\n</picture>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=28),'output','Which element picks different crops per media condition?','{"code":"<___><source ...></___>"}','{"answer":"picture"}','[]','A photography word.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',29,'The base Element','base sets the reference URL and default target for every relative link on the page. One document allows only one and it must precede other URLs.','<base href="/app/" target="_blank">')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=29),'mcq','How many base elements may appear per document?','{"options":["unlimited","one per section","exactly one","two"]}','{"answer":2}','[]','Single head resident.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',30,'noscript Strategies','noscript renders fallbacks when scripting is disabled though modern practice prefers progressive enhancement where core HTML works first.','<noscript><p>Enable JS for the editor.</p></noscript>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=30),'mcq','What is the most resilient strategy for no-JS visitors?','{"options":["bigger noscript banners","server rendered working HTML first","blocking overlays","auto refresh"]}','{"answer":1}','[]','Enhance, do not gate.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',31,'contenteditable','contenteditable turns any element into a rich text host powering editors. caretColor and execCommand legacy APIs shape behavior.','<div contenteditable="true" class="pad"></div>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=31),'complete','Enable editing on the notes panel.','{"starter":"<div class=\"notes\" ___=\"true\"></div>"}','{}','[{"mode":"includes","value":"contenteditable"}]','Boolean-ish attribute about editing.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',32,'spellcheck and translate','spellcheck toggles red squiggles per field and translate marks content exempt from machine translation keeping brand names intact.','<input spellcheck="false">\n<span translate="no">CodeQuest</span>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=32),'output','Which attribute value blocks translation of a brand name?','{"code":"<span translate=\"???\">CodeQuest</span>"}','{"answer":"no"}','[]','Two letters.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',33,'autocomplete Tokens','autocomplete tokens like email cc-name one-time-code let password managers and browsers autofill correctly, boosting form conversion.','<input type="text" autocomplete="one-time-code">')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=33),'mcq','Which token triggers OTP autofill from SMS?','{"options":["otp","one-time-code","sms-code","verification"]}','{"answer":1}','[]','Hyphenated standard token.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',34,'pattern Validation UI','pattern applies regex constraints firing :invalid styling and native messages on submit while title hints describe requirements.','<input pattern="[0-9]{4}" title="4 digits">')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=34),'fix','Pattern should require exactly four digits. Fix quantifier.','{"buggy":"<input pattern=\"[0-9]{4,}\" title=\"4 digits\">"}','{}','[{"mode":"regex","value":"\\[0-9\\]\\{4\\}"}]','Comma means range not exact.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',35,'datalist Suggestions','datalist attaches suggestion arrays to inputs keeping free typing while offering completions, lighter than select plus custom combinatorics.','<input list="langs">\n<datalist id="langs">\n  <option value="Python">\n</datalist>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=35),'complete','Wire the input to its suggestion source.','{"starter":"<input ___=\"langs\">\\n<datalist id=\"langs\">"}','{}','[{"mode":"includes","value":"list="}]','Mirror of the id.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',36,'output Element','output displays computed results of forms and gains semantics via for attribute linking the controls it reflects.','<form oninput="o.value=a.valueAsNumber*2">\n  <input type="number" id="a">\n  <output id="o" for="a">0</output>\n</form>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=36),'mcq','Which attribute names the controls an output reflects?','{"options":["from","for","src","ref"]}','{"answer":1}','[]','Same word as labels.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',37,'fieldset and legend','fieldset groups related controls visually and semantically while legend names the group, crucial for radio clusters accessibility.','<fieldset>\n  <legend>Plan</legend>\n  <input type="radio" name="plan">\n</fieldset>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=37),'complete','Name the radio group accessibly.','{"starter":"<fieldset>\\n  <___>Plan</___>\\n  <input type=\"radio\" name=\"plan\">\\n</fieldset>"}','{}','[{"mode":"includes","value":"<legend>"}]','First child naming element.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',38,'Form Encoding Types','enctype chooses body format: urlencoded default, multipart required for files, text/plain only for debugging. Wrong type silently drops uploads.','<form action="/up" method="POST"\n  enctype="multipart/form-data">')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=38),'output','Which enctype is mandatory for file inputs?','{"code":"enctype=\"???/form-data\""}','{"answer":"multipart"}','[]','Many parts.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',39,'GET versus POST','GET fetches with parameters visible cacheable and bookmarkable; POST submits bodies for state changes. Never mutate on GET.','<form method="POST" action="/buy">')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=39),'order','Order form flow for a purchase.','{"items":["Render product form","User clicks buy","POST /buy server charges","Redirect to receipt GET"]}','{"order":[0,1,2,3]}','[]','Display, submit, mutate, redirect.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',40,'mailto and tel Links','href accepts protocols beyond http: mailto drafts email with subject params, tel dials phones on mobile, essential contact affordances.','<a href="mailto:hi@x.io?subject=Hello">Email</a>\n<a href="tel:+15550001">Call</a>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=40),'complete','Prefill the subject line on a mail link.','{"starter":"<a href=\"mailto:a@b.c?___=Hello\">Mail</a>"}','{}','[{"mode":"includes","value":"subject"}]','Standard query param name.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',41,'download Attribute','download forces browsers to save linked files instead of navigating, optionally renaming them regardless of server headers.','<a href="/report.pdf" download="my-report.pdf">Save</a>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=41),'output','Which attribute saves instead of navigates?','{"code":"<a href=\"f.pdf\" ???>"}','{"answer":"download"}','[]','Verb for saving.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',42,'rel Security Values','rel="noopener noreferrer" prevents tab-nabbing from target blank links while nofollow signals untrusted endorsement to crawlers.','<a href="https://ext.io" target="_blank" rel="noopener noreferrer">')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=42),'mcq','Which rel token blocks window.opener access?','{"options":["noreferrer only","noopener","external","sandbox"]}','{"answer":1}','[]','No opener specifically.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',43,'Fragment Anchors','href="#id" jumps to matching ids; scroll-margin-top offsets sticky headers and :target styles the landed section.','h2 { scroll-margin-top: 80px; }\n:target { background: yellow; }')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=43),'complete','Offset anchor landings below the sticky bar.','{"starter":"h2 {\\n  scroll-margin-___: 80px;\\n}"}','{}','[{"mode":"includes","value":"top"}]','Which edge meets the header?',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',44,'time and datetime','time wraps human readable dates with machine datetime values enabling calendars SEO and localization without parsing prose.','Published <time datetime="2026-08-26">today</time>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=44),'complete','Give the machine readable value for today.','{"starter":"<time ___=\"2026-08-26\">today</time>"}','{}','[{"mode":"includes","value":"datetime"}]','Long attribute name.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',45,'Semantic Text Extras','abbr explains acronyms via title, cite sources works, mark highlights relevance, kbd and samp distinguish keystrokes from program output.','<abbr title="HyperText Markup Language">HTML</abbr>\n<kbd>Ctrl</kbd>+<kbd>S</kbd>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=45),'mcq','Which pair distinguishes user keys from computer output?','{"options":["code samp","kbd samp","mark cite","var kbd"]}','{"answer":1}','[]','Keyboard and sample.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',46,'Internationalization Elements','dir sets directionality, bdi isolates unknown-direction usernames inside sentences and ruby annotates East Asian pronunciation.','<p dir="rtl">Text</p>\n<bdi>username</bdi>\n<ruby>Kanji<rt>reading</rt></ruby>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=46),'output','Which element isolates mixed direction names?','{"code":"<???>name</???>"}','{"answer":"bdi"}','[]','Bidirectional isolate, three letters.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',47,'hidden Attribute Versus CSS','hidden removes elements from a11y tree and rendering but loses to explicit display rules, so pairs with utility CSS carefully.','<div class="panel" hidden></div>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=47),'fix','hidden stopped working after adding display flex. Fix precedence.','{"buggy":".panel[hidden] {\\n  display: flex;\\n}"}','{}','[{"mode":"regex","value":"\\.panel\\[hidden\\][^}]*display\\s*:\\s*none"}]','Re-declare none inside the hidden state.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',48,'ARIA Landmarks Lite','Prefer native landmarks nav main footer before ARIA roles; add aria-label only to disambiguate repeated landmarks like multiple navs.','<nav aria-label="Primary">\n<main>\n<footer>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=48),'order','Order landmark preference from best to fallback.','{"items":["semantic element","semantic + aria-label","role attribute"]}','{"order":[0,1,2]}','[]','Native first, label second, role last.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',49,'Viewport-fit and Safe Areas','viewport-fit=cover with env(safe-area-inset) padding keeps content clear of notches on edge-to-edge devices.','<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=49),'complete','Extend the page under system bars.','{"starter":"<meta name=\"viewport\" content=\"width=device-width, initial-scale=1, ___=cover\">"}','{}','[{"mode":"includes","value":"viewport-fit"}]','Hyphenated viewport directive.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',50,'Web App Manifest','manifest.json declares name colors display standalone and icons making sites installable with their own window chrome.','{\n  "name": "CodeQuest",\n  "display": "standalone",\n  "start_url": "/"\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=50),'mcq','Which manifest value launches the app without browser UI?','{"options":["fullscreen only","standalone","browser","minimal-ui"]}','{"answer":1}','[]','App-like but with system bar.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',51,'modulepreload','link rel=modulepreload warms dependency graphs before execution killing waterfall startup.','<link rel="modulepreload" href="/app.mjs">')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=51),'mcq','modulepreload differs from preload because it also?','{"options":["parses module graph","caches forever","executes code","inlines script"]}','{"answer":0}','[]','Fetches dependencies too.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',52,'Speculation Rules','script type=speculationrules JSON declares prerender/prefetch candidates accelerating multi-page navigation.','<script type="speculationrules">\n{"prefetch":[{"source":"list","urls":["/next"]}]}\n</script>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=52),'mcq','Speculation rules format is?','{"options":["XML attributes","inline JSON","YAML","query flags"]}','{"answer":1}','[]','Structured script block.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',53,'crossorigin','crossorigin on link/script enables CORS-mode fetching required for SRI and proper error detail across origins.','<script src="//cdn/x.js" crossorigin="anonymous">')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=53),'mcq','Missing crossorigin on CDN script breaks which feature?','{"options":["SRI hashing","lazy loading","defer","minify"]}','{"answer":0}','[]','Integrity needs CORS headers.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',54,'Subresource Integrity','integrity hashes verify third-party files unmodified blocking supply-chain tampering silently.','<script src="https://cdn/l.js"\n integrity="sha384-abc" crossorigin>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=54),'complete','Declare hash algorithm prefix.','{"starter":"integrity=\"___384-abc\""}','{}','[{"mode":"includes","value":"sha"}]','SHA family name.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',55,'referrerpolicy Granular','Per-element referrerpolicy overrides page default controlling URL leakage to external servers precisely.','<a href="ext" referrerpolicy="no-referrer">')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=55),'output','Strictest policy value?','{"code":"referrerpolicy=\"??? \""}','{"answer":"no-referrer"}','[]','Send nothing.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',56,'iframe allow Permissions','allow attribute grants embedded frames specific capabilities camera geolocation web-share replacing blanket trust.','<iframe src="cam" allow="camera; microphone">')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=56),'complete','Grant ONLY clipboard access.','{"starter":"allow=\"___\""}','{}','[{"mode":"includes","value":"clipboard"}]','Feature name string.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',57,'Sandbox Token Matrix','sandbox tokens whitelist capabilities individually; empty sandbox = max lockdown. Combine deliberately per embed trust.','<iframe sandbox="allow-scripts allow-forms">')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=57),'order','Order embed trust low to high.','{"items":["sandbox empty","allow-scripts","no sandbox"]}','{"order":[0,1,2]}','[]','Fewest permissions first.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',58,'Custom Elements Naming','Autonomous custom elements require dash in tag names reserving namespace for future HTML standards.','<my-chart></my-chart>\ncustomElements.define("my-chart",..)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=58),'mcq','Why must custom tags contain a dash?','{"options":["style","namespace safety","parser speed","legacy IE"]}','{"answer":1}','[]','No clash with spec tags.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',59,'Attributes versus Properties','HTML attributes initialize DOM properties but later property writes do not sync back; forms differ notably.','input.value prop vs getAttribute("value") initial')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=59),'mcq','Changing input.value property updates attribute?','{"options":["yes always","no","only text types","on blur"]}','{"answer":1}','[]','One-way mirror.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',60,'inert Attribute','inert removes subtrees from focus pointer AND assistive tech ideal behind modals without visibility tricks.','<aside inert><!-- background --></aside>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=60),'complete','Silence background UI fully while modal opens.','{"starter":"<main ___>...</main>"}','{}','[{"mode":"includes","value":"inert"}]','Non-interactable flag.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',61,'autofocus Discipline','autofocus helps single-purpose pages but steals focus destructively in app shells; exactly one per document.','<input autofocus> on login email only')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=61),'mcq','How many autofocus elements should a page ship?','{"options":["unlimited","one","two","zero always"]}','{"answer":1}','[]','Focus stealing cost.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',62,'dir auto Content','dir=auto picks direction from first strong character perfect for mixed-language user generated usernames.','<bdi dir="auto">{{username}}</bdi>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=62),'complete','Let content decide its own direction.','{"starter":"<p ___=\"auto\">"}','{}','[{"mode":"includes","value":"dir"}]','Direction attribute.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',63,'Locale lang Variants','lang accepts regional subtags zh-CN pt-BR affecting fonts hyphenation translation screen reader accents.','<html lang="pt-BR">')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=63),'mcq','Which attribute value targets Brazilian Portuguese?','{"options":["pt","pt-BR","BR-pt","br"]}','{"answer":1}','[]','Language-REGION.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',64,'meter optimum Zones','optimum anchors which side of min/max reads good versus bad coloring gauge semantics beyond raw ranges.','<meter low=.3 high=.9 optimum=1 value=.85>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=64),'mcq','optimum defines what?','{"options":["current value","preferred healthy zone side","max scale","step"]}','{"answer":1}','[]','Where green lives.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',65,'type=color Picker','color input ships native platform pickers returning hex values no library needed for settings screens.','<input type="color" value="#4f46e5">')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=65),'output','Returned value format?','{"code":"color input yields ???\" "}','{"answer":"#rrggbb"}','[]','Hex with hash.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',66,'range Ticks via list','Range sliders gain tick marks linking datalist options plus step granularity for precise controls.','<input type="range" list=ticks step=10>\n<datalist id=ticks><option value=0>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=66),'complete','Attach tick reference.','{"starter":"<input type=\"range\" ___=\"ticks\">"}','{}','[{"mode":"includes","value":"list"}]','Same attr as datalist text.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',67,'file multiple accept capture','File inputs filter by accept extensions mime, multiple allows batches, capture hints camera on mobile.','<input type=file accept="image/*" capture=environment multiple>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=67),'mcq','capture=environment requests which source?','{"options":["gallery","rear camera","front camera","screenshot"]}','{"answer":1}','[]','World-facing lens.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',68,'Date Time Pickers','date time datetime-local month week inputs render native calendars with min max constraining ranges.','<input type=date min="2026-01-01" max="2026-12-31">')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=68),'complete','Constrain earliest bookable day.','{"starter":"<input type=date ___=\"2026-01-01\">"}','{}','[{"mode":"includes","value":"min"}]','Lower bound attr.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',69,'number versus inputmode','number adds spinners validation semantics; inputmode numeric keeps text type for codes leading zeros like ZIP 01234.','<input inputmode=numeric pattern="[0-9]*">')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=69),'mcq','Leading-zero codes should avoid which type?','{"options":["text","number","tel","password"]}','{"answer":1}','[]','Parses away zeros.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',70,'textarea wrap maxlength','wrap=hard inserts newlines on submit; maxlength counts codepoints minlength blocks premature submits server-side still king.','<textarea maxlength=280 wrap=soft>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=70),'mcq','maxlength enforcement is client-side only so?','{"options":["safe alone","also enforce server","deprecated","hash based"]}','{"answer":1}','[]','Never trust client.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',71,'Label Wrapping Patterns','Implicit labels wrap controls; explicit for/id allows distant layout; both count as one accessible name.','<label>Name <input></label>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=71),'mcq','Maximum accessible labels per control?','{"options":["one","two merge","unlimited","zero ok"]}','{"answer":0}','[]','First wins, extras ignored.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',72,'formaction Overrides','Buttons override form action method enctype per-submit enabling one form posting to multiple endpoints.','<button formaction="/preview" formmethod=get>Preview</button>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=72),'complete','Route THIS button elsewhere.','{"starter":"<button ___=\"/save-draft\">"}','{}','[{"mode":"includes","value":"formaction"}]','Button-scoped destination.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',73,'novalidate Custom UX','novalidate silences native bubbles letting JS craft inline messages tied to :user-invalid states.','<form novalidate> + reportValidity()')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=73),'mcq','Which JS API re-triggers native checks manually?','{"options":["validate()","reportValidity()","check()","submit(true)"]}','{"answer":1}','[]','Reports + focuses first bad.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',74,'dialog returnValue','Forms inside dialog with method=dialog auto-close setting dialog.returnValue to submitter value.','d.showModal(); await d closed; d.returnValue // "ok"')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=74),'complete','Read chosen button result after close.','{"starter":"const choice = dlg.___Value"}','{}','[{"mode":"regex","value":"return"}]','What submit returned.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',75,'hidden until-found','hidden=until-found hides visually yet reveals on find-in-page scroll firing beforematch event to lazy-load.','<section hidden=until-found id=deep>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=75),'mcq','until-found primarily serves which user action?','{"options":["tab order","browser find","printing","zoom"]}','{"answer":1}','[]','Ctrl+F discovery.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',76,'details name Grouping','Matching name attributes make details accordions exclusive auto-closing siblings natively.','<details name=faq open><summary>Q1')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=76),'complete','Link two disclosures into exclusive group.','{"starter":"<details ___=\"faq\">"}','{}','[{"mode":"includes","value":"name"}]','Shared identifier attr.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',77,'popover light dismiss','popover=auto closes on outside click Esc manual popover=hide requires explicit target actions.','<div popover=auto>menu</div>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=77),'mcq','Which popover value enables light-dismiss?','{"options":["manual","auto","light","hint"]}','{"answer":1}','[]','Default flavor.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',78,'video tracks captions','track kind=subtitles srclang label plus default flag ships accessible captions VTT sidecars.','<track src=en.vtt kind=subtitles srclang=en default>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=78),'complete','Mark English captions shown initially.','{"starter":"<track srclang=\"en\" ___>"}','{}','[{"mode":"includes","value":"default"}]','Boolean show-first attr.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',79,'audio preload Tradeoffs','preload none saves bandwidth until play metadata loads duration only auto hogs bytes choose per context.','<audio controls preload=metadata>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=79),'mcq','Podcast pages usually pick which preload?','{"options":["auto","metadata","none","full"]}','{"answer":1}','[]','Duration without download.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',80,'picture type fallback','source type lets browsers skip unsupported formats falling to final img guaranteed render path.','<picture><source type=image/avif><img src=f.jpg></picture>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=80),'order','Order sources modern to legacy.','{"items":["avif","webp","jpeg img"]}','{"order":[0,1,2]}','[]','Newest codec first.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',81,'img decoding async','decoding=async hints off-main-thread decode smoothing scroll jank beside loading=lazy.','<img decoding=async loading=lazy>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=81),'complete','Decode off critical path.','{"starter":"decoding=\"___\""}','{}','[{"mode":"includes","value":"async"}]','Opposite sync.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',82,'Width Height CLS Pair','Explicit width height attributes let browsers reserve aspect box pre-CSS eliminating layout shift mandatory pairing.','<img width=640 height=360 alt="">')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=82),'mcq','Width+height attrs prevent which metric regression?','{"options":["LCP","CLS","TTFB","INP"]}','{"answer":1}','[]','Shift stability score.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',83,'figure Multi Media','figure may host several imgs or a code listing sharing one figcaption description semantics.','<figure><pre><code>x=1</code></pre><figcaption>Listings 1</figcaption></figure>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=83),'mcq','figcaption position rule?','{"options":["first child only","last only","first OR last","anywhere"]}','{"answer":2}','[]','Bookends allowed.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',84,'address Element','address marks contact info for nearest article/body ancestor not postal addresses generally semantically.','<address><a href=mailto:a@b>a@b</a></address>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=84),'mcq','address element conveys what specifically?','{"options":["maps","contact information","location weather","footer style"]}','{"answer":1}','[]','Reach-the-author meaning.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',85,'small Semantics','small means side comments fine print legal not visual shrink styling handled by CSS separately.','<small>Prices exclude VAT.</small>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=85),'fix','Used small just to shrink text. Keep semantics intent.','{"buggy":"<small class=big>Headline copy</small>"}','{}','[{"mode":"excludes","value":"<small"}]','Replace with span.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',86,'del ins Edits','del marks removed ins added with cite pointing to reason and datetime stamping change history inline.','<del datetime=2026-01-01>old</del><ins>new</ins>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=86),'complete','Record WHEN removal happened.','{"starter":"<del ___=\"2026-08-26\">"}','{}','[{"mode":"includes","value":"datetime"}]','Machine timestamp attr.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',87,'wbr Break Hints','wbr offers break opportunities inside long tokens URLs hashes letting wrapping happen cleanly.','https://x.io/<wbr>very/<wbr>long/path')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=87),'mcq','wbr forces or permits breaks?','{"options":["forces newline","permits when needed","hides text","joins words"]}','{"answer":1}','[]','Opportunity not command.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',88,'var samp kbd code Distinctions','var variables samp program output kbd user keys code source each semantic niche in technical writing.','<kbd>Ctrl</kbd>+<var>n</var> prints <samp>42</samp>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=88),'order','Order typing flow representation.','{"items":["kbd keystroke","code invoked","samp output"]}','{"order":[0,1,2]}','[]','Input, logic, response.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',89,'main Skip Target Pairing','One main landmark pairs with skip-link href giving keyboard users instant content access bypassing nav trees.','<a class=skip href=#main>Main</a><main id=main>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=89),'complete','Give main its anchor id.','{"starter":"<main id=\"___\">"}','{}','[{"mode":"includes","value":"main"}]','Match link target.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',90,'Heading Outline Reality','Google ignores strict outline algorithm but heading hierarchy still guides screen readers keep sequential no jumps.','h1 once then h2 sections h3 subs')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=90),'mcq','Skipping h2 to h4 harms mainly?','{"options":["SEO only","screen reader navigation","CSS","nothing"]}','{"answer":1}','[]','Assistive tech outline jump.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',91,'article versus section Test','article stands alone in syndication; section groups themed content needing heading ask would RSS carry it?','<article class=post>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=91),'complete','Self-contained syndicatable unit.','{"starter":"<___ class=post>"}','{}','[{"mode":"includes","value":"article"}]','Repostable wrapper.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',92,'nav aria-label Duplicates','Multiple navs need distinguishing labels Primary Footer Social for landmark navigation menus.','<nav aria-label=Footer>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=92),'complete','Disambiguate second nav landmark.','{"starter":"<nav ___=\"Footer\">"}','{}','[{"mode":"includes","value":"aria-label"}]','Accessible naming attr.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',93,'Scoped header footer','header/footer may nest inside article aside scoping their meaning per component not just page chrome.','<article><header><h2>T</h2></header></article>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=93),'mcq','Page allows how many header elements total?','{"options":["exactly one","one per sectioning root","none nested","three"]}','{"answer":1}','[]','Scoped legality.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',94,'data-* JS Hooks Convention','Reserve classes for styling data-* for behavior hooks decoupling CSS refactors breaking JS selectors.','document.querySelectorAll("[data-copy]")')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=94),'mcq','Behavior hooks prefer which attribute?','{"options":["class","id","data-*","style"]}','{"answer":2}','[]','Namespace custom state.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',95,'HTML Validation Gates','CI validators html-validate catch unclosed tags duplicate ids invalid nesting before users ever see breakage.','npx html-validate dist/**/*.html')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=95),'order','Order validation pipeline stage.','{"items":["build outputs","run validator","fail PR on errors"]}','{"order":[0,1,2]}','[]','Artifact then gate.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',96,'template Shadow DOM lite','Attaching shadow roots to hosts encapsulating styles brief intro beyond plain template cloning.','host.attachShadow({mode:open}).innerHTML=`<p>`')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=96),'mcq','Shadow DOM isolates what primarily?','{"options":["events never","styles","JS globals","network"]}','{"answer":1}','[]','Style boundary.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',97,'ARIA roles minimal usage','Prefer native elements roles rescue non-semantic widgets div-button anti-pattern costs keyboard support free with button.','button native > div role=button tabindex')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=97),'order','Order accessibility effort ascending.','{"items":["native button","div role button + handlers","div aria only"]}','{"order":[0,1,2]}','[]','Free semantics cheapest.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',98,'Print Media Page Hooks','page-break utilities plus hidden-print classes tailor printed reports reusing same markup.','@media print{.no-print{display:none}}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=98),'complete','Hide chrome when printing.','{"starter":"@media ___{.nav{display:none}}"}','{}','[{"mode":"includes","value":"print"}]','Output medium.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',99,'Meta theme-color','theme-color tints mobile browser UI matching brand dark-light variants via media attribute split.','<meta name=theme-color media="(prefers-color-scheme:dark)" content=#0b1020>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=99),'complete','Target dark scheme variant.','{"starter":"media=\"(prefers-color-scheme:___)\""}','{}','[{"mode":"includes","value":"dark"}]','Scheme keyword.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('html',100,'Progressive Enhancement Ladder','Ship semantic HTML core enhance with CSS then layer JS each tier optional users get working experience regardless.','content first, style second, behavior third')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='html' AND level_num=100),'order','Order enhancement layers foundational up.','{"items":["semantic HTML","CSS presentation","JS behavior"]}','{"order":[0,1,2]}','[]','Skeleton, skin, muscle.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',1,'Setup and Hello World','Java compiles to bytecode running on the JVM. Code lives in classes; execution starts at main with its exact signature public static void main. System.out.println prints a line and the file name must match the public class name.','public class Main {
  public static void main(String[] args) {
    System.out.println("Hello, Java!");
  }
}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=1),'mcq','Where does execution of a Java program begin?','{"options":["the first class","public static void main","any static block","the package line"]}','{"answer":1}','[]','The JVM looks for one exact signature.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',2,'Variables and Types','Java is statically typed: every variable declares its type. Common primitives are int, long, double, boolean and char while String is an object. final marks values that cannot change and narrowing conversions need explicit casts.','int age = 25;
double price = 9.99;
boolean active = true;
char grade = ''A'';
String name = "Ada";
final int MAX = 100;
double d = (double) age;')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=2),'output','What prints?','{"code":"int a = 7;\ndouble d = (double) a / 2;\nSystem.out.println(d);"}','{"answer":"3.5"}','[]','Casting happens before division.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',3,'Control Flow','if and else choose branches, switch matches a value against cases where break prevents fallthrough, and the ternary operator condenses simple choices into one expression returning a value.','int score = 85;
if (score >= 90) {
  System.out.println("A");
} else if (score >= 80) {
  System.out.println("B");
}

String day = "SAT";
switch (day) {
  case "SAT":
  case "SUN":
    System.out.println("Weekend");
    break;
  default:
    System.out.println("Weekday");
}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=3),'complete','Print Weekend for SAT and SUN inside the switch before breaking.','{"starter":"switch (day) {\n  case \"SAT\":\n  case \"SUN\":\n    ___\n    break;\n  default:\n    System.out.println(\"Weekday\");\n}"}','{}','[{"mode":"includes","value":"System.out.println(\"Weekend\");"},{"mode":"includes","value":"break;"}]','Fallthrough shares one body.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',4,'Loops','for repeats with a counter, while repeats until a condition fails, do-while always runs once and the enhanced for iterates arrays and collections directly without index bookkeeping.','for (int i = 0; i < 3; i++) {
  System.out.println(i);
}

int[] nums = {4, 8, 15};
for (int n : nums) {
  System.out.println(n);
}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=4),'fix','This loop should print all three values but crashes. Fix the bound.','{"buggy":"int[] arr = {10, 20, 30};\nfor (int i = 0; i <= arr.length; i++) {\n  System.out.println(arr[i]);\n}"}','{}','[{"mode":"regex","value":"i\\s*<\\s*arr\\.length"},{"mode":"excludes","value":"<="}]','Indexes stop one before length.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',5,'Methods','Methods bundle reusable logic with a return type, name and parameters. void means no result returned. Overloading allows the same name with different parameter lists resolved at compile time.','static int add(int a, int b) {
  return a + b;
}

static double add(double a, double b) {
  return a + b;
}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=5),'order','Assemble a method that doubles an int.','{"items":["static int twice(int n) {","  return n * 2;","}"]}','{"order":[0,1,2]}','[]','Signature, body, close.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',6,'Arrays','Arrays hold fixed length sequences accessed by zero-based index. length is a field not a method. Multidimensional arrays are arrays of arrays. Out of range access throws ArrayIndexOutOfBoundsException at runtime.','int[] scores = new int[3];
scores[0] = 90;
int[] primes = {2, 3, 5};
System.out.println(primes.length);
System.out.println(primes[2]);

int[][] grid = {{1, 2}, {3, 4}};
System.out.println(grid[1][0]);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=6),'mcq','How do you read the number of items in int[] a?','{"options":["a.length()","a.length","a.size()","len(a)"]}','{"answer":1}','[]','Arrays expose a field, not a method.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',7,'Strings','Strings are immutable objects so operations return new strings. Compare contents with equals never == which checks references. StringBuilder builds strings efficiently inside loops.','String s = "Java";
System.out.println(s.length());
System.out.println(s.toUpperCase());
System.out.println(s.substring(1, 3));
System.out.println(s.equals("Java"));

StringBuilder sb = new StringBuilder();
sb.append("ab");')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=7),'output','What prints?','{"code":"String s = \"Java\";\nSystem.out.println(s.substring(1, 3));"}','{"answer":"av"}','[]','End index is exclusive.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',8,'Classes and Objects','Classes define state with fields and behavior with methods. A constructor initializes objects created by new and this refers to the current instance. Encapsulation hides fields behind getters and setters.','class Player {
  private String name;
  private int hp;

  Player(String name, int hp) {
    this.name = name;
    this.hp = hp;
  }

  String getName() { return name; }
}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=8),'complete','Finish the constructor assigning hp using this.','{"starter":"Player(String name, int hp) {\n  this.name = name;\n  ___\n}"}','{}','[{"mode":"regex","value":"this\\.hp\\s*=\\s*hp"}]','Same trick as the line above.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',9,'Inheritance and Interfaces','extends inherits from one class gaining its members, super calls parent constructors or methods and @Override replaces inherited behavior. Interfaces declare contracts classes implement enabling multiple types.','interface Drawable {
  void draw();
}

class Shape {
  void describe() { System.out.println("shape"); }
}

class Circle extends Shape implements Drawable {
  public void draw() { System.out.println("circle"); }
}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=9),'fix','Circle claims to implement Drawable but refuses to compile. Fix the draw method signature.','{"buggy":"class Circle extends Shape implements Drawable {\n  void draw() { System.out.println(\"circle\"); }\n}"}','{}','[{"mode":"includes","value":"public void draw()"}]','Interface methods must stay public.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',10,'Collections Framework','ArrayList grows dynamically and HashMap stores key value pairs. Generics angle brackets enforce element types at compile time. Common operations are add, get, remove and getOrDefault for safe reads.','import java.util.*;

class Demo {
  public static void main(String[] a) {
    List<String> names = new ArrayList<>();
    names.add("Ada");
    System.out.println(names.get(0));

    Map<String, Integer> xp = new HashMap<>();
    xp.put("Ada", 900);
    System.out.println(xp.getOrDefault("Bob", 0));
  }
}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=10),'order','Order collection operations building a score lookup.','{"items":["Map<String, Integer> xp = new HashMap<>();","xp.put(\"Ada\", 900);","xp.put(\"Kim\", 750);","xp.getOrDefault(\"Bob\", 0);"]}','{"order":[0,1,2,3]}','[]','Declare, populate twice, read.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',11,'Packages and Imports','Packages namespace classes preventing collisions; imports are compile-time aliases with zero runtime cost.','package com.x.io;\nimport java.util.List;')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=11),'mcq','Do unused imports slow the running program?','{"options":["yes","no, alias only","memory leak","proportional"]}','{"answer":1}','[]','Resolved at compile time.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',12,'Access Modifiers','private hides inside the class, package-private default enables sibling tests, protected opens to subclasses, public is world wide.','class Cache {\n  private Map<K,V> map;\n  protected void evict() {}\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=12),'order','Order visibility narrowest to widest.','{"items":["private","default","protected","public"]}','{"order":[0,1,2,3]}','[]','Class, package, subclass, world.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',13,'Static Members','static members belong to the class shared by all instances; static blocks initialize complex constants once.','static final int MAX = 100;\nstatic { CONFIG = load(); }')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=13),'mcq','Can instance methods read static fields?','{"options":["never","yes, one-way","only via object","only synchronized"]}','{"answer":1}','[]','Class-level exists always.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',14,'final Semantics','final forbids rebinding references not internal state; final methods resist override and final classes resist extension.','final List<String> l = new ArrayList<>();\nl.add("ok"); // allowed')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=14),'output','Does final List forbid add()?','{"code":"final list mutation question"}','{"answer":"no"}','[]','Reference fixed, contents flexible.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',15,'Records','records declare transparent data carriers generating constructor accessors equals hashCode toString in one line.','record Point(int x,int y) {}\nvar p = new Point(3,4);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=15),'complete','Declare an immutable pair record.','{"starter":"___ Point(int x,int y) {}"}','{}','[{"mode":"includes","value":"record"}]','Newest type keyword.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',16,'Enums Advanced','Enums are full classes supporting fields constructors and abstract methods implemented differently per constant.','enum Op {\n  ADD { int apply(int a,int b){return a+b;} },\n  SUB { int apply(int a,int b){return a-b;} };\n  abstract int apply(int a,int b);\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=16),'mcq','Best way to compare enum constants?','{"options":["equals","==","compareTo","instanceof"]}','{"answer":1}','[]','Singleton guarantee.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',17,'var Inference','var infers local types from initializers cutting generic noise; illegal on fields parameters and null initializers.','var users = new HashMap<String,List<Integer>>();')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=17),'mcq','Where is var NOT allowed?','{"options":["loop locals","fields","try resources","for-each locals"]}','{"answer":1}','[]','Members need explicit contracts.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',18,'Text Blocks','Triple quotes preserve multiline strings stripping incidental indentation relative to the closing delimiter.','String json = """\n  {"a":1}\n  """;')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=18),'fix','Replace escaped-newline soup with a text block.','{"buggy":"String s=\"{\\\n \\\"a\\\":1\\\n}\";"}','{}','[{"mode":"includes","value":"\"\"\""}]','Three double quotes.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',19,'Switch Expressions','Arrow labels return values without fallthrough and yield emits results from block arms making switches expressions.','int v = switch(day){\n  case SAT,SUN -> 0;\n  default -> { yield 8; }\n};')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=19),'complete','Emit a value from a multi-line arm.','{"starter":"default -> { ___ 8; }"}','{}','[{"mode":"includes","value":"yield"}]','Value keyword.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',20,'Sealed Classes','sealed permits an exact subclass set enabling compiler-checked exhaustive pattern matching hierarchies.','sealed interface Shape permits Circle,Sq {}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=20),'complete','Restrict implementers of Shape.','{"starter":"___ interface Shape permits Circle {}"}','{}','[{"mode":"includes","value":"sealed"}]','Closed hierarchy keyword.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',21,'Pattern Matching instanceof','Test-and-bind narrows types with flow scoping removing cast boilerplate after && guards.','if (obj instanceof String s && !s.isEmpty()) use(s);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=21),'mcq','Bound variable s is usable where?','{"options":["whole class","after the pattern check","only in loops","nowhere"]}','{"answer":1}','[]','Flow scoping region.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',22,'Generic Bounds','extends bounds promise capabilities letting generic bodies call constrained methods safely.','<T extends Comparable<T>> T max(List<T> xs)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=22),'complete','Constrain T to comparable values.','{"starter":"<T ___ Comparable<T>> T pick(T a,T b)"}','{}','[{"mode":"includes","value":"extends"}]','Upper bound keyword.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',23,'Wildcards PECS','Producer Extends when reading, Consumer Super when writing — flexible signatures without raw types.','void copy(List<? extends T> src,\n          List<? super T> dst)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=23),'mcq','Reading from a producer list uses which wildcard?','{"options":["super","extends","either","none"]}','{"answer":1}','[]','PECS first half.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',24,'Generic Methods','Type parameters declared before the return type make individual methods generic inferred from call-site arguments.','static <K,V> Map<V,K> invert(Map<K,V> m)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=24),'output','Generic method params sit where relative to return type?','{"code":"static <K,V> Map<V,K> f()"}','{"answer":"before"}','[]','Modifier zone placement.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',25,'Iterable Contract','Implementing Iterable unlocks enhanced-for over your collection backed by a one-shot Iterator.','class Bag implements Iterable<String> {\n  public Iterator<String> iterator() { /*...*/ }\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=25),'complete','Enable for-each on Bag.','{"starter":"class Bag implements ___<String>"}','{}','[{"mode":"includes","value":"Iterable"}]','For-each source interface.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',26,'Comparable Natural Order','compareTo negative zero positive defines natural ordering consumed by sorted collections and Arrays.sort.','public int compareTo(User o){\n  return Integer.compare(xp, o.xp);\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=26),'output','Sign returned when this sorts before other?','{"code":"compareTo convention"}','{"answer":"negative"}','[]','Ascending direction.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',27,'Comparator Chaining','Comparator.comparing plus thenComparing compose multi-key orders and reversed() flips any segment.','Comparator.comparing(User::getName)\n  .thenComparingInt(User::getAge);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=27),'complete','Add a tie-breaking numeric key.','{"starter":"comparing(u->u.name).___(u->u.age)"}','{}','[{"mode":"regex","value":"thenComparing"}]','Tie-breaker builder.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',28,'equals hashCode Contract','Equal objects must hash equal or HashMap buckets lose entries; generate both covering identical fields.','@Override public int hashCode(){\n  return Objects.hash(id);\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=28),'mcq','Broken hashCode visibly corrupts which structures?','{"options":["ArrayList","HashMap/HashSet","LinkedList","Stack"]}','{"answer":1}','[]','Bucket lookup maps.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',29,'Checked vs Unchecked','Checked exceptions force handling of recoverable IO failures; unchecked RuntimeException flags programmer defects like NPE.','throws IOException   // checked\nIllegalStateException // unchecked')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=29),'mcq','NullPointerException belongs to which family?','{"options":["checked","error","unchecked runtime","not thrown"]}','{"answer":2}','[]','Programming bug category.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',30,'try-with-resources','AutoCloseable resources close automatically in reverse order even during exceptions deleting finally clutter.','try (var conn = ds.getConnection()) {\n  // use conn\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=30),'complete','Let the language close resources.','{"starter":"___ (var f = open()) {}"}','{}','[{"mode":"includes","value":"try"}]','Statement keyword itself.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',31,'Custom Exceptions','Domain exceptions carry typed context fields turning catches into decision points rather than string parsing.','class InsufficientFunds extends Exception {\n  public final int shortage;\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=31),'order','Order exception design steps.','{"items":["choose checked/unchecked","name the domain event","attach context fields"]}','{"order":[0,1,2]}','[]','Category, identity, data.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',32,'Assertions','assert documents internal invariants behind -ea flag; never validate external input with them since they can be disabled.','assert idx >= 0 : "underflow";')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=32),'mcq','Assertions verify which kind of claims?','{"options":["user input","internal invariants","network payloads","file formats"]}','{"answer":1}','[]','Programmer promises only.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',33,'String Pool','Literals intern into a shared pool so identical literals satisfy ==; computed strings must use equals().','String a = "ja" + "va";\na == "java" // true, pooled')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=33),'mcq','Always compare contents using which method?','{"options":["==","equals","compare","matches"]}','{"answer":1}','[]','Value equality.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',34,'Regex API','Pattern compiles once thread-safe while Matcher walks matches extracting numbered capture groups.','Pattern p = Pattern.compile("(\d+)px");\nMatcher m = p.matcher(css);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=34),'complete','Turn regex text into reusable Pattern.','{"starter":"Pattern.___(rx)"}','{}','[{"mode":"includes","value":"compile"}]','Factory name.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',35,'BigDecimal Money','Build BigDecimal from String never double, fixing scale and RoundingMode explicitly for cent-exact math.','new BigDecimal("19.99")\n  .setScale(2, RoundingMode.HALF_UP);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=35),'fix','double constructor already lost precision. Pass literal instead.','{"buggy":"new BigDecimal(19.99)"}','{}','[{"mode":"includes","value":"\"19.99\""}]','Quote the number.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',36,'Autoboxing Pitfalls','Integer caches -128..127 so == accidentally passes there; unboxing null anywhere throws NPE mid-expression.','Integer a=127,b=127; a==b; // trap')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=36),'mcq','Beyond cache range Integer==Integer compares what?','{"options":["values","references","sums","bits"]}','{"answer":1}','[]','Identity check.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',37,'Varargs','Varargs collect unlimited trailing args into arrays but must be the final parameter; beware overload ambiguity.','static int sum(int... xs){\n  return Arrays.stream(xs).sum();\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=37),'complete','Accept any number of scores.','{"starter":"static avg(double___ scores){}"}','{}','[{"mode":"includes","value":"..."}]','Three dots.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',38,'Default Methods','Interface default methods evolve APIs without breaking implementers; diamond conflicts force explicit overrides.','interface Log {\n  default void info(String m) { out(m); }\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=38),'mcq','Two conflicting inherited defaults require what?','{"options":["compiler picks first","override resolving super calls","runtime crash","reflection"]}','{"answer":1}','[]','Class must choose.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',39,'Functional Interfaces','Single-abstract-method interfaces accept lambdas; java.util.function supplies Predicate Function Supplier Consumer building blocks.','Predicate<String> empty = s -> s.isEmpty();')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=39),'complete','Type a boolean-testing lambda.','{"starter":"___<String> ok = s -> s.len > 0;"}','{}','[{"mode":"includes","value":"Predicate"}]','Boolean test SAM.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',40,'Optional','Optional chains map filter orElse replacing null-check labyrinths with declarative maybes.','Optional.ofNullable(find(id))\n  .map(User::getEmail)\n  .orElse("n/a");')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=40),'mcq','Which unwraps with a fallback value?','{"options":["get()","orElse(d)","ifPresent()","stream()"]}','{"answer":1}','[]','Safe get.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',41,'Streams Laziness','Intermediate ops build pipelines lazily; terminal ops trigger single traversal after which the stream is spent.','list.stream().filter(f).map(m).toList();')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=41),'mcq','When does filter logic execute?','{"options":["at call time","at terminal op","in parallel instantly","never"]}','{"answer":1}','[]','Lazy until consumption.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',42,'Collectors','groupingBy buckets into maps while counting toMap joining build aggregations in one terminal pass.','collect(groupingBy(User::getLang, counting()))')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=42),'complete','Count entries per group.','{"starter":"groupingBy(k, ___())"}','{}','[{"mode":"includes","value":"counting"}]','Tally collector.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',43,'Parallel Streams','parallelStream splits across the common ForkJoin pool helping large CPU-bound independent work and hurting blocking IO.','bigList.parallelStream().mapToInt(h).sum();')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=43),'mcq','Worst workload for parallel streams?','{"options":["pure CPU math","blocking network IO","stateless transforms","reductions"]}','{"answer":1}','[]','Threads parked waiting.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',44,'NIO Files Path','Path.of plus Files.writeString readString cover everyday file tasks replacing legacy File verbosity.','Path p = Path.of("a.txt");\nFiles.writeString(p, "hi");')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=44),'complete','Persist a whole string.','{"starter":"Files.___String(p, body);"}','{}','[{"mode":"includes","value":"write"}]','Opposite of readString.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',45,'Walking Trees','Files.walk streams depth-first paths; wrap in try-with-resources because lazy streams hold open directory handles.','try (var s = Files.walk(root)) {\n  s.filter(Files::isRegularFile).forEach(t);\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=45),'mcq','Why try-with-resources around walk?','{"options":["style guide","stream holds open handle","faster","compiler requires"]}','{"answer":1}','[]','Leak otherwise.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',46,'Serialization','Serializable persists field graphs; transient skips secrets and serialVersionUID pins cross-version compatibility.','transient String password;\nserialVersionUID = 1L;')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=46),'complete','Keep a field out of persisted bytes.','{"starter":"___ String password;"}','{}','[{"mode":"includes","value":"transient"}]','Skip-me modifier.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',47,'Threads Runnable','Thread wraps Runnable units; start() schedules run() on a new stack while calling run() directly stays on current thread.','new Thread(() -> work()).start();')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=47),'mcq','Calling run() directly instead of start() does what?','{"options":["spawns thread","runs on current thread","queues task","throws"]}','{"answer":1}','[]','Ordinary method call.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',48,'synchronized volatile','synchronized serializes compound access on a monitor while volatile guarantees visibility of single writes without locking.','private volatile boolean stop;\nsynchronized void add(int v) { n += v; }')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=48),'complete','Make flag writes visible across threads.','{"starter":"private ___ boolean stop;"}','{}','[{"mode":"includes","value":"volatile"}]','Visibility modifier word.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',49,'ExecutorService Futures','Executors pool threads returning Futures; submit now, get later, shutdown deterministically.','var ex = Executors.newFixedThreadPool(4);\nFuture<Integer> f = ex.submit(task);\nex.shutdown();')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=49),'complete','Retrieve completed result blocking if needed.','{"starter":"int v = f.___();"}','{}','[{"mode":"includes","value":"get"}]','One-word accessor.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',50,'JUnit Basics','@Test marks methods, Assertions.* verifies outcomes and @BeforeEach resets fixtures keeping tests isolated.','@Test void awardsXp(){\n  assertEquals(60, award(50));\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=50),'complete','Mark the method as runnable test.','{"starter":"@___\\nvoid case1() {}"}','{}','[{"mode":"includes","value":"Test"}]','Framework annotation.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',51,'Maven Lifecycle','Phases compile test package install deploy run plugin goals in order; invoking a phase runs all before it.','mvn clean verify')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=51),'mcq','Invoking package runs which earlier phase automatically?','{"options":["none","compile+test","deploy","install"]}','{"answer":1}','[]','Ordered chain.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',52,'Runnable JAR Manifest','maven-jar-plugin manifest mainClass plus shade assembly bundles dependencies into executable fat jar.','java -jar app.jar')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=52),'complete','Manifest property naming entrypoint.','{"starter":"Main-___: com.x.Main"}','{}','[{"mode":"includes","value":"Class"}]','Entrypoint key suffix.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',53,'Compact Constructor Records','Record compact constructors validate normalize args without listing fields assignments implicit.','record Range(int lo,int hi){\n Range{ if(lo>hi) throw new IllegalArgumentException(); }\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=53),'mcq','Compact constructor assigns fields?','{"options":["manually","implicitly at end","never","partially"]}','{"answer":1}','[]','Automatic tail.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',54,'Static Nested versus Inner','static nested needs no outer instance; inner carries hidden reference risking leaks in listeners.','static class Node {} vs class Inner {}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=54),'mcq','Non-static inner classes keep reference to?','{"options":["nothing","outer instance","JVM","thread"]}','{"answer":1}','[]','Leak suspect in Android.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',55,'Method Reference Kinds','Static bound unbound constructor refs replace trivial lambdas improving readability.','User::getName, this::save, ArrayList::new')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=55),'mcq','ArrayList::new is which kind?','{"options":["static","bound","constructor","unbound"]}','{"answer":2}','[]','Creates instances.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',56,'Collectors joining teeing','joining glues strings delimiter prefix suffix; teeing merges two downstream results once.','Collectors.teeing(count(),sum(),Stats::new)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=56),'complete','Merge two collector outputs.','{"starter":"Collectors.___(a,b,fn)"}','{}','[{"mode":"includes","value":"teeing"}]','Two-pipe merger.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',57,'OptionalInt Primitives','OptionalInt OptionalLong Double avoid boxing overhead on numeric empties.','stream().max().orElse(0) returns int directly')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=57),'mcq','Primitive optionals primarily save?','{"options":["lines","boxing allocation","memory leaks","imports"]}','{"answer":1}','[]','No Integer wrapper.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',58,'flatMap Flattening','flatMap maps each element to stream then merges one level deep pairing cartesian products.','files.stream().flatMap(f->lines(f)).filter(..)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=58),'output','flatMap of 3 arrays of length 2 yields size?','{"code":"flatten count question"}','{"answer":"6"}','[]','Multiply.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',59,'Downstream Collectors','groupingBy second collector aggregates per bucket counting averaging mapping nested reductions.','groupingBy(User::city,averagingInt(User::age))')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=59),'complete','Average numbers per group.','{"starter":"groupingBy(k,___(v))"}','{}','[{"mode":"includes","value":"averaging"}]','Mean collector.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',60,'Map computeIfAbsent','computeIfAbsent lazily builds bucket lists merge updates values single atomic call replacing get-null-check-put.','map.computeIfAbsent(k,x->new ArrayList<>()).add(v)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=60),'mcq','computeIfAbsent returns existing or?','{"options":["null","newly computed","throws","optional"]}','{"answer":1}','[]','Either way usable.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',61,'LinkedHashMap LRU','Access-order LinkedHashMap plus removeEldestEntry implements LRU cache ten lines overriding hook.','new LinkedHashMap<>(16,.75f,true){ removeEldest(e){return size()>100} }')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=61),'mcq','accessOrder=true reorders entries on?','{"options":["insert only","get access","timer","gc"]}','{"answer":1}','[]','Reads count.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',62,'TreeMap NavigableMap','floorKey ceilingKey headMap tailMap answer range queries sorted keeping O(log n) lookups.','tree.floorKey(timestamp) nearest event before')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=62),'complete','Greatest key <= given.','{"starter":"tree.___Key(t)"}','{}','[{"mode":"includes","value":"floor"}]','Below-or-equal finder.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',63,'PriorityQueue Comparators','Priority queue with custom comparator schedules by importance not insertion; peek O(1) poll log n.','new PriorityQueue<>((a,b)->a.due-b.due)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=63),'mcq','Default PQ orders elements how?','{"options":["insertion","natural ascending","descending","random"]}','{"answer":1}','[]','Min-heap natural.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',64,'Arrays deep Utilities','deepEquals deepHashCode handle nested arrays where shallow equals fails identity trap.','Arrays.deepEquals(grid,other)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=64),'mcq','equals() on int[][] compares?','{"options":["contents","references","lengths","sorted copies"]}','{"answer":1}','[]','Array identity.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',65,'String formatted','formatted instance method replaces static String.format readably chained after literals.','"%s scored %d".formatted(name,score)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=65),'complete','Instance-style formatting method.','{"starter":"tpl.___(args)"}','{}','[{"mode":"includes","value":"formatted"}]','Java 15 verb.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',66,'Pattern Matching switch','Switch over sealed types with patterns exhaustively binds variants compiler verifies coverage no default needed.','return switch(shape){\n case Circle c -> 2*pi*c.r;\n case Rect r -> r.w*r.h;\n};')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=66),'mcq','Missing sealed variant in pattern switch causes?','{"options":["runtime error","compile error","silent null","warning only"]}','{"answer":1}','[]','Exhaustiveness enforced.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',67,'Enum Strategy Constants','Abstract methods per constant implement strategy inside enum bodies replacing switch dispatch entirely.','enum Op { ADD{int f(int a,int b){return a+b;}}, ... abstract int f(int a,int b); }')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=67),'order','Order enum strategy setup.','{"items":["declare abstract method","implement per constant","invoke op.f(a,b)"]}','{"order":[0,1,2]}','[]','Contract, cases, call.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',68,'Recursive Generic Builders','Self-referential generic <B extends Builder<B>> lets fluent builders inherit chain methods across subclasses.','class B<T extends B<T>> { T self(){return (T)this;} }')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=68),'mcq','Recursive generics solve builder issue in?','{"options":["interfaces","subclass chains","records","arrays"]}','{"answer":1}','[]','Fluent inheritance.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',69,'Immutable Value Objects','Design tiny final classes equals hash immutable state eliminating temporal coupling bugs domain-driven core.','final Money with fields factory methods')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=69),'mcq','Immutable objects are inherently what?','{"options":["slower","thread-safe","mutable friendly","lazy"]}','{"answer":1}','[]','Share freely across threads.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',70,'List.of Unmodifiable','List.of rejects nulls mutation throwing UnsupportedOperationException; copyOf defensively snapshots caller lists.','List.copyOf(mutableList) snapshot')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=70),'mcq','List.of(mutableList) creates?','{"options":["live view","independent copy","weak ref","iterator"]}','{"answer":1}','[]','Point-in-time frozen.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',71,'Holder Idiom Singleton','Static inner holder class lazy-initializes singleton thread-safely via classloader guarantee zero locking.','private static class H{static final S I=new S();}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=71),'mcq','Holder idiom laziness relies on?','{"options":["volatile","class initialization","synchronized","double check"]}','{"answer":1}','[]','JVM loads inner lazily.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',72,'DCL volatile Correct','Double-checked locking requires volatile field else reordering publishes half-built object classic interview trap.','private volatile static S i;')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=72),'mcq','Missing volatile in DCL risks publishing?','{"options":["two instances","half-constructed object","deadlock","nothing modern always safe"]}','{"answer":1}','[]','Reordered writes visible.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',73,'invokeAll Timeouts','invokeAll(tasks,timeout) cancels stragglers collecting completed futures bounded waits dashboards.','ex.invokeAll(tasks,5,SECONDS)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=73),'complete','Method batching futures with deadline.','{"starter":"ex.___All(tasks,t,u)"}','{}','[{"mode":"includes","value":"invoke"}]','Submit-all-and-wait.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',74,'CompletableFuture Chaining','thenApply transform thenCompose flatten combine join pairs async pipelines exceptionally recovers.','cf.supplyAsync(f).thenApply(g).exceptionally(e->fallback)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=74),'complete','Recover from failed stage.','{"starter":".___ally(e->fb)"}','{}','[{"mode":"includes","value":"exception"}]','Catch-style callback.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',75,'Virtual Threads','Thread.ofVirtual per-request model millions lightweight blocking IO scales without reactive complexity Java 21.','try(var ex=Executors.newVirtualThreadPerTaskExecutor()){..}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=75),'mcq','Virtual threads shine when tasks?','{"options":["CPU-bound","block on IO frequently","GPU","tiny loops"]}','{"answer":1}','[]','Waiting majority.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',76,'CountDownLatch Gate','latch.await blocks until countDown reaches zero coordinating readiness across threads one-shot barrier.','latch=new CountDownLatch(workers); latch.countDown()')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=76),'mcq','CountDownLatch reusable after zero?','{"options":["yes reset","no one-shot","auto","via open()"]}','{"answer":1}','[]','Single gate.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',77,'Semaphore Permits','acquire release permits bounding concurrent resource users connection pools rate limiting shapes load.','sem.acquire(); try{use()}finally{sem.release()}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=77),'complete','Always release inside which block?','{"starter":"try{} ___{}"}','{}','[{"mode":"includes","value":"finally"}]','Guaranteed section.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',78,'BlockingQueue Pipeline','LinkedBlockingQueue decouples producers consumers sizing backpressure poison-pill shutdown convention standard.','queue.take() blocks until available')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=78),'mcq','Full bounded queue put does what?','{"options":["drops oldest","blocks producer","throws always","spins"]}','{"answer":1}','[]','Natural backpressure.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',79,'Files.lines Streams','Files.lines streams huge logs lazily must close via try-with-resources unlike readAllLines memory blowup.','try(var s=Files.lines(p)){s.filter(..)}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=79),'mcq','Files.lines without closing causes?','{"options":["nothing","open file handle leak","corruption","slow startup"]}','{"answer":1}','[]','Handle leak.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',80,'Path Traversal Defense','normalize plus startsWith(base) validates resolved paths stay inside sandbox blocking ../ escapes.','base.resolve(user).normalize().startsWith(base)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=80),'complete','Collapse dot segments first.','{"starter":"p.___()"}','{}','[{"mode":"includes","value":"normalize"}]','Canonicalize path.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',81,'Jackson POJO Mapping','Jackson ObjectMapper maps JSON to records via parameter names module register JavaTimeModule for Instants.','mapper.readValue(json,User.class)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=81),'complete','Deserialize JSON into class.','{"starter":"mapper.read___(json,User.class)"}','{}','[{"mode":"includes","value":"Value"}]','Opposite of writeValue.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',82,'equals Symmetry Pitfall','Inheritance breaking symmetry: base.equals(sub) true but reverse false; prefer composition or getClass checks carefully documented.','Effective Java item 10 canEqual pattern')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=82),'mcq','Classic fix for symmetric equality across hierarchy?','{"options":["instanceof both ways","composition over inheritance","transient","clone"]}','{"answer":1}','[]','Avoid subclass equality mixing.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',83,'Annotations Meta','@Retention RUNTIME keeps annotations readable reflectively @Target limits placement custom tooling markers.','@Retention(RUNTIME) @Target(METHOD) @interface Bench')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=83),'complete','Keep annotation visible via reflection.','{"starter":"@Retention(Run___)"}','{}','[{"mode":"includes","value":"RUNTIME"}]','Execution-phase retention.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',84,'Reflection Basics Cost','getClass getDeclaredMethods inspects structure bypassing generics erasure costs security manager friction use sparingly frameworks only.','for(Method m:c.getDeclaredMethods())..')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=84),'mcq','Generics info at runtime is?','{"options":["full","erased mostly","doubled","cached"]}','{"answer":1}','[]','Type erasure.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',85,'Dynamic Proxies','Proxy.newProxyInstance intercepts interface calls enabling retry logging transactions without boilerplate implementations.','Proxy.newProxyInstance(cl,new Class[]{Api.class},handler)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=85),'mcq','Dynamic proxies require target be?','{"options":["final class","interface-based","record","enum"]}','{"answer":1}','[]','JDK proxy limitation.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',86,'SLF4J Parameterized','log.info("user {} did {}",name,act) defers string building until level enabled faster than concatenation always.','log.debug("x={}",expensive()) still evaluates arg!')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=86),'mcq','Parameterized logging avoids building strings when?','{"options":["always","level disabled","errors","startup"]}','{"answer":1}','[]','Guarded formatting.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',87,'Hand-rolled Test Fakes','Interface + fake in-memory implementation beats mocking framework for clarity fast deterministic behavior tests.','class FakeRepo implements Repo{ Map storage }')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=87),'order','Order outside-in TDD loop.','{"items":["red failing test","green minimal code","refactor safely"]}','{"order":[0,1,2]}','[]','R-G-R cadence.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',88,'Coverage Meaningful','100 percent line coverage proves nothing mutation testing flips logic checking tests fail catching weak asserts.','pitest mutation testing tool')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=88),'mcq','Mutation testing measures?','{"options":["speed","test strength killing mutants","style","size"]}','{"answer":1}','[]','Survived mutant = gap.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',89,'Heap Stack Metaspace','Object heap thread stacks locals metaspace class metadata escape analysis stack-allocates scalars JIT magic understanding profiles.','-Xmx heap cap flag')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=89),'mcq','OutOfMemoryError: heap means?','{"options":["stack deep","object budget exceeded","metaspace full","disk full"]}','{"answer":1}','[]','Too many live objects.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',90,'GC Pauses Goals','Collectors trade throughput latency G1 balanced ZGC sub-ms generational picks workload-dependent measure first.','-XX:+UseZGC low-latency flag')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=90),'mcq','ZGC prioritizes?','{"options":["throughput","pause latency","heap size","compile speed"]}','{"answer":1}','[]','Stop-the-world minimal.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',91,'JMH Microbenchmarks','JMH handles warmup dead-code elimination forks measuring nanoseconds honestly never trust naive System.nanoTime benchmarks.','@Benchmark public int sum()...')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=91),'order','Order JMH pitfall defenses.','{"items":["warmup iterations","consume results blackhole","multiple forks"]}','{"order":[0,1,2]}','[]','Heat, sink, repeat.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',92,'Records Serialization Caution','Records serialize components as named fields Jackson needs parameter names flag or annotations explicit mapping stable.','@JsonProperty on canonical ctor params')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=92),'mcq','Record JSON mapping relies on?','{"options":["getters","canonical component names","fields order random","XML"]}','{"answer":1}','[]','Component names matter.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',93,'Sealed + Patterns DSL','Sealed hierarchies plus exhaustive switches model ASTs interpreters expression evaluators elegantly typed.','Expr = Num | Add(l,r) | Mul evaluation recursion')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=93),'mcq','Interpreter pattern pairs best with?','{"options":["reflection","sealed interfaces","serialization","threads"]}','{"answer":1}','[]','Closed vocabulary types.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',94,'Scoped Values Preview','ScopedValue.bind inherits immutable context per-thread replacing ThreadLocal mutability cleaner lifecycle structured concurrency friend.','ScopedValue.where(USER,ada).run(task)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=94),'mcq','ScopedValue improves on ThreadLocal by?','{"options":["mutability","immutable bounded lifetime","speed only","globals"]}','{"answer":1}','[]','Bound while running.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',95,'Structured Concurrency','StructuredTaskScope joins sibling tasks failure cancels rest treating concurrency as scoped block not fire-forget.','try(var sc=new StructuredTaskScope()){ fork..join }')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=95),'mcq','One task failing in scope does what?','{"options":["ignored","cancels siblings","retries all","waits all"]}','{"answer":1}','[]','Family cancellation.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',96,'Gradle Kotlin DSL','build.gradle.kts type-safe builds IDE completion version catalogs libs.versions.toml centralize dependency bumps shared.','dependencies{ implementation(libs.jackson) }')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=96),'mcq','Version catalogs live in which file?','{"options":["pom.xml","libs.versions.toml","settings.json","build.lock"]}','{"answer":1}','[]','TOML table format.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',97,'JLink Runtime Images','jlink assembles trimmed custom runtime containing only needed modules shrinking docker images hundreds MB to tens.','jlink --add-modules java.base,json --output rt')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=97),'mcq','jlink output is?','{"options":["jar","custom trimmed JRE","dockerfile","exe only"]}','{"answer":1}','[]','Minimal runtime image.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',98,'JShell Prototyping','jshell REPL experiments APIs verifying snippets before committing feedback loop seconds not minutes.','jshell> Stream.of(1,2).sum()')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=98),'mcq','JShell persists session state between?','{"options":["restarts","entries in session","projects","files"]}','{"answer":1}','[]','Live variables remain.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',99,'Deprecation Discipline','@Deprecated(forRemoval=true) since tag communicates migration windows javadoc replacement link guides users kindly.','@Deprecated(since="3.2",forRemoval=true)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=99),'mcq','forRemoval=true signals?','{"options":["already gone","will be removed next major","internal only","stable forever"]}','{"answer":1}','[]','Scheduled deletion.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('java',100,'Code Review Checklist','Correctness tests naming concurrency immutability API surface dependency direction review checklist culture over tools.','small PRs under 400 lines review best')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='java' AND level_num=100),'order','Order PR hygiene practices impact.','{"items":["small diffs","tests included","descriptive title","screenshots for UI"]}','{"order":[0,1,2,3]}','[]','Size gates everything else.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',1,'Syntax and Variables','let declares rebindable variables, const declares bindings that cannot be reassigned and should be your default. Names use camelCase and template literals with backticks embed expressions directly in strings.','const name = "Ada";
let score = 0;
score = score + 10;
console.log(`Player ${name} has ${score} XP`);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=1),'mcq','Which declaration prevents reassignment?','{"options":["var","let","const","static"]}','{"answer":2}','[]','It is also the recommended default.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',2,'Types and Operators','Core types are number, string, boolean, undefined, null, symbol, bigint and object. typeof inspects them loosely. Triple equals compares value and type and is preferred over double equals which coerces operands and produces famous surprises.','console.log(typeof 42);
console.log(typeof "hi");
console.log(typeof undefined);
console.log(null == undefined);
console.log(null === undefined);
console.log(1 === "1");')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=2),'output','What logs?','{"code":"console.log(1 === \"1\");"}','{"answer":"false"}','[]','Strict equality checks type too.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',3,'Conditionals','if evaluates truthiness: empty string, 0, null, undefined and NaN are falsy while everything else is truthy. switch compares with strict equality. The ternary operator returns a value from a condition making tiny decisions readable.','const hour = 14;
if (hour < 12) {
  console.log("morning");
} else if (hour < 18) {
  console.log("afternoon");
} else {
  console.log("evening");
}

const access = hour < 18 ? "open" : "closed";')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=3),'complete','Return open before 18 and closed otherwise with a ternary.','{"starter":"const access = hour < 18 ___ \"open\" ___ \"closed\";"}','{}','[{"mode":"regex","value":"\\?\\s*\"open\"\\s*:\\s*\"closed\""}]','Question mark then colon.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',4,'Loops','for counts iterations, for...of walks values of arrays and other iterables, for...in walks keys of objects, while runs until its condition fails. break exits early and continue skips one step.','for (let i = 1; i <= 3; i++) {
  console.log(i);
}

for (const fruit of ["apple", "pear"]) {
  console.log(fruit);
}

const user = { id: 7 };
for (const key in user) {
  console.log(key, user[key]);
}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=4),'fix','This loop should log apple then pear but logs indexes. Fix it.','{"buggy":"for (const fruit in [\"apple\", \"pear\"]) {\n  console.log(fruit);\n}"}','{}','[{"mode":"includes","value":"of"}]','in walks keys, of walks values.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',5,'Functions','Functions are values: declared with the keyword, assigned as expressions or written as arrows. Parameters may have defaults and rest collectors gather extra arguments into an array. Arrows inherit this from their surroundings.','function add(a, b = 10) {
  return a + b;
}

const multiply = (a, b) => a * b;

function total(first, ...rest) {
  return rest.reduce((sum, n) => sum + n, first);
}

console.log(add(5), multiply(3, 4), total(1, 2, 3));')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=5),'order','Assemble a rest-parameter totalizer.','{"items":["function total(first, ...rest) {","  return rest.reduce((sum, n) => sum + n, first);","}","console.log(total(1, 2, 3));"]}','{"order":[0,1,2,3]}','[]','Definition lines then the call.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',6,'Arrays','Arrays ship with powerful iterators: map transforms each item, filter keeps matches, reduce folds into one value and find locates the first match. slice copies sections without mutating while splice changes in place. Spread clones and merges.','const nums = [1, 2, 3, 4];
console.log(nums.map(n => n * 2));
console.log(nums.filter(n => n % 2 === 0));
console.log(nums.reduce((s, n) => s + n, 0));
console.log(nums.find(n => n > 2));
console.log([...nums, 5]);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=6),'mcq','Which method returns a NEW array with each item transformed?','{"options":["forEach","map","splice","push"]}','{"answer":1}','[]','forEach returns undefined.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',7,'Objects','Objects group related data and behavior. Shorthand assigns variables as properties, computed keys come from bracket expressions, destructuring pulls fields into locals and spread merges or overrides cleanly.','const user = { name: "Kim", xp: 420 };
const { name, xp } = user;
const key = "rank";
const updated = { ...user, [key]: "gold", xp: xp + 80 };
console.log(Object.keys(updated));
console.log(updated.rank);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=7),'output','What logs?','{"code":"const u = { name: \"Kim\", xp: 420 };\nconst { xp } = u;\nconsole.log(xp + 80);"}','{"answer":"500"}','[]','Plain arithmetic.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',8,'DOM Basics','The DOM is a live tree of nodes. querySelector finds the first match for any CSS selector, textContent safely sets text, classList toggles classes and createElement plus append build structure. Prefer safe APIs over innerHTML with untrusted strings.','const btn = document.querySelector("#go");
btn.textContent = "Start";
btn.classList.add("primary");

const li = document.createElement("li");
li.textContent = "New item";
document.querySelector("ul").append(li);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=8),'complete','Safely set the button label text.','{"starter":"const btn = document.querySelector(\"#go\");\nbtn.___ = \"Start\";"}','{}','[{"mode":"includes","value":"textContent"}]','Safer than innerHTML.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',9,'Events','addEventListener attaches handlers without clobbering others. The event object carries details like target and key. preventDefault stops native behavior such as form reload. Delegation puts one listener on a parent and inspects event.target staying efficient for changing lists.','document.querySelector("#signup").addEventListener("submit", e => {
  e.preventDefault();
  console.log("submitted");
});

document.querySelector("#list").addEventListener("click", e => {
  if (e.target.matches("li")) {
    console.log(e.target.dataset.id);
  }
});')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=9),'fix','The form reloads the page on submit. Stop that.','{"buggy":"form.addEventListener(\"submit\", e => {\n  console.log(\"submitted\");\n});"}','{}','[{"mode":"includes","value":"preventDefault"}]','Call a method on the event.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',10,'Modern JavaScript','Modules share code via import and export. fetch requests data returning promises that async and await flatten into linear looking code. Optional chaining and nullish coalescing tame missing data gracefully.','export const API = "/api/v1";

async function loadUser(id) {
  const res = await fetch(`${API}/users/${id}`);
  if (!res.ok) throw new Error("failed");
  return await res.json();
}

const theme = user.profile?.theme ?? "dark";')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=10),'order','Order an async fetch helper.','{"items":["async function loadUser(id) {","  const res = await fetch(`/api/users/${id}`);","  if (!res.ok) throw new Error(\"failed\");","  return await res.json();","}"]}','{"order":[0,1,2,3,4]}','[]','Fetch, guard, parse.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',11,'Closures','Functions remember the scope where they were defined even after it returns. Closures power private state, memoization and event handlers with memory.','function counter() {\n  let n = 0;\n  return () => ++n;\n}\nconst tick = counter();\ntick(); tick(); // 2')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=11),'output','What logs last?','{"code":"function f(){let n=0;return()=>++n}\\nconst a=f(),b=f();\\na();a();\\nconsole.log(a()+b());"}','{"answer":"3"}','[]','Two independent counts.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',12,'Scope Hoisting TDZ','var hoists as undefined across functions, let and const hoist but stay in temporal dead zone until their line. Block scoping replaces function scoping.','console.log(a); var a=1;\n// b throws ReferenceError\nlet b=2;')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=12),'mcq','Accessing a let before declaration throws what?','{"options":["TypeError","ReferenceError TDZ","undefined printed","SyntaxError"]}','{"answer":1}','[]','Temporal dead zone error class.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',13,'this Binding Rules','this depends on call site: default global, implicit object before dot, explicit call/apply/bind, new instance, arrows inherit enclosing this.','obj.fn() -> obj\nfn() -> undefined strict\nfn.call(other) -> other\narrow -> lexical')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=13),'mcq','Which function type ignores dynamic this entirely?','{"options":["method shorthand","arrow function","constructor","generator"]}','{"answer":1}','[]','Lexical this capture.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',14,'call apply bind','call and apply invoke immediately differing only in argument style while bind returns a permanent partial function with locked this.','f.call(ctx,a,b)\nf.apply(ctx,[a,b])\nconst g=f.bind(ctx,a)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=14),'complete','Invoke fn with context ctx and spread args array.','{"starter":"fn.___(ctx, args);"}','{}','[{"mode":"includes","value":"apply"}]','Array-friendly variant.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',15,'Prototypes','Objects delegate property lookups up a prototype chain. __proto__ links instances to constructor.prototype enabling shared methods.','const base={hi(){return 1}};\nconst o=Object.create(base);\no.hi(); // 1 via chain')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=15),'mcq','Property misses walk which structure?','{"options":["scope chain","prototype chain","event loop","module graph"]}','{"answer":1}','[]','Delegation path.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',16,'class Syntax','class is prototype sugar with constructor methods static members and extends super. Declarations are not hoisted like functions.','class User {\n  #id=1;\n  constructor(n){this.n=n}\n  get label(){return this.n}\n  static make(n){return new User(n)}\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=16),'complete','Expose read-only full name.','{"starter":"class U {\\n  constructor(f,l){this.f=f;this.l=l}\\n  ___ label(){return this.f+\" \"+this.l}\\n}"}','{}','[{"mode":"includes","value":"get"}]','Accessor keyword.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',17,'Private Fields','Hash prefixes enforce real privacy at language level, invisible and unreachable outside the class body unlike underscore conventions.','class Acct {\n  #balance=0;\n  deposit(v){this.#balance+=v}\n  get balance(){return this.#balance}\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=17),'fix','Privacy leaks via typo-prone underscore. Use true private field.','{"buggy":"class A {\\n  _secret=1;\\n}"}','{}','[{"mode":"regex","value":"#secret"}]','Swap symbol.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',18,'Symbols','Symbol creates unique unguessable keys avoiding collisions and powering protocol hooks like Symbol.iterator and Symbol.asyncIterator.','const id=Symbol("id");\nuser[id]=42;')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=18),'mcq','Symbol("a")===Symbol("a") evaluates to?','{"options":["true","false","throws","undefined"]}','{"answer":1}','[]','Every symbol unique.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',19,'Iterator Protocol','Objects become for...of iterable by implementing Symbol.iterator returning next() results shaped value done.','const rng={[Symbol.iterator](){let i=0;return{next:()=>({value:i,done:i++>3})}}};\n[...rng];')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=19),'complete','Name the well-known symbol key for iteration.','{"starter":"{[Symbol.___](){}}"}','{}','[{"mode":"includes","value":"iterator"}]','Lowercase i word.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',20,'Generators','function* yields lazy sequences pausing between next calls, ideal for infinite streams paginated walks and custom iterators.','function* fib(){let a=0,b=1;while(1){yield a;[a,b]=[b,a+b]}}\nfib().next().value // 0')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=20),'output','First yielded value?','{"code":"function*g(){yield 1;yield 2}\\ng().next().value"}','{"answer":"1"}','[]','Runs until first yield.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',21,'Map WeakMap','Map keys can be any type preserving insertion order while WeakMap keys garbage collect when unreferenced, ideal for private metadata caches.','const m=new Map([[1,"a"]]);\nm.set(obj,data);\nnew WeakMap().set(node,meta);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=21),'mcq','Which map allows garbage collection of node metadata?','{"options":["Map","WeakMap","Set","Record"]}','{"answer":1}','[]','Weak references.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',22,'Set WeakSet','Set stores unique values with O(1) has() making dedupe one spread away; WeakSet holds objects weakly for visited markers.','[...new Set([1,1,2])]; // [1,2]')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=22),'output','Result length after dedupe?','{"code":"[...new Set(\"aabbc\")].length"}','{"answer":"3"}','[]','Unique letters count.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',23,'Date Handling','Date stores UTC milliseconds exposing local getters. Construct from parts avoids string parsing pitfalls across timezones.','const d=new Date(2026,7,26);\nd.toISOString().slice(0,10);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=23),'mcq','Month index for August in Date constructor?','{"options":["8","7","august","1"]}','{"answer":1}','[]','Zero-based months.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',24,'Number Math Utilities','Number.isInteger EPSILON parseInt vs Number.parseInt and Math truncation helpers cover numeric guardrails without coercion surprises.','Number.isFinite(NaN) // false\nMath.trunc(-4.9) // -4')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=24),'output','Value of Math.trunc(-4.9)?','{"code":"Math.trunc(-4.9)"}','{"answer":"-4"}','[]','Chop toward zero.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',25,'JSON Deep','stringify skips undefined and functions, pretty-prints with indent arg, parse reviver transforms during load, toJSON customizes output.','JSON.stringify({a:undefined,b:1}); // {"b":1}\nJSON.stringify(d,null,2);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=25),'mcq','How does stringify treat undefined properties?','{"options":["null","omitted","\"undefined\"","throws"]}','{"answer":1}','[]','Silent drop.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',26,'Custom Errors','Subclass Error setting name and capturing stack; instanceof checks enable precise catch handling instead of message sniffing.','class PaymentError extends Error {\n  constructor(m){super(m);this.name="PaymentError"}\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=26),'complete','Tag the subclass for reliable detection.','{"starter":"this.___=\"PaymentError\";"}','{}','[{"mode":"includes","value":"name"}]','Identity property.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',27,'Promise Combinators','Promise.all fails fast, allSettled never rejects returning statuses, race settles first and any resolves first success.','await Promise.allSettled([p1,p2])\nawait Promise.any([f1,s2]) // s2')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=27),'mcq','Which waits for every input regardless of rejection?','{"options":["all","race","any","allSettled"]}','{"answer":3}','[]','Reports fulfilled and rejected both.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',28,'Async Iteration','for await consumes async generators streaming chunks sequentially, pairing with Symbol.asyncIterator for paginated APIs.','for await (const page of pages()) {\n  render(page);\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=28),'complete','Consume each yielded page asynchronously.','{"starter":"___ (const p of pages()) {}"}','{}','[{"mode":"regex","value":"for\\s+await"}]','Two keywords.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',29,'fetch Options','Second argument configures method headers body credentials and signal. JSON bodies need explicit content-type since fetch guesses nothing.','fetch(u,{method:"POST",headers:{"Content-Type":"application/json"},body:JSON.stringify(x),credentials:"include"})')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=29),'fix','Server receives no JSON header. Add it.','{"buggy":"fetch(u,{method:\"POST\",body:JSON.stringify(x)})"}','{}','[{"mode":"includes","value":"Content-Type"}]','Headers object entry.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',30,'FormData Uploads','FormData serializes fields plus File blobs letting browsers set correct multipart boundaries automatically when passed as fetch body.','const fd=new FormData(form);\nfd.append("file",input.files[0]);\nawait fetch("/up",{method:"POST",body:fd});')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=30),'mcq','Passing FormData directly as body sets which header?','{"options":["none needed","application/json","text/csv","octet-stream forced manually"]}','{"answer":0}','[]','Browser handles multipart boundary.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',31,'AbortController','signal cancels in-flight fetches enabling timeouts and race-free UI updates when users navigate quickly.','const c=new AbortController();\nsetTimeout(()=>c.abort(),5000);\nawait fetch(u,{signal:c.signal});')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=31),'complete','Wire cancellation into the request.','{"starter":"await fetch(u,{signal:c.___});"}','{}','[{"mode":"includes","value":"signal"}]','Controller exposes one.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',32,'URL URLSearchParams','URL parses safely including searchParams get/set while URLSearchParams builds query strings with encoding handled.','new URL("https://x.io/p?a=1").searchParams.get("a"); // "1"')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=32),'output','Extracted param value?','{"code":"new URL(\"https://x.io/?tag=css\").searchParams.get(\"tag\")"}','{"answer":"css"}','[]','After equals sign.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',33,'Web Storage','localStorage persists per origin forever, sessionStorage dies with the tab, both store strings only so objects need JSON round trips.','localStorage.setItem("theme","dark");\nJSON.parse(localStorage.getItem("stats")||"{}");')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=33),'mcq','Storage values are always which type?','{"options":["JSON","strings","binary","numbers"]}','{"answer":1}','[]','Serialize your own objects.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',34,'Cookies via JS','document.cookie writes semicolon delimited pairs but HttpOnly cookies stay JS-invisible by design protecting tokens from XSS.','document.cookie="pref=a; SameSite=Strict; Secure";')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=34),'fix','This cookie is readable by any injected script. Add protection flag.','{"buggy":"document.cookie=\"t=abc\""}','{}','[{"mode":"includes","value":"HttpOnly"}]','Though JS cannot set it, servers must — note intent.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',35,'History pushState','history.pushState swaps URL without reload enabling SPA routing while popstate fires on back navigation restoring app view state.','history.pushState({}, "", "/duel");\nonpopstate=e=>render(e.state);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=35),'mcq','Which event fires on browser back after pushState?','{"options":["navigate","hashchange","popstate","unload"]}','{"answer":2}','[]','State popped off stack.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',36,'IntersectionObserver','IO reports element visibility efficiently replacing scroll math for lazy loading reveal animations and infinite lists.','new IO(es=>{\n  if(es[0].isIntersecting) loadMore();\n}).observe(sentinel);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=36),'output','Which boolean property signals visibility?','{"code":"entry.is???ing"}','{"answer":"Intersect"}','[]','Overlapping viewport.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',37,'MutationObserver','MutationObserver watches DOM subtrees for attribute childList or text changes batching microtasks, useful for third-party widget sync.','new MO(muts=>sync(muts)).observe(el,{childList:true});')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=37),'mcq','Which option tracks added or removed children?','{"options":["attributes:true","childList:true","subtree only","characterData"]}','{"answer":1}','[]','About nodes, not attrs.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',38,'requestAnimationFrame Loops','rAF syncs drawing to display refresh canceling cleanly and pausing in background tabs, the correct loop for canvas and physics.','function loop(t){draw(t);requestAnimationFrame(loop)}\nrequestAnimationFrame(loop);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=38),'complete','Keep the animation self-scheduling.','{"starter":"function loop(t){draw(t);requestAnimationFrame(___)}"}','{}','[{"mode":"includes","value":"loop"}]','Recurse by name.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',39,'Debounce Pattern','Debounce delays execution until quiet for wait ms collapsing bursts like keystrokes into one trailing call.','function debounce(fn,ms){let t;return(...a)=>{clearTimeout(t);t=setTimeout(()=>fn(...a),ms)}}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=39),'output','Calls at 0ms 10ms 20ms, wait 100ms. How many run?','{"code":"debounced burst of 3 rapid calls"}','{"answer":"1"}','[]','Only after silence.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',40,'Throttle Pattern','Throttle guarantees at most one run per interval keeping scroll handlers responsive without starving updates.','function throttle(fn,ms){let ok=true;return(...a)=>{if(!ok)return;ok=false;setTimeout(()=>ok=true,ms);fn(...a)}}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=40),'mcq','Throttle versus debounce key difference?','{"options":["throttle waits for silence","throttle runs periodically during bursts","identical","throttle slower"]}','{"answer":1}','[]','Fixed cadence.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',41,'Event Loop Ordering','Sync code then microtasks (promises) drain fully before each macrotask (timers IO). Predict order to debug flaky async assertions.','setTimeout(()=>log(4));\nPromise.resolve().then(()=>log(2));\nlog(1); // 1 2 4')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=41),'output','Logs order 1,2,4 — which ran between?','{"code":"microtask between macrotasks?"}','{"answer":"promise callback"}','[]','Drains before timers.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',42,'Dynamic Import','import() returns a promise chunking code on demand shrinking initial bundles for routes and heavy editors.','const mod=await import("./editor.js");')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=42),'complete','Load module lazily at runtime.','{"starter":"const m=await ___(\"./heavy.js\");"}','{}','[{"mode":"includes","value":"import("}]','Function form of keyword.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',43,'structuredClone','Native deep clone handles nested objects Maps Dates and cycles where JSON tricks fail, losing only functions and DOM nodes.','structuredClone({d:new Date(),s:new Set([1])});')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=43),'mcq','Which survives structuredClone?','{"options":["functions","DOM nodes","Date objects","class methods bound"]}','{"answer":2}','[]','Time value copies fine.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',44,'Intl Formatting','Intl.NumberFormat and DateTimeFormat localize currency percent and dates declaratively respecting locale without libraries.','new Intl.NumberFormat("de-DE",{style:"currency",currency:"EUR"}).format(5); // 5,00 €')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=44),'output','US currency format of 5 dollars shows which symbol?','{"code":"Intl.NumberFormat(\"en-US\",{style:\"currency\",currency:\"USD\"})"}','{"answer":"$"}','[]','Leading dollar sign.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',45,'Web Workers Intro','Workers run scripts off-thread messaging via postMessage, no DOM access, ideal for parsing hashing heavy math without jank.','const w=new Worker("/calc.js");\nw.postMessage(bigArray);\nw.onmessage=e=>render(e.data);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=45),'mcq','Which API can workers NOT touch?','{"options":["fetch","indexedDB","DOM","crypto.subtle"]}','{"answer":2}','[]','They live off the main document.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',46,'Canvas 2D Basics','getContext("2d") draws paths fills gradients with save restore guarding transform state between frames.','ctx.fillStyle="#2563eb";\nctx.beginPath();\nctx.arc(50,50,20,0,Math.PI*2);\nctx.fill();')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=46),'complete','Close the arc into a circle path before filling.','{"starter":"ctx.beginPath();\\nctx.arc(50,50,20,0,Math.PI*2);\\nctx.___();\\nctx.fill();"}','{}','[{"mode":"includes","value":"closePath"}]','Connects ends.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',47,'Drag and Drop API','draggable items fire dragstart dragover drop; dataTransfer shuttles payloads and dropEffect communicates allowed actions.','el.draggable=true;\nel.addEventListener("dragstart",e=>e.dataTransfer.setData("text/plain",el.id));\ntarget.addEventListener("dragover",e=>e.preventDefault());')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=47),'mcq','Without preventing which event drops never land?','{"options":["dragstart","dragenter","dragover","dragend"]}','{"answer":2}','[]','Default blocks hovering acceptance.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',48,'Clipboard API','navigator.clipboard writeText/readText requires secure context and user gesture, wrapping paste actions and copy buttons cleanly.','await navigator.clipboard.writeText(code);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=48),'complete','Copy snippet text to clipboard.','{"starter":"await navigator.clipboard.___Text(code);"}','{}','[{"mode":"includes","value":"write"}]','Opposite of read.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',49,'matchMedia in JS','matchMedia returns live MediaQueryList driving theme sync chart re-layout and reduced motion respect from JavaScript side.','const dark=matchMedia("(prefers-color-scheme: dark)");\ndark.addEventListener("change",rerender);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=49),'mcq','Which object method registers media change listeners?','{"options":["onchange attr only","addEventListener","watchMedia","subscribe"]}','{"answer":1}','[]','Standard listener API.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',50,'Module Patterns Recap','ES modules give singletons with static imports, namespaces via * as, re-export barrels and side-effect imports for CSS-like registration.','export * from "./utils.js";\nimport "./polyfills.js";\nimport * as UI from "./ui.js";')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=50),'order','Order bundle strategy from fastest startup to richest feature.','{"items":["static imports only","dynamic import on route","dynamic + prefetch idle"]}','{"order":[0,1,2]}','[]','Ship less now, load more later.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',51,'Circular Imports','Cycles expose partial exports; hoisted functions survive, top-level consts hit TDZ.','break cycles via third module')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=51),'mcq','What survives circular imports?','{"options":["const bindings","function declarations","class extends","let init"]}','{"answer":1}','[]','Hoisting wins.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',52,'Event Emitter','on/emit registry decouples producers from consumers.','bus.on("xp",fn); bus.emit("xp",50)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=52),'complete','Publish an event.','{"starter":"bus.___(\"xp\",50)"}','{}','[{"mode":"includes","value":"emit"}]','Fire keyword.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',53,'Pub/Sub Topics','Topics route messages so senders never know receivers.','channel-based messaging')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=53),'mcq','Pub/sub decouples via?','{"options":["inheritance","topics","proxies","interfaces"]}','{"answer":1}','[]','Named channels.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',54,'Module Singletons','One module instance per realm; exported state is shared global state.','export const counter={n:0}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=54),'mcq','Instances per page of a module?','{"options":["one","per importer","two","many"]}','{"answer":0}','[]','Cached evaluation.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',55,'Factory Functions','Plain-object factories avoid this pitfalls; classes suit polymorphism.','const mk=(n)=>({hi(){return n}})')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=55),'mcq','Factories dodge which class hazard?','{"options":["methods","this binding","fields","getters"]}','{"answer":1}','[]','Dynamic this trap.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',56,'Proxy Reflect','Proxy traps get/set powering reactivity; Reflect preserves defaults.','new Proxy(t,{get(t,k){return Reflect.get(t,k)}})')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=56),'complete','Forward default get.','{"starter":"Reflect.___(t,k)"}','{}','[{"mode":"includes","value":"get"}]','Mirror method.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',57,'WeakRef','WeakRef references objects without blocking GC; cleanup callbacks are hints only.','r=new WeakRef(o); r.deref()')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=57),'mcq','Finalization callbacks are safe for?','{"options":["business logic","cleanup hints","payments","auth"]}','{"answer":1}','[]','No timing guarantee.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',58,'Tagged Templates','Tag fns receive strings plus values enabling DSLs and escaping.','sql`SELECT ${col}` -> sql(strings,...vals)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=58),'complete','Attach a tag function.','{"starter":"___`hello ${n}`"}','{}','[{"mode":"includes","value":"tag"}]','Prefix fn name.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',59,'Intl.Collator','Locale-correct fast sorting with sensitivity options.','["a","ä"].sort(new Intl.Collator("de").compare)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=59),'mcq','Collator beats localeCompare chains in?','{"options":["readability only","performance","nothing","safety"]}','{"answer":1}','[]','Reusable comparator.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',60,'BigInt','Arbitrary integers; never mix with Number or JSON.stringify directly.','10n+20n===30n')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=60),'mcq','BigInt+Number yields?','{"options":["NaN","TypeError","Infinity","coercion"]}','{"answer":1}','[]','No mixing.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',61,'Typed Arrays DataView','ArrayBuffer views; DataView reads mixed-endian offsets explicitly.','new DataView(buf).getInt32(0,true)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=61),'complete','Force little-endian read.','{"starter":"getInt32(0,___)"}','{}','[{"mode":"includes","value":"true"}]','Endian flag.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',62,'Blob and File','Blob wraps bytes with type; File adds name/date; slice enables chunked uploads.','blob.slice(0,1024)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=62),'complete','Cut first kilobyte.','{"starter":"blob.___(0,1024)"}','{}','[{"mode":"includes","value":"slice"}]','Array-like cut.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',63,'Promise File Reads','file.text()/arrayBuffer() promise APIs replace FileReader events.','await file.text()')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=63),'mcq','Modern reads return?','{"options":["callbacks","promises","sync values","streams only"]}','{"answer":1}','[]','Await them.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',64,'fetch Streams','res.body streams chunks progressively for progress UIs.','for await(const c of res.body){n+=c.length}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=64),'complete','Async-iterate the body.','{"starter":"for ___(const c of res.body)"}','{}','[{"mode":"includes","value":"await"}]','Two keywords.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',65,'WebSocket Client','Persistent duplex socket; readyState 1 means OPEN.','ws.onmessage=e=>handle(e.data)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=65),'mcq','OPEN readyState equals?','{"options":["0","1","2","3"]}','{"answer":1}','[]','Connecting=0.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',66,'SSE EventSource','Server push with auto-reconnect via Last-Event-ID resume.','es.addEventListener("notif",h)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=66),'mcq','SSE resumes using header?','{"options":["Resume-From","Last-Event-ID","Cursor","Offset"]}','{"answer":1}','[]','Built-in cursor.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',67,'Transferables','Second postMessage arg moves ArrayBuffer ownership zero-copy.','w.postMessage(buf,[buf])')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=67),'mcq','After transfer sender buffer is?','{"options":["copied","detached","shared","cloned"]}','{"answer":1}','[]','Ownership moved.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',68,'SharedArrayBuffer Gating','Requires COOP+COEP cross-origin isolation headers.','Atomics.wait(sab,0)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=68),'mcq','SAB needs headers?','{"options":["CSP","COOP+COEP","HSTS","CORS *"]}','{"answer":1}','[]','Isolation pair.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',69,'IndexedDB Basics','Versioned stores via transactions; wrap promises once.','tx.objectStore("kv").get(k)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=69),'order','Order IDB steps.','{"items":["open db","transaction","store","request"]}','{"order":[0,1,2,3]}','[]','Nested handles.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',70,'Cache API','Stores Response pairs keyed by Request inside Service Workers or pages.','cache.put(req,res.clone())')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=70),'mcq','Cache stores full?','{"options":["strings","Responses","JSON","blobs"]}','{"answer":1}','[]','Response objects.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',71,'Notification Permission','Ask within user gesture after positive signal, not page load.','if(await Notification.requestPermission()==="granted")..')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=71),'mcq','Best ask timing?','{"options":["load","after action","every visit","random"]}','{"answer":1}','[]','Earn consent.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',72,'Geolocation Promisified','Wrap callback API adding timeout maximumAge options.','getCurrentPosition(ok,err,{timeout:5000})')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=72),'complete','Cap wait time key.','{"starter":"{timeout:5000,maximumAge}"}','{}','[{"mode":"includes","value":"timeout"}]','Ms cap.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',73,'Hash Routing','hashchange drives renders working from file:// without server rewrites.','addEventListener("hashchange",render)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=73),'complete','Listen fragment changes.','{"starter":"addEventListener(\"___\",render)"}','{}','[{"mode":"includes","value":"hashchange"}]','Fragment event.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',74,'Custom Events detail','CustomEvent.detail carries payloads; bubbles composed cross shadow boundaries.','new CustomEvent("save",{detail:d,bubbles:true})')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=74),'complete','Payload property.','{"starter":"{___:d}"}','{}','[{"mode":"includes","value":"detail"}]','Carrier key.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',75,'stopPropagation Family','Capture down, bubble up; stopImmediatePropagation also skips same-node listeners queued later.','el.addEventListener(t,h,{capture:true})')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=75),'mcq','stopImmediatePropagation additionally stops?','{"options":["parents","same-node later handlers","defaults","capture"]}','{"answer":1}','[]','Same node queue.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',76,'Passive Listeners','passive:true promises no preventDefault unblocking scroll threads on touch.','addEventListener("scroll",h,{passive:true})')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=76),'mcq','Passive handlers must not call?','{"options":["stopPropagation","preventDefault","stopImmediate","target"]}','{"answer":1}','[]','No cancellation.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',77,'Keyboard Activation','Custom widgets honor Enter and Space mapping to click for a11y parity.','if(k==="Enter"||k===" ") act()')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=77),'complete','Second activation key name.','{"starter":"k===\"___\""}','{}','[{"mode":"includes","value":"Space"}]','Spacebar.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',78,'Roving Tabindex','Composite widgets keep exactly one tab stop; arrows move focus updating tabindex flags.','cur.tabIndex=0; others=-1')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=78),'mcq','Roving tabindex total tab stops?','{"options":["per row","one","all","none"]}','{"answer":1}','[]','Single entry.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',79,'ARIA Live Regions','aria-live polite/assertive announces DOM updates to screen readers.','sr.textContent=msg // role=status parent')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=79),'mcq','role=status implies which live level?','{"options":["off","polite","assertive","rude"]}','{"answer":1}','[]','Gentle announce.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',80,'Global Error Hooks','window.onerror plus unhandledrejection feed error trackers with stack context.','addEventListener("unhandledrejection",e=>log(e.reason))')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=80),'complete','Catch stray promise rejections.','{"starter":"addEventListener(\"___\",h)"}','{}','[{"mode":"includes","value":"unhandledrejection"}]','No-catch event.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',81,'Async Try Boundaries','await inside try catches rejections; top-level await needs modules; never swallow silently.','try{await f()}catch(e){report(e)}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=81),'mcq','Un-caught await rejection becomes?','{"options":["warning","rejected promise crash path","silent","retry"]}','{"answer":1}','[]','Unhandledrejection.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',82,'Exponential Backoff','Retry delay doubling with jitter prevents thundering herds on flaky networks.','delay=Math.min(cap,base*2**attempt)+rand')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=82),'order','Order retry loop steps.','{"items":["attempt call","on failure sleep backoff","jitter add","give up after cap"]}','{"order":[0,1,2,3]}','[]','Try, wait, wiggle, bail.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',83,'Circuit Breaker Mini','After N failures open circuit failing fast until cooldown then half-open probe.','state: closed|open|half-open')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=83),'mcq','Half-open state purpose?','{"options":["permanent off","probe recovery","full traffic","logging only"]}','{"answer":1}','[]','Test if healed.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',84,'Feature Flags Loader','Remote flags gate features enabling instant kill switches and gradual rollouts by cohort hash.','flags.dark ?? defaultFlags.dark')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=84),'mcq','Kill switch value flips what?','{"options":["build","runtime behavior","deploy","DNS"]}','{"answer":1}','[]','Instant off without deploy.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',85,'import.meta.env','Bundlers inject build-time env into import.meta.env keeping secrets server-side only.','if(import.meta.env.DEV) debugOn()')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=85),'mcq','import.meta.env values are baked when?','{"options":["runtime","build time","request time","never"]}','{"answer":1}','[]','Compile substitution.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',86,'performance.mark measure','User timing marks segments surfacing in DevTools performance panel flame charts.','performance.measure("parse",s,e)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=86),'complete','Record duration between marks.','{"starter":"performance.___(name,a,b)"}','{}','[{"mode":"includes","value":"measure"}]','Span recorder.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',87,'Long Task Observer','PerformanceObserver entryTypes longtask exposes >50ms main-thread stalls guiding splitting work.','new PerformanceObserver(cb).observe({type:"longtask",buffered:true})')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=87),'mcq','Long task threshold is?','{"options":["16ms","50ms","200ms","1s"]}','{"answer":1}','[]','Frame budget exceeded x3.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',88,'Memory Leak Culprits','Forgotten timers listeners closures holding DOM grow heap; cleanup on teardown or WeakRef.','clearInterval(t); abort(); remove()')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=88),'order','Order leak prevention at unmount.','{"items":["clear timers","remove listeners","abort fetches"]}','{"order":[0,1,2]}','[]','Clock, wires, network.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',89,'requestIdleCallback','Idle callbacks run background work post-paint with deadline budget preserving responsiveness.','requestIdleCallback(fn,{timeout:2000})')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=89),'mcq','Idle callback receives?','{"options":["element","deadline","event","error"]}','{"answer":1}','[]','Time remaining object.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',90,'Microtask Queue','queueMicrotask schedules before next macrotask enabling atomic async ordering tricks.','queueMicrotask(()=>flush())')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=90),'mcq','Microtasks drain when?','{"options":["next frame","after current task before render","yearly","on click"]}','{"answer":1}','[]','Between tasks.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',91,'Deep Equality','Recursive key comparison handling arrays dates NaN sets; production libs battle edge cases.','JSON compare fails on undefined keys order')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=91),'mcq','JSON.stringify equality fails on?','{"options":["numbers","key order + undefined","strings","booleans"]}','{"answer":1}','[]','Serialization gaps.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',92,'Immutability Patterns','Spread clones shallow; Object.freeze guards top level; structuredClone deep copies including cycles.','const next={...state,items:[...state.items,x]}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=92),'mcq','Spread copy depth is?','{"options":["deep one level","shallow one level","two levels","infinite"]}','{"answer":1}','[]','Nested refs shared.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',93,'Currying pipe','Curried fns compose left-right pipelines point-free readable transforms.','const pipe=(...f)=>x=>f.reduce((v,fn)=>fn(v),x)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=93),'complete','Reduce direction for pipe order left-to-right.','{"starter":"f.reduce((v,fn)=>fn(v),___)"}','{}','[{"mode":"includes","value":"x"}]','Seed value param.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',94,'Generic Memoize','WeakMap-by-args memo caches pure calls trading memory for speed keyed on serialized args.','memo=new Map(); hit=cache.get(key)??compute()')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=94),'mcq','Memoization requires functions be?','{"options":["async","pure","large","recursive"]}','{"answer":1}','[]','Same input same output.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',95,'Tree-shaking Exports','Side-effect-free ESM named exports let bundlers drop dead code; package sideEffects:false declares it.','export function used(){} // unused fn dropped')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=95),'mcq','Tree shaking works best with?','{"options":["commonjs require","named ESM exports","default mega-export","globals"]}','{"answer":1}','[]','Static analyzable imports.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',96,'Islands Hydration Idea','Ship static HTML hydrate interactive widgets individually cutting JS cost per page dramatically.','data-island components hydrate on idle/visible')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=96),'order','Order island hydration triggers cheapest first.','{"items":["idle","visible","interaction"]}','{"order":[0,1,2]}','[]','Idle, seen, touched.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',97,'Canvas Delta Time','Animate using elapsed dt not frame counts keeping speed identical across refresh rates.','y+=vy*dt; raf=requestAnimationFrame(loop)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=97),'mcq','Delta-time fixes what artifact?','{"options":["colors","speed varies by FPS","memory","input lag"]}','{"answer":1}','[]','144Hz vs 60Hz.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',98,'Autosave Drafts','Debounced localStorage writes plus revision stamps restore unsent work after crashes.','save=debounce(()=>ls.setItem(k,v),800)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=98),'complete','Persist draft under key.','{"starter":"ls.___Item(k,v)"}','{}','[{"mode":"includes","value":"set"}]','Storage setter.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',99,'Optimistic UI Rollback','Update UI instantly revert on server failure with toast restoring prior snapshot from closure.','$el.classList.add(pending); rollback=snapshot')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=99),'order','Order optimistic flow.','{"items":["snapshot state","apply UI now","POST server","rollback on fail"]}','{"order":[0,1,2,3]}','[]','Save, paint, send, undo.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('javascript',100,'Vanilla Test Harness','node:test or tiny assert module runs unit tests in CI without frameworks keeping zero-dep ethos.','node --test tests/*.test.mjs')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='javascript' AND level_num=100),'order','Order test cycle.','{"items":["arrange inputs","act call fn","assert output"]}','{"order":[0,1,2]}','[]','AAA pattern.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',1,'Hello Kotlin and Variables','Kotlin is concise and null safe running on the JVM. fun declares functions, val is read only, var is mutable, and the compiler infers types. String templates embed expressions with dollar signs.','fun main() {
    val name = "Ada"
    var score = 10
    score += 5
    println("Score for $name is ${score * 10}")
}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=1),'mcq','Which keyword declares a read-only variable?','{"options":["var","val","let","final"]}','{"answer":1}','[]','Sounds like value.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',2,'Basic Types','Numbers, booleans, chars and strings exist as Int, Double, Boolean, Char and String. Everything is an object with useful helpers and conversions are explicit through toInt, toDouble and toString.','val count: Int = 3
val ratio = 2.5
val label = "items"
val big = count.toDouble() * ratio
println(big)
println(label.uppercase())')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=2),'output','What prints?','{"code":"val count = 3\nval ratio = 2.5\nprintln(count.toDouble() * ratio)"}','{"answer":"7.5"}','[]','Simple multiplication.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',3,'Conditionals and When','if is an expression returning values. when matches one value against many patterns and can operate with or without a subject replacing long else-if chains elegantly. Range checks with in keep branches tight.','val temp = 30
val mood = if (temp > 25) "hot" else "fine"
println(mood)

val code = 404
when (code) {
    200 -> println("OK")
    in 400..499 -> println("client error")
    else -> println("other")
}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=3),'complete','Use when to report client error for any 4xx code.','{"starter":"when (code) {\n    200 -> println(\"OK\")\n    ___ -> println(\"client error\")\n    else -> println(\"other\")\n}"}','{}','[{"mode":"regex","value":"in\\s*400\\.\\.499"}]','Range check with in and two dots.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',4,'Loops and Ranges','Ranges with .. until downTo and step drive for loops while while and repeat cover other cases. Indices come from collection.indices for when you truly need the counter.','for (i in 1..5) print(i)
println()
for (i in 10 downTo 2 step 3) print(i)
println()
val langs = arrayOf("kt", "js")
for (i in langs.indices) println("$i=${langs[i]}")')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=4),'fix','Should print even numbers from 10 down to 2. Fix the range.','{"buggy":"for (i in 2..10 step 2) print(i)"}','{}','[{"mode":"includes","value":"downTo"}]','A direction keyword is missing.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',5,'Functions','Functions take typed parameters, may declare defaults and named arguments at call sites, and single expression bodies skip braces using equals. vararg collects unlimited positional arguments.','fun greet(name: String, greeting: String = "Hello") = "$greeting, $name!"

fun sum(vararg numbers: Int): Int {
    return numbers.sum()
}

fun main() {
    println(greet("Kim"))
    println(sum(1, 2, 3))
}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=5),'order','Assemble a greeting function with a default argument.','{"items":["fun greet(name: String, greeting: String = \"Hello\") =","\"$greeting, $name!\"","","println(greet(\"Kim\"))"]}','{"order":[0,1,2,3]}','[]','Signature then expression body then call.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',6,'Null Safety','Types hold no null unless marked with question mark. Safe call chains only when non-null, elvis provides fallbacks and double bang throws deliberately. This kills whole bug categories at compile time.','var nickname: String? = null
println(nickname?.length ?: 0)
nickname = "ace"
println(nickname?.uppercase())
val sure: String = nickname ?: "guest"')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=6),'mcq','nickname is String? and currently null. What does nickname?.length ?: 0 evaluate to?','{"options":["null","0","throws NPE","undefined"]}','{"answer":1}','[]','Elvis catches the null.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',7,'Collections','listOf and mapOf create immutable collections while mutableListOf grows. Functional workers filter map and forEach chain naturally and sets deduplicate automatically.','val scores = listOf(90, 55, 78)
println(scores.filter { it >= 70 })
println(scores.map { it / 10 })
val mutable = mutableListOf("a")
mutable.add("b")
val unique = setOf(1, 1, 2)
println(unique.size)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=7),'output','What prints?','{"code":"val unique = setOf(1, 1, 2)\nprintln(unique.size)"}','{"answer":"2"}','[]','Sets deduplicate.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',8,'Classes','Classes declare properties right in the primary constructor and init blocks validate construction. Properties expose accessors automatically and visibility modifiers lock down internals.','class User(val username: String, var xp: Int = 0) {
    init {
        require(username.isNotBlank())
    }
    fun levelUp(amount: Int) {
        xp += amount
    }
}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=8),'complete','Validate that username is not blank inside init using require.','{"starter":"class User(val username: String) {\n    init {\n        ___\n    }\n}"}','{}','[{"mode":"regex","value":"require\\s*\\(\\s*username\\.(isNotBlank|isNotEmpty)\\(\\)\\s*\\)"}]','require(condition) throws IllegalArgumentException.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',9,'Data Classes and Inheritance','data generates equals hashCode toString and copy automatically. Classes are final by default so open permits subclassing, override replaces behavior and sealed hierarchies restrict variants.','data class Point(val x: Int, val y: Int)

open class Animal { open fun sound() = "..." }
class Dog : Animal() { override fun sound() = "woof" }

fun main() {
    println(Point(1, 2).copy(y = 9))
    println(Dog().sound())
}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=9),'fix','Dog overrides sound but will not compile. Fix the Animal declaration.','{"buggy":"class Animal { open fun sound() = \"...\" }\nclass Dog : Animal() { override fun sound() = \"woof\" }"}','{}','[{"mode":"regex","value":"open class Animal"}]','Classes are final by default.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',10,'Lambdas and Scope Functions','Lambdas are literals of function types with it as the implicit single parameter. Trailing closure syntax reads like a sentence and scope functions like let run and apply configure objects fluently.','val evens = (1..10).filter { it % 2 == 0 }
println(evens)

val user = User("ada").apply {
    xp = 100
}
user.let { println(it.xp) }')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=10),'order','Order fluent configuration with apply.','{"items":["val user = User(\"ada\").apply {","    xp = 100","}","user.let { println(it.xp) }"]}','{"order":[0,1,2,3]}','[]','Configure inside, consume after.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',11,'String Helpers','Kotlin strings chain helpers like orEmpty take drop replaceFirstChar keeping null-safety while transforming display text.','val tag = raw.orEmpty().take(12)\nprintln(label.replaceFirstChar { it.uppercase() })')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=11),'complete','Return empty string when receiver is null.','{"starter":"val safe = raw.___()"}','{}','[{"mode":"includes","value":"orEmpty"}]','Null-to-blank helper.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',12,'Destructuring Declarations','Data classes and Pairs decompose into val components in one statement via componentN functions.','val (x,y) = point\nval (name,_,score) = row')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=12),'output','Underscore slot does what in destructuring?','{"code":"val (name,_,age) = row"}','{"answer":"skips value"}','[]','Placeholder ignore.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',13,'infix Functions','Single-parameter member or extension functions marked infix read like sentences without dots or parentheses.','infix fun Int.pow(n:Int):Int{var r=1;repeat(n){r*=this};return r}\n2 pow 8')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=13),'complete','Declare dot-free call style.','{"starter":"___ fun Int.pow(n: Int)"}','{}','[{"mode":"includes","value":"infix"}]','Sentence-style keyword.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',14,'Operator Overloading','operator plus minus contains get map custom operators to types keeping DSLs natural while staying typed.','operator fun Money.plus(o:Money)=Money(cents+o.cents)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=14),'mcq','Which keyword unlocks operator definitions?','{"options":["override","operator","inline","sealed"]}','{"answer":1}','[]','Explicit intent marker.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',15,'Extension Functions','Extensions add functions to foreign types compiled as static calls, the backbone of idiomatic Kotlin APIs without inheritance.','fun String.shout() = uppercase()+"!"\n"hi".shout()')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=15),'complete','Add a helper onto String from outside.','{"starter":"fun String.___() = trim()"}','{}','[{"mode":"includes","value":"shout"}]','Name your new member.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',16,'Extension Properties','Extension properties attach computed getters to existing types though they cannot hold backing fields.','val String.wordCount get() = split(" ").size')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=16),'mcq','Extension properties cannot contain what?','{"options":["getters","backing fields","types","nullability"]}','{"answer":1}','[]','No storage attached.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',17,'Generics out Variance','out marks producers covariant so List<Dog> works where List<Animal> expected because it only outputs T.','interface Producer<out T> { fun next(): T }')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=17),'complete','Mark a read-only producing type.','{"starter":"interface Source<___ T>"}','{}','[{"mode":"includes","value":"out"}]','PECS producer side.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',18,'Generics in Variance','in marks consumers contravariant accepting supertypes since the generic only receives T values.','interface Sink<in T> { fun put(item:T) }')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=18),'complete','Mark write-only consumer type.','{"starter":"interface Sink<___ T>"}','{}','[{"mode":"includes","value":"in"}]','Consumer keyword letter.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',19,'Star Projections','Star * accepts unknown generics when type irrelevant trading member access for flexibility on legacy APIs.','fun count(list: List<*>) = list.size')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=19),'output','What does List<*> elements type as?','{"code":"star projection element type?"}','{"answer":"any?"}','[]','Top nullable type.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',20,'object Singletons','object declares thread-safe singletons with lazy initialization replacing Java static utility classes.','object Config {\n  val appName = "CodeQuest"\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=20),'mcq','object instances initialize when?','{"options":["eagerly at start","lazily on first access","manually","never"]}','{"answer":1}','[]','First-touch timing.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',21,'companion Factories','companion blocks host class-level members acting like statics with named factory constructors improving call-site readability.','class User private constructor(val name:String){\n  companion object {\n    fun guest() = User("guest")\n  }\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=21),'complete','Host class-level factory inside class.','{"starter":"class U {\\n  ___ object { fun guest(): U? = null }\\n}"}','{}','[{"mode":"includes","value":"companion"}]','Paired-with keyword.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',22,'Anonymous Objects','object expressions implement interfaces inline for one-off listeners without declaring throwaway classes.','btn.onClick = object : Clickable {\n  override fun click() = close()\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=22),'complete','Implement interface expression inline.','{"starter":"val c = object ___ Clickable {...}"}','{}','[{"mode":"includes","value":":"}]','Colon follows object keyword.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',23,'lateinit','lateinit promises var injection before use for frameworks throwing clear UninitializedPropertyAccess instead of null checks.','lateinit var repo: Repo')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=23),'mcq','lateinit applies to which kinds?','{"options":["val nullable","var non-null primitives excluded","any property","only Int"]}','{"answer":1}','[]','Mutable reference types only.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',24,'lazy Delegation','by lazy computes once on first read with optional thread-safety modes, ideal for expensive view setup.','val heavy by lazy(LazyThreadSafetyMode.PUBLICATION) { load() }')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=24),'complete','Delegate first-access computation.','{"starter":"val data ___ lazy { load() }"}','{}','[{"mode":"includes","value":"by"}]','Delegation keyword.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',25,'observable vetoable','Delegates.observable fires callbacks after changes while vetoable can reject them returning false to cancel.','var hp by vetoable(100){_,new-> new>=0}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=25),'mcq','Which delegate may cancel an assignment?','{"options":["observable","vetoable","lateinit","lazy"]}','{"answer":1}','[]','Can say no.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',26,'Interface by Delegation','by implements delegation pattern in one line forwarding interface methods to a wrapped instance.','class TrackedList(inner:List<Int>) : List<Int> by inner')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=26),'complete','Forward interface implementation.','{"starter":"class A(b:B): Iface ___ b"}','{}','[{"mode":"includes","value":"by"}]','Same delegation keyword.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',27,'inline Functions','inline copies lambda bodies into call sites eliminating object allocation overhead for tiny hot-path higher-order functions.','inline fun repeatTwice(block:()->Unit){block();block()}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=27),'mcq','Inlining primarily saves which cost?','{"options":["memory leaks","lambda allocation","CPU cycles only","compile time"]}','{"answer":1}','[]','Function-object overhead.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',28,'reified Types','reified keeps generic types alive inside inline functions enabling checks like filterIsInstance without passing KClass.','inline fun <reified T> Gson.parse(j:String):T')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=28),'complete','Preserve erased generic at runtime.','{"starter":"inline fun <___ T> from(json:String):T"}','{}','[{"mode":"includes","value":"reified"}]','Materialize keyword.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',29,'typealias','typealias names long function or generic types improving signatures readability with zero runtime cost.','typealias Handler<T> = (T, Throwable?) -> Unit')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=29),'complete','Give a functional type a friendly alias.','{"starter":"___ Click = (Int,Int) -> Unit"}','{}','[{"mode":"includes","value":"typealias"}]','Two-word declaration keyword.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',30,'Sealed Classes States','Sealed hierarchies model UI states exhaustively letting when branches prove completeness without else.','sealed class UiState {\n  object Loading: UiState()\n  data class Ready(val d:String):UiState()\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=30),'mcq','Exhaustive when over sealed type needs which clause?','{"options":["else mandatory","none if covered","default required","catch"]}','{"answer":1}','[]','Compiler proves coverage.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',31,'Sealed Interfaces','Sealed interfaces permit multiple inheritance across hierarchy leaves combining state modeling with shared behavior contracts.','sealed interface Result\ndata class Ok(val v:Int): Result')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=31),'complete','Declare restricted interface hierarchy.','{"starter":"___ interface Event permits Click,Key"}','{}','[{"mode":"includes","value":"sealed"}]','Closed vocabulary word.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',32,'Enums With Members','Enum entries carry properties and methods turning magic strings into typed domains with behavior per constant.','enum class Lang(val ext:String){\n  PY("py"), JS("js");\n  fun file(n:String)=n+"."+ext\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=32),'complete','Attach metadata to every entry.','{"starter":"enum class Lang(___ ext:String){...}"}','{}','[{"mode":"includes","value":"val"}]','Property keyword in ctor.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',33,'Smart Casts','Compiler narrows checked types automatically after is guards removing explicit casts for stable vals.','if (x is String && x.length>0) println(x.uppercase())')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=33),'output','After is check, x usable as String without cast?','{"code":"smart cast question"}','{"answer":"yes"}','[]','Flow-sensitive typing.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',34,'require check error','Standard preconditions fail fast with descriptive exceptions replacing manual if-throw boilerplate.','require(name.isNotBlank()){"blank name"}\ncheck(state=="open"){"closed"}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=34),'complete','Validate caller-supplied argument.','{"starter":"___(age>=0){\"negative age\"}"}','{}','[{"mode":"includes","value":"require"}]','Argument precondition fn.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',35,'tailrec','tailrec lets compiler convert self-tail-calls into loops preventing stack overflow on deep recursion.','tailrec fun find(t:Node?,k:String):Node?{\n  if(t==null||t.key==k)return t\n  return find(t.next,k)\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=35),'complete','Enable loop-conversion optimization.','{"starter":"___ fun walk(n:Int):Int"}','{}','[{"mode":"includes","value":"tailrec"}]','Tail recursion keyword.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',36,'groupBy partition associate','Collection transforms bucket split and index data declaratively collapsing nested loop bookkeeping.','$users.groupBy { it.city }\n$users.associateBy { it.id }')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=36),'complete','Build id-keyed lookup map.','{"starter":"users.___By { it.id }"}','{}','[{"mode":"regex","value":"associate"}]','Map-building verb pair.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',37,'zip chunked windowed','zip pairs collections chunked slices fixed sizes windowed slides overlapping views powering streak detection diffs.','pairs = names zip scores\nwindows = scores.windowed(3)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=37),'output','windowed(2,step:1) over [1,2,3] yields how many windows?','{"code":"sliding window count"}','{"answer":"2"}','[]','Size minus one plus one.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',38,'Sequences Lazy Pipelines','asSequence makes chains lazy element-by-element avoiding intermediate lists on large sets short-circuiting early.','nums.asSequence().map(f).filter(g).take(5).toList()')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=38),'mcq','Sequence pipelines evaluate when?','{"options":["immediately","per terminal operation","at definition","never"]}','{"answer":1}','[]','Pull-driven lazily.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',39,'sortedWith compareBy','sortedWith composes multi-key comparators via compareBy with thenBy descending via compareByDescending.','users.sortedWith(compareBy({it.city},{-it.age}))')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=39),'complete','Sort descending numerically inline.','{"starter":"compareByDescending { it.xp }"}','{}','[{"mode":"includes","value":"Descending"}]','Reverse suffix.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',40,'Read-Only Views','List return types promise immutability but callers may downcast; defensive copies or builders guarantee true safety.','fun grades(): List<Int> = _grades.toList()')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=40),'mcq','Read-only List guarantees what exactly?','{"options":["deep immutability","no mutation through this interface","thread safety","frozen memory"]}','{"answer":1}','[]','View versus copy distinction.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',41,'filterIsInstance Reified','filterIsInstance leverages reified generics selecting subtype elements cleanly from mixed collections.','$mixed.filterIsInstance<Admin>()')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=41),'output','Which inline modifier makes this possible?','{"code":"reified requires ___ functions"}','{"answer":"inline"}','[]','Bytecode-copying keyword.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',42,'Scope Functions Compared','let runs on null-checked value run configures returns result with applies returns receiver choose by what you need back.','$u?.let { save(it); it.id }\n$user.apply { xp = 0 }')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=42),'order','Order scope functions by returned value type.','{"items":["run returns the block result","apply returns the receiver itself","also returns the receiver after a side effect"]}','{"order":[0,1,2]}','[]','Result vs receiver semantics.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',43,'takeIf takeUnless','takeIf returns receiver when predicate passes else null chaining guard clauses into fluent pipelines.','val adult = age.takeIf { it >= 18 } ?: return')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=43),'complete','Keep value only when condition holds.','{"starter":"input.take___ { it.isValid }"}','{}','[{"mode":"regex","value":"takeIf|takeUnless"}]','Conditional keeper pair.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',44,'File IO java.nio','Kotlin extensions on java.nio File readText writeText useLines stream files without loading whole contents.','File("big.log").useLines { lines -> lines.count() }')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=44),'complete','Stream file lines lazily closing after.','{"starter":"file.___Lines { l -> l.count() }"}','{}','[{"mode":"includes","value":"use"}]','Auto-close streaming helper.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',45,'when Without Subject','Subject-less when chains boolean conditions acting as expressive switch-replacement if/else ladders.','when {\n  score>=90 -> grade="A"\n  score>=75 -> grade="B"\n  else -> grade="C"\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=45),'mcq','Subjectless when replaces which construct?','{"options":["for loop","try/catch","if-else chain","while"]}','{"answer":2}','[]','Conditional ladder.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',46,'Backtick Identifiers','Backticks allow spaces keywords or Java method names interop smoothing awkward API boundaries.','fun `test loads user`() {}\nu.`default`()')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=46),'mcq','Backticks enable identifiers containing what?','{"options":["numbers only","spaces and keywords","emoji","unicode only"]}','{"answer":1}','[]','Test-name superpowers.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',47,'componentN Customization','Defining operator componentN enables destructuring on any class not just data classes.','operator fun component1() = x\nval (a,b)=pairLike')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=47),'complete','Name the operator enabling first destructured slot.','{"starter":"operator fun ___1()"}','{}','[{"mode":"includes","value":"component"}]','Positional accessor prefix.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',48,'copy Named Args','Data class copy clones changing select fields through named arguments making state variants one-liners.','$p2 = p.copy(y = 9)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=48),'output','copy() with no arguments produces what?','{"code":"identical clone question"}','{"answer":"equal copy"}','[]','Faithful duplicate.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',49,'value Classes','value class wraps single primitive erasing wrapper at runtime giving type-safe IDs with zero allocation overhead.','@JvmInline value class UserId(val raw:String)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=49),'mcq','Value classes require how many stored properties?','{"options":["zero","exactly one","two","unlimited"]}','{"answer":1}','[]','Single-field constraint.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',50,'Coroutines First Steps','suspend functions pause without blocking threads; launch starts jobs async returns awaitable results structured by scopes.','scope.launch { val u = async { api() }.await(); show(u) }')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=50),'complete','Start concurrent awaitable work.','{"starter":"val job = ___ { fetch() }"}','{}','[{"mode":"includes","value":"async"}]','Awaitable builder.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',51,'Sealed UI States','Model every screen state as sealed hierarchy rendering exhaustively no impossible states compile enforced.','sealed class ProfileUi{object Loading;data class Data(u);data class Err(e)}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=51),'mcq','Adding a new state forces updates where?','{"options":["nowhere","every exhaustive when","runtime","tests only"]}','{"answer":1}','[]','Compiler finds them.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',52,'Result Type Wrappers','Custom Result<T,E> or kotlin.Result models failure in types instead of exceptions across boundaries.','runCatching { api() }.fold(onSuccess,onFailure)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=52),'complete','Catch-and-wrap helper name.','{"starter":"___Catching { risky() }"}','{}','[{"mode":"includes","value":"run"}]','Run plus catching.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',53,'Arrow Either Taste','Either<L,R) left error right success functional error handling library taste optional stdlib-first mindset.','either.bind() chains safely (library)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=53),'mcq','kotlin stdlib offers which builtin result wrapper?','{"options":["Either","Result","Try","Maybe"]}','{"answer":1}','[]','runCatching returns it.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',54,'Inline Value Classes IDs','UserId(value class) distinct types zero runtime cost whole bug classes erased at compile.','@JvmInline value class OrderId(val v:Long)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=54),'mcq','Passing OrderId where UserId expected?','{"options":["compiles","compile error","runtime cast","auto convert"]}','{"answer":1}','[]','Distinct types.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',55,'Context Receivers Preview','context(Db,Log) declarations share multiple receivers implicitly experimental feature tracked carefully production caution.','context(Log) fun log() = info("hi")')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=55),'mcq','Context receivers status?','{"options":["stable since 1.0","experimental feature","deprecated","JVM only removed"]}','{"answer":1}','[]','KeepExperimental flag.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',56,'Delegation Patterns Real','Repository delegating caching layer by interface composition swap behaviors config-driven without code change.','class Api(cache:Caching): Caching by cache')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=56),'order','Order delegation setup.','{"items":["define interface","wrap implementation","delegate by keyword","override extras"]}','{"order":[0,1,2,3]}','[]','Contract wrap forward extend.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',57,'Dsl Markers','@DslMarker prevents scope leakage nested builders type-safe gradle-like DSLs compile guarded.','@DslMarker annotation class HtmlDsl')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=57),'mcq','DslMarker blocks what?','{"options":["all nesting","implicit outer receiver access","strings","nulls"]}','{"answer":1}','[]','Wrong-scope mistakes.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',58,'Type-safe Builders HTML','buildString + builders or kotlinx.html generate markup compile-checked tags attributes typed.','html { body { p { +"hi" } } }')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=58),'mcq','Typed builders eliminate which bug class?','{"options":["typos in tag names","network errors","memory leaks","races"]}','{"answer":0}','[]','Compiler is the linter.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',59,'Flow Cold Streams','Flow cold starts per collector buffer conflate debounce operators transform async pipelines declaratively.','flow{emit(1)}.debounce(300).collect{..}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=59),'mcq','Cold flow emits when?','{"options":["defined","collected","scheduled","instantly"]}','{"answer":1}','[]','On demand.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',60,'StateFlow SharedFlow','StateFlow keeps latest value UIs SharedFan broadcasts events replay semantics choose deliberately documented.','MutableStateFlow(ui); MutableSharedFlow<Event>()')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=60),'mcq','Which replays history buffer to late subscribers?','{"options":["StateFlow","SharedFlow replay","LazyFlow","SeqFlow"]}','{"answer":1}','[]','Configurable replay.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',61,'Coroutine Scopes Lifecycle','viewModelScope lifecycleScope auto-cancel structured concurrency leak-free tie jobs to owner lifetime always.','viewModelScope.launch { load() } // cancelled onClear')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=61),'mcq','Cancellation propagates how?','{"options":["never","cooperatively via checks","force kill thread","only errors"]}','{"answer":1}','[]','EnsureActive points.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',62,'suspend Everywhere Correct','suspend marks call chain not threads blocking calls inside suspend still block use Dispatchers.IO bridge legacy.','withContext(Dispatchers.IO){ fileRead() }')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=62),'complete','Shift work off main dispatcher.','{"starter":"withContext(Dispatchers.___)"}','{}','[{"mode":"includes","value":"IO"}]','Blocking-friendly pool.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',63,'select Expression Channels','select picks first ready channel/deferred multiplexing races timeouts elegant concurrent patterns.','select { chA.onReceive{..} timeout.onAwait{..} }')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=63),'mcq','select resolves when?','{"options":["all ready","first ready clause","never","random order all"]}','{"answer":1}','[]','Winner takes it.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',64,'Channels vs Flow','Channels hot point-to-point each value one consumer Flow cold multi-caster streams pick topology first.','Channel(RENDEZVOUS) sender meets receiver')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=64),'mcq','Channel values consumed by?','{"options":["all subscribers","exactly one receiver","nobody","compiler"]}','{"answer":1}','[]','Handoff semantics.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',65,'Ktor Client Requests','Ktor client install ContentNegotiation json request get post typed responses multiplatform friendly.','client.get<User>("https://x/u/1")')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=65),'complete','Install JSON plugin module name.','{"starter":"install(___) { json() }"}','{}','[{"mode":"includes","value":"ContentNegotiation"}]','Serialization negotiator.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',66,'Exposed ORM Taste','Exposed table objects query DSL type-safe SQL select users where clauses compile checked schema sync.','Users.select { Users.id eq 5 }.single()')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=66),'mcq','Exposed queries are checked when?','{"options":["runtime SQL string","compile time DSL","never","by DB driver"]}','{"answer":1}','[]','Kotlin compiler validates.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',67,'Gradle Version Catalogs','libs.versions.toml centralize dependency coordinates multi-module bumps single line shared platforms BOM alignment.','[versions]\nkotlin="2.0"')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=67),'complete','Catalog filename extension.','{"starter":"libs.versions.___"}','{}','[{"mode":"includes","value":"toml"}]','INI-like format.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',68,'Multiplatform Expect Actual','expect fun declarations platform actual implementations iOS JVM browser shared logic native UI.','expect fun platform(): String')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=68),'complete','Keyword declaring cross-platform contract.','{"starter":"___ fun now(): Long"}','{}','[{"mode":"includes","value":"expect"}]','Paired with actual.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',69,'KDoc Conventions','KDoc markdown [links] resolve params documented IDE hover docs published dokka generation discipline.','/** Calculates XP [bonus] applied */')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=69),'mcq','KDoc parameter reference syntax.','{"options":["param(name)","[name]","@name","{{name}}"]}','{"answer":1}','[]','Bracketed links.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',70,'Detekt Static Analysis','Detekt ruleset catches complexity smells naming enforcing thresholds CI gate baseline existing debt managed.','detekt baseline --baseline.xml workflow')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=70),'mcq','Baseline file purpose mirrors?','{"options":["docs","grandfathered known issues","benchmarks","licenses"]}','{"answer":1}','[]','Freeze old debt count.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',71,'Konsist Architecture Tests','Architecture tests assert layers cannot import upward package rules executable keeping boundaries honest automatically.',' Konsist test: classes in ui never import data..')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=71),'mcq','Architecture tests protect?','{"options":["speed","layer boundaries","style","licenses"]}','{"answer":1}','[]','Dependency direction.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',72,'Value Object Validation Init','require in init centralizes invariant construction impossible-invalid instances never exist fail fast.','init { require(age>=0) }')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=72),'complete','Constructor-time guard function.','{"starter":"___(age > 0)"}','{}','[{"mode":"includes","value":"require"}]','Argument check.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',73,'Companion Constants Idiom','const val primitives compile-time inlined companion val objects lazy appropriate placement matters bytecode.','companion object { const val MAX=100 }')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=73),'mcq','const val restricted to which types?','{"options":["any","primitives+String","collections","nullable"]}','{"answer":1}','[]','Compile-time known only.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',74,'Data Class Pitfalls','Data classes with mutable var arrays break equals stability prefer immutable vals lists copy-on-write.','data class User(val tags:List<String>) not MutableList')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=74),'mcq','Mutable data-class fields corrupt which generated members?','{"options":["toString","hashCode stability","copy","componentN"]}','{"answer":1}','[]','Hash changes silently.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',75,'Operator Conventions DSL Math','plus contains rangeTo invoke conventions letting domain types feel native arithmetic collections syntax sugar tasteful.','operator fun Money.compareTo(o)=cents compareTo o.cents')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=75),'complete','Enable `in` checks operator name.','{"starter":"operator fun ___(item:Item)"}','{}','[{"mode":"includes","value":"contains"}]','Membership fn.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',76,'Tail Call Loops Choice','tailrec converts self-recursion loop JVM lacks TCO deep trees parsers safe stack usage verified compile error if not tail.','tailrec fun walk(n,acc):Int=if(n==0)acc else walk(n-1,acc+n)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=76),'mcq','Non-tail recursion marked tailrec causes?','{"options":["silent loop","compile warning/error","crash","slower ok"]}','{"answer":1}','[]','Compiler refuses.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',77,'Sequence Short Circuit','first{} on sequence stops upstream early infinite generators feasible lazy pull model wins huge datasets.','infinite.asSequence().map(f).first{pred}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=77),'mcq','Sequence map executes per?','{"options":["whole collection","element pulled","batch","terminal only once total"]}','{"answer":1}','[]','Element-wise laziness.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',78,'Grouping Windowed Stats','chunked windowed reduce statistical rolling averages moving windows analytics pure stdlib.','scores.windowed(7).map{it.average()}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=78),'complete','Weekly rolling average window size.','{"starter":"windowed(___).map(it.average())"}','{}','[{"mode":"includes","value":"7"}]','Days in week.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',79,'Deep Recursion Sequences','generateSequence seed infinite lazy sequences replacing recursion stacks stateful iteration clean termination conditions explicit.','generateSequence(seed){next(it)}.takeWhile{pred}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=79),'complete','Infinite sequence builder fn.','{"starter":"___Sequence(seed){next(it)}"}','{}','[{"mode":"includes","value":"generate"}]','Factory keyword.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',80,'Contracts Contracts Contracts','contracts{} enable smart-cast after custom checks standard library pattern own helpers benefit requires opt-in flag.','contract { returns() implies (x!=null) }')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=80),'mcq','Contracts currently require?','{"options":["nothing","opt-in compiler flag","paid license","JVM 21"]}','{"answer":1}','[]','Experimental gate.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',81,'Multiplatform Resources','compose resources strings images shared expect actual localization keys typed accessors generated resource ids compile checked.','Res.string.app_name typed accessor')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=81),'mcq','Generated resource access prevents?','{"options":["missing key typos","network calls","layout bugs","memory leaks"]}','{"answer":0}','[]','Compile-time existence.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',82,'Coroutines Testing runTest','runTest virtual time skips delays instantly deterministic scheduler testing timing logic seconds become ms.','runTest { advanceTimeBy(5000) }')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=82),'mcq','runTest virtual clock benefits?','{"options":["realism","fast deterministic delay tests","pretty output","coverage"]}','{"answer":1}','[]','Skip waiting.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',83,'Turbine Flow Testing','Turbine awaits emissions asserting ordered flow events readable stream tests awaitItem assert eq.','turbine.awaitItem() == ExpectedState.Ready')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=83),'mcq','Turbine asserts flows as?','{"options":["JSON","ordered item sequences","SQL","regex"]}','{"answer":1}','[]','Event-by-event.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',84,'MockK Relaxed Kotlin','MockK every relaxed mocks kotlin final classes coroutines support idiomatic verify capture slots.','coEvery { repo.find(any()) } returns user')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=84),'mcq','MockK handles which members natively?','{"options":["only open","final + suspend","interfaces only","none"]}','{"answer":1}','[]','Kotlin-default friendly.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',85,'Kover Coverage Gate','Kover coverage reports verify rules block branch thresholds failing builds under budget quality visible trend.','koverVerify { minimumBranch(80) }')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=85),'complete','Coverage flavor counting both paths.','{"starter":"minimum___(80)"}','{}','[{"mode":"includes","value":"Branch"}]','Decision coverage.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',86,'Compose State Hoisting','State hoisting stateless composables parameter-in lambda-out previewable testable recomposition predictable architecture.','Counter(count, onIncrement = vm::inc)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=86),'order','Order unidirectional data loop.','{"items":["UI renders state","user event","lambda up to VM","new state down"]}','{"order":[0,1,2,3]}','[]','Down state up events.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',87,'remember derivedStateOf','remember caches computation derivedStateOf recalculates only deps changing recomposition minimization perf tools recount.','val done by remember{derivedStateOf{items.all{it.done}}}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=87),'mcq','derivedStateOf reduces?','{"options":["battery drain app code lines","recomposition scope","APK size","imports"]}','{"answer":1}','[]','Fewer invalidations.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',88,'LaunchedEffect Keys','Keys restart effects correctly missing keys cause stale closures bugs rememberUpdatedState for latest lambda capture.','LaunchedEffect(userId){load(userId)}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=88),'mcq','Wrong effect key causes?','{"options":["crash","stale data shown","rebuild","lint only"]}','{"answer":1}','[]','Old closure captured.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',89,'KSP Codegen Plugins','KSP compile-time codegen Room serialization injectors faster than kapt reflection avoided generation explicit.','@Entity class User @Dao interface UserDao')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=89),'mcq','KSP versus kapt speed?','{"options":["slower","significantly faster","same","depends OS"]}','{"answer":1}','[]','Direct symbol processing.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',90,'GraalVM Native Kotlin','Native image AOT Kotlin works caveats reflection config coroutines supported start ms CLI/serverless fit.','native-image -Ob serverless target')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=90),'mcq','Native image biggest win?','{"options":["syntax","startup time memory","typesafety","multiplatform UI"]}','{"answer":1}','[]','Milliseconds boot.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',91,'Ktor Server Routes','Ktor server routing get post extension handlers pipeline auth plugin install location typed routes modern microservices.','routing{ get("/u/{id}") { call.respond(..) } }')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=91),'complete','Path parameter token braces.','{"starter":"get(\"/u/{id}\") -> ___"}','{}','[{"mode":"includes","value":"call.parameters"}]','Access helper.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',92,'Exposed Transactions Blocks','transaction {} scopes connection rollback on exception nesting manual newSuspendedTransaction async patterns correct unit-of-work.','transaction { Users.insert {...} }')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=92),'mcq','Exception inside transaction block does what?','{"options":["partial save","rolls back everything","commits partial","hangs"]}','{"answer":1}','[]','Atomicity default.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',93,'Kotlinx Serialization JsonNames','@SerialName maps wire names ignoreUnknownKeys tolerant upgrades coerce input values lenient parsing robust APIs.','Json { ignoreUnknownKeys = true }')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=93),'complete','Setting ignoring unexpected fields.','{"starter":"ignoreUnknown___ = true"}','{}','[{"mode":"includes","value":"Keys"}]','Plural suffix.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',94,'Sealed Config Loading','Sealed config result parse env files typed loading fail-fast startup clear errors config-as-code reviewed versioned.','sealed interface Cfg{ data class Ok(v):Cfg; object Bad:Cfg }')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=94),'mcq','Config parse failures should surface?','{"options":["at first use","at startup immediately","never log","after deploy day"]}','{"answer":1}','[]','Crash early loudly.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',95,'Feature Module Gradle','Convention plugins share build logic feature modules :feature:duel api-only boundaries implementation vs api dependencies explicit graph fast.','implementation(libs.bundles.compose)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=95),'mcq','api vs implementation visibility difference?','{"options":["none","api leaks to consumers","implementation faster compile exposed","reverse"]}','{"answer":1}','[]','Transitive exposure.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',96,'Benchmark Macrobenchmark','Macrobenchmark measures real startup scroll jank frame stats regression gates perf budgets enforced CI devices farm.','StartupTimingMetric capture report')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=96),'mcq','Frame timing metric watches?','{"options":["CPU temp","jank percentiles","battery","apk size"]}','{"answer":1}','[]','Smoothness numbers.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',97,'Kotlin Logging Micro-idiom','KotlinLogging logger extension property lazy named per file minimal noise structured MDC context when needed.','private val log = KotlinLogging.logger {}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=97),'complete','Logger factory trailing block.','{"starter":"logger ___"}','{}','[{"mode":"includes","value":"{}"}]','Empty braces idiom.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',98,'Nullability at Boundaries','Parse do not validate: map raw DTO nullable fields into validated non-null domain at edge interior code null-free guaranteed.','dto.toDomain() throws BadShape early')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=98),'mcq','Boundary mapping strategy called?','{"options":["validate later","parse dont validate","null everywhere","trust input"]}','{"answer":1}','[]','Fail at edge.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',99,'Idiomatic Review Checklist','Expressions over statements vals default single-expression functions scope funcs sparingly named args clarity list codified team wiki.','readability review culture doc')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=99),'order','Order PR readability priorities.','{"items":["correct","clear intent","idiomatic","clever"]}','{"order":[0,1,2,3]}','[]','Clever ranks last always.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('kotlin',100,'Stay Current Releases','Kotlin release cadence 2.x language K2 compiler speed follow blog adopt stable features deliberately canary personal projects first.','blog -> alpha -> stable adoption ladder')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='kotlin' AND level_num=100),'order','Order adoption risk ladder.','{"items":["canary personal","beta side project","stable production"]}','{"order":[0,1,2]}','[]','Risk ascending environments.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',1,'Syntax and Output','PHP files mix markup with blocks opened by <?php. Statements end with semicolons. echo prints output, double quoted strings interpolate variables while single quotes stay literal and the dot joins strings.','<?php
$name = "World";
echo "Hello $name\n";
echo ''Literal $name'' . "\n";
?>
<p>Done.</p>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=1),'mcq','Which quoting interpolates variables?','{"options":["single quotes","double quotes","backticks","neither"]}','{"answer":1}','[]','Single quotes stay literal.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',2,'Variables and Types','Dollar signs start every variable. Types are dynamic with helpful inspectors like is_int and gettype. Arrays deserve their own lesson and arrive shortly.','<?php
$age = 30;
$price = 19.99;
$active = true;
echo gettype($age) . "\n";
echo is_string($price) ? "yes" : "no";
echo "\nTotal: " . ($price * 2);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=2),'output','What prints?','{"code":"$price = 19.99;\necho \"Total: \" . ($price * 2);"}','{"answer":"Total: 39.98"}','[]','Include the label text.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',3,'Conditionals','Standard if elseif and else work as expected. switch handles multi-way branches. PHP 8 added match, a compact expression returning the first arm that matches strictly.','<?php
$score = 77;
if ($score >= 90) {
    echo "A";
} elseif ($score >= 75) {
    echo "B";
}

$lang = "php";
echo match($lang) {
    "php" => "server side",
    default => "unknown",
};')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=3),'complete','Use match to classify php as server side.','{"starter":"echo ___($lang) {\n    \"php\" => \"server side\",\n    default => \"unknown\",\n};"}','{}','[{"mode":"regex","value":"match\\s*\\(\\s*\\$lang\\s*\\)"}]','The keyword takes the subject in parentheses.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',4,'Loops','for counts, while guards, foreach walks arrays with optional key and value which is the idiomatic PHP choice most of the time.','<?php
for ($i = 1; $i <= 3; $i++) {
    echo $i;
}
echo "\n";

$stack = ["html" => 90, "sql" => 70];
foreach ($stack as $lang => $score) {
    echo "$lang=$score\n";
}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=4),'fix','Foreach should print lang=score pairs but concatenates them without separator. Fix the echo line.','{"buggy":"foreach ($stack as $lang => $score) {\n    echo $lang $score;\n}"}','{}','[{"mode":"regex","value":"echo.*\\$lang.*[.=].*\\$score"}]','Join both variables with dot or interpolation.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',5,'Functions','function declares reusable blocks with optional default parameters and declared return types. Arrow functions capture outer scope automatically making tiny transforms painless.','<?php
function add(int $a, int $b = 5): int {
    return $a + $b;
}

$multiplier = 3;
$scale = fn($n) => $n * $multiplier;

echo add(2);
echo $scale(4);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=5),'order','Assemble a typed addition helper.','{"items":["function add(int $a, int $b = 5): int {","    return $a + $b;","}","echo add(2);"]}','{"order":[0,1,2,3]}','[]','Signature, body, call.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',6,'Arrays','PHP arrays are ordered maps doing double duty as lists and dictionaries. count sizes them, sort reorders values, array_map transforms and empty square brackets append.','<?php
$langs = ["php", "sql"];
$langs[] = "js";
echo count($langs);
$user = ["name" => "Ada"];
echo $user["name"];
$doubled = array_map(fn($n) => $n * 2, [1, 2, 3]);
print_r($doubled);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=6),'mcq','How do you append js to array langs?','{"options":["langs[] = \"js\";","$langs[] = \"js\";","add($langs, \"js\");","$langs += \"js\";"]}','{"answer":1}','[]','Empty brackets push.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',7,'Forms and Superglobals','Superglobals arrive prepopulated: GET holds query parameters and POST holds request bodies. Never trust them: validate and escape with htmlspecialchars before rendering to stop XSS.','<?php
$name = $_GET["name"] ?? "guest";
echo "Hi " . htmlspecialchars($name, ENT_QUOTES);

if ($_SERVER["REQUEST_METHOD"] === "POST") {
    $email = filter_var($_POST["email"] ?? "", FILTER_VALIDATE_EMAIL);
    echo $email ? "valid" : "invalid";
}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=7),'output','URL is page.php?name=Ada. What prints before escaping concerns?','{"code":"$name = $_GET[\"name\"] ?? \"guest\";\necho \"Hi \" . $name;"}','{"answer":"Hi Ada"}','[]','Query param fills the blank.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',8,'String Functions','The standard library is rich: strlen measures, substr slices, str_replace swaps, explode splits into arrays, implode joins back and sprintf formats precisely.','<?php
$s = trim("  Gamified Learning  ");
echo strtoupper(str_replace(" ", "-", $s));
$parts = explode(",", "a,b,c");
echo implode(" | ", $parts);
echo sprintf("%s scored %05d", "Ada", 42);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=8),'complete','Join parts back together with a pipe separator.','{"starter":"$parts = explode(\",\", \"a,b,c\");\necho ___(\" | \", $parts);"}','{}','[{"mode":"includes","value":"implode"}]','Opposite of explode.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',9,'Sessions','Sessions persist data across requests keyed by a cookie. Call session_start before output then read and write SESSION. Unset specific keys or destroy everything at logout and always send hardened cookie flags.','<?php
session_start([
    "cookie_httponly" => true,
    "cookie_secure" => true,
    "cookie_samesite" => "Strict",
]);
$_SESSION["visits"] = ($_SESSION["visits"] ?? 0) + 1;
session_regenerate_id(true);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=9),'fix','Sessions leak to JavaScript and travel over plain http. Harden all three cookie flags.','{"buggy":"session_start([\n]);"}','{}','[{"mode":"includes","value":"cookie_httponly"},{"mode":"includes","value":"cookie_secure"},{"mode":"includes","value":"cookie_samesite"}]','Three options belong in the options array.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',10,'OOP Basics','Classes bundle state and behavior. Properties can be promoted straight from constructor parameters. new constructs instances, arrow accesses members and dollar-this refers to the object itself.','<?php
class Lesson {
    public function __construct(private string $title) {}
    public function title(): string {
        return $this->title;
    }
}
$l = new Lesson("OOP");
echo $l->title();')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=10),'order','Assemble a minimal class usage flow.','{"items":["class Lesson {","    public function __construct(private string $title) {}","}","$l = new Lesson(\"OOP\");","echo $l->title();"]}','{"order":[0,1,2,3,4]}','[]','Define, construct, read.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',11,'Null Coalescing and Spaceship','?? returns left when set and non-null collapsing isset chains; spaceship compares returning -1, 0 or 1 powering usort callbacks.','echo $name ?? "guest";\nusort($rows, fn($a,$b) => $a[1] <=> $b[1]);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=11),'output','Result when v is null?','{"code":"$out = $v ?? 5;"}','{"answer":"5"}','[]','Right side wins on null.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',12,'Elvis Nesting Pitfalls','Chained ?: collapses falsy values unlike ?? which checks only null; mixing them silently changes empty-string handling.','echo $s ?: "fallback";
echo $s ?? "fallback";')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=12),'mcq','Which operator treats "0" as missing?','{"options":["??","?:","===","<=>"]}','{"answer":1}','[]','Falsy ternary shorthand.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',13,'Generators yield','Generators stream lazy sequences with constant memory yielding per iteration instead of building giant arrays.','function rows($fh) {
  while ($l = fgets($fh)) yield json_decode($l);
}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=13),'mcq','A generator function returns which type?','{"options":["array","Generator","Closure","IteratorAggregate"]}','{"answer":1}','[]','Special lazy object.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',14,'Closures bindTo','Closures are objects; bindTo rebinds their scope enabling template engines and test doubles to touch private state.','$f = function(){ return $this->x; };\n$g = $f->bindTo($obj, $obj::class);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=14),'complete','Attach closure scope to an object.','{"starter":"$f->___($obj);"}','{}','[{"mode":"includes","value":"bindTo"}]','Rebinding method.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',15,'First-Class Callables','strlen(...) creates a Closure from any callable simplifying callback pipelines without string method names.','$fn = strlen(...);\necho $fn("abc");')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=15),'output','strtoupper(...) constructs what?','{"code":"callable creation syntax"}','{"answer":"closure"}','[]','Callable object type.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',16,'Arrow Functions Capture','fn auto-captures outer variables by value while multi-line closures import them explicitly with use.','$n = 3;\n$scale = fn($x) => $x * $n;')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=16),'mcq','Arrow functions capture scope how?','{"options":["by reference","auto by value","never","via use"]}','{"answer":1}','[]','Implicit snapshot.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',17,'References &','& aliases variables so parameter mutations propagate out; returning references is rarely wise and confuses opcache.','function bump(&$n) { $n++; }\nbump($count);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=17),'fix','Counter never increments outside. Pass by reference.','{"buggy":"function bump($n) { $n++; }"}','{}','[{"mode":"regex","value":"&\\$n"}]','Ampersand placement.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',18,'strict_types','declare(strict_types=1) at file top forbids scalar coercion so passing "5" to an int param throws instead of silently converting.','<?php\ndeclare(strict_types=1);\nfunction add(int $a, int $b): int { return $a + $b; }')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=18),'complete','Enable strict mode for this file.','{"starter":"declare(___types=1);"}','{}','[{"mode":"includes","value":"strict"}]','Opposite of weak.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',19,'Union Intersection Types','Native unions A|B validate alternatives while intersections A&B promise both capabilities removing docblock lies.','function parse(string|int $v): int|false;\nfunction log(Logger&Cache $svc) {}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=19),'complete','Accept either string or array input.','{"starter":"function f(string___array $v) {}"}','{}','[{"mode":"includes","value":"|"}]','Union pipe.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',20,'Readonly Properties','readonly allows single initialization inside constructor promoting immutable value objects enforced at runtime.','class User {\n  public function __construct(\n    public readonly string $name\n  ) {}\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=20),'mcq','Second write to a readonly property does what?','{"options":["overwrites","throws Error","returns false","ignores silently"]}','{"answer":1}','[]','Fatal, not warning.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',21,'Backed Enums','Enums replace class constant clusters with autocompletable typed sets; backed enums map to string or int for persistence.','enum Status: string {\n  case Active = "A";\n  case Banned = "B";\n}\nStatus::from("A");')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=21),'complete','Convert raw DB value into enum.','{"starter":"$s = Status::___(\"A\");"}','{}','[{"mode":"includes","value":"from"}]','Throwing converter.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',22,'Traits','Traits copy-paste methods horizontally into classes solving single-inheritance limits like logging or slug helpers reused everywhere.','trait Sluggify {\n  public function slug(): string {\n    return strtolower(str_replace(" ", "-", $this->title));\n  }\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=22),'mcq','Trait conflicts between two imported traits are resolved with?','{"options":["insteadof","as only","auto rename","runtime pick"]}','{"answer":0}','[]','Keyword literally means instead of.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',23,'Interfaces Polymorphism','Interfaces promise capabilities; type-hinting the interface lets any implementation swap in, the heart of testability.','interface Payee { public function charge(int $c): bool; }\nfunction checkout(Payee $p) {}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=23),'order','Order dependency injection flow.','{"items":["define interface","implement concrete class","type-hint interface in consumer","inject instance"]}','{"order":[0,1,2,3]}','[]','Contract first.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',24,'Abstract Classes','Abstract classes mix implemented shared code with abstract stubs children must fill, sitting between interface and concrete class.','abstract class Migration {\n  abstract public function up(): void;\n  public function run(): void { $this->up(); }\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=24),'mcq','Can you instantiate an abstract class directly?','{"options":["yes","no","with new abstract","only statics"]}','{"answer":1}','[]','Blueprint only.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',25,'Late Static Binding','static:: resolves to the called subclass rather than where the method was defined enabling extendable base classes.','class Base {\n  public static function make() { return new static(); }\n}\nclass Child extends Base {}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=25),'output','new static() inside Child::make builds which class?','{"code":"late static binding question"}','{"answer":"Child"}','[]','Caller wins over definer.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',26,'Magic Methods','__get __set __call intercept missing members powering ORM lazy loads and API wrappers though overuse hides bugs.','public function __get($k) {\n  return $this->data[$k] ?? null;\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=26),'complete','Catch calls to undefined methods.','{"starter":"public function ___call($m, $args) {}"}','{}','[{"mode":"regex","value":"__(get|call)"}]','Double underscore prefix.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',27,'__toString Debugging','__toString defines echo behavior; var_dump and print_r remain the honest debuggers showing types and depths.','public function __toString(): string {\n  return $this->label;\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=27),'mcq','Which function reveals protected members during debugging?','{"options":["echo","print_r","var_dump","json_encode"]}','{"answer":2}','[]','Most verbose built-in dump.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',28,'Cloning','clone copies objects shallowly by default; __clone deep-copies nested mutable fields preventing spooky action at a distance.','$copy = clone $order;\n$copy->items = clone $order->items;')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=28),'mcq','Default clone depth is?','{"options":["deep","shallow","recursive","none allowed"]}','{"answer":1}','[]','References shared underneath.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',29,'IteratorAggregate','Implement getIterator to let objects ride foreach natively wrapping internal arrays generators or cursors.','class Basket implements IteratorAggregate {\n  public function getIterator(): Generator {\n    yield from $this->items;\n  }\n}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=29),'complete','Delegate iteration to another traversable.','{"starter":"yield ___ $this->items;"}','{}','[{"mode":"includes","value":"from"}]','Generator import keyword.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',30,'usort uasort','usort reindexes numerically while uasort preserves keys; callbacks decide order so business rules stay out of SQL.','usort($posts, fn($a,$b) => $b->date <=> $a->date);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=30),'output','Which usort variant keeps associative keys?','{"code":"u???t($map, cb)"}','{"answer":"uasor"}','[]','Key-preserving sort name fragment.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',31,'array_column Projection','array_column extracts one field (optionally keyed by another) from row arrays replacing manual foreach maps.','$emails = array_column($users, "email", "id");')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=31),'complete','Index projected emails by user id.','{"starter":"array_column($u, \"email\", ___)"}','{}','[{"mode":"includes","value":"\"id\""}]','Second value argument.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',32,'array_reduce Fold','reduce folds arrays into single values like totals or grouped structures carrying accumulator through callbacks.','$total = array_reduce($lines, fn($c,$l) => $c + $l->price, 0);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=32),'output','Third argument to array_reduce is?','{"code":"initial accumulator value?"}','{"answer":"initial"}','[]','Starting carry.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',33,'Set Operations','array_diff removes members present elsewhere, intersect keeps commonalities, unique deduplicates preserving first occurrences.','$onlyNew = array_diff($all, $seen);\n$shared = array_intersect($a, $b);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=33),'complete','Keep values present in BOTH arrays.','{"starter":"array___($a, $b);"}','{}','[{"mode":"includes","value":"intersect"}]','Overlap finder.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',34,'Multibyte Strings','mb_ functions respect UTF-8 codepoints where strlen substr treat bytes, fixing broken emoji and accented text handling.','echo mb_strlen("café"); // 4\necho mb_substr($s, 0, 10);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=34),'output','Byte length versus char length of café differs how?','{"code":"strlen vs mb_strlen"}','{"answer":"bytes larger"}','[]','é occupies two bytes.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',35,'preg Delimiters Modifiers','Patterns wrap in paired delimiters with trailing modifiers: i case-insensitive, m multiline anchors, u UTF-8 mode.','preg_match("/^hello$/i", $s);\npreg_match_all("/#(\w+)/u", $text, $tags);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=35),'fix','Uppercase tags missed due to case sensitivity. Add modifier.','{"buggy":"preg_match(\"/^yes$/\", $ans);"}','{}','[{"mode":"regex","value":"/i\\)?;?$|\\/i\"/"}]','Trailing i after delimiter.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',36,'preg_match Captures','Parenthesized groups populate matches array with named groups (?P<name>...) readable associatively improving clarity.','preg_match("/(?P<y>\d{4})-(?P<m>\d{2})/", $d, $m);\necho $m["y"];')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=36),'complete','Name a capture group year.','{"starter":"/(?P<___>\\d{4})/"}','{}','[{"mode":"includes","value":"P<year>"}]','P then angle name.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',37,'preg_replace_callback','Callback replacement computes substitutions dynamically instead of static strings perfect for templating linkification.','preg_replace_callback("/\[(\w+)\]/", fn($m) => lookup($m[1]), $tpl);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=37),'mcq','Callback receives what argument?','{"options":["matched string","matches array","group name","position only"]}','{"answer":1}','[]','Full match info bundle.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',38,'filter_var Suite','filter_var validates email IP url and ints with flags returning filtered value or false centralizing sanity checks.','filter_var($mail, FILTER_VALIDATE_EMAIL)\nfilter_var($ip, FILTER_VALIDATE_IP)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=38),'complete','Validate email format properly.','{"starter":"filter_var($m, FILTER_VALIDATE___)"}','{}','[{"mode":"includes","value":"EMAIL"}]','Uppercase constant suffix.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',39,'password_hash verify','password_hash salts automatically with modern defaults and password_verify timing-safely compares; never md5 passwords.','$h = password_hash($pw, PASSWORD_DEFAULT);\npassword_verify($pw, $h);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=39),'fix','MD5 hashes crack instantly. Use the modern API.','{"buggy":"$h = md5($pw);"}','{}','[{"mode":"includes","value":"password_hash"}]','Purpose-built pair.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',40,'Session Hardening','Regenerate ids on privilege change, set httponly secure samesite flags, and destroy on logout blocking fixation attacks.','session_regenerate_id(true);\n$_SESSION = [];\nsession_destroy();')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=40),'order','Order logout sequence.','{"items":["unset $_SESSION","session_destroy()","expire cookie client-side"]}','{"order":[0,1,2]}','[]','Data, server state, browser crumb.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',41,'Cookie Security Params','setcookie options array enforces Secure HttpOnly SameSite plus expires making auth cookies resistant to interception and CSRF.','setcookie("pref","dark",[\n  "expires"=>time()+86400,\n  "httponly"=>true,\n  "samesite"=>"Strict"\n]);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=41),'mcq','Which flag blocks JavaScript document.cookie reads?','{"options":["secure","httponly","samesite","path=/"]}','{"answer":1}','[]','XSS mitigation flag.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',42,'Headers and Redirects','header() must run before output; exit after Location prevents zombie execution continuing behind redirects.','header("Location: /login");\nexit;')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=42),'fix','Redirect fires but code below still runs. Add the stop.','{"buggy":"header(\"Location: /away\");"}','{}','[{"mode":"includes","value":"exit"}]','Termination call.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',43,'Output Buffering','ob_start captures prints letting controllers render views then modify headers later; ob_get_clean returns and stops capture.','ob_start();\ninclude "view.php";\n$html = ob_get_clean();')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=43),'complete','Return captured buffer discarding it from output.','{"starter":"$html = ob_get___();"}','{}','[{"mode":"includes","value":"clean"}]','Fetch and flush to variable.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',44,'json_encode Flags','JSON_PRETTY_PRINT aids humans, JSON_THROW_ON_ERROR converts silent failures into exceptions and JSON_UNESCAPED_UNICODE keeps accents literal.','echo json_encode($d,\n  JSON_THROW_ON_ERROR | JSON_PRETTY_PRINT);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=44),'mcq','Which flag makes encoding failures throw?','{"options":["JSON_STRICT","JSON_THROW_ON_ERROR","JSON_VALIDATE","JSON_RAISE"]}','{"answer":1}','[]','Explicit exception switch.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',45,'DateTimeImmutable','Immutable dates return new objects on every modification eliminating accidental shared-state mutation bugs across code paths.','$d = new DateTimeImmutable("2026-01-01");\n$later = $d->modify("+1 day");')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=45),'mcq','Calling modify on DateTimeImmutable changes original?','{"options":["yes","no, returns copy","throws","only weeks"]}','{"answer":1}','[]','Immutability contract.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',46,'DateInterval Math','diff computes intervals between dates and add/sub applies them, formatted with %y %m %d specifiers.','$age = $born->diff(new DateTimeImmutable());\necho $age->y;')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=46),'complete','Compute gap between two dates.','{"starter":"$gap = $a->___($b);"}','{}','[{"mode":"includes","value":"diff"}]','Difference method.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',47,'Composer PSR-4 Autoloading','Composer maps namespaces to directories via PSR-4 so classes load on demand without require lists.','composer.json:\n"autoload": {\n  "psr-4": {"App\\\": "src/"}\n}\nrequire vendor/autoload.php;')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=47),'mcq','PSR-4 maps namespace prefixes to what?','{"options":["database tables","directories","URL routes","env vars"]}','{"answer":1}','[]','Filesystem mirror.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',48,'Namespaces Aliases','namespace declarations scope classes; use imports with as aliases shortening long qualified names avoiding collisions.','use App\Support\Str as S;\necho S::of("hi");')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=48),'complete','Alias imported class to shorter name.','{"starter":"use App\\Str ___ S;"}','{}','[{"mode":"includes","value":"as"}]','Two-letter keyword.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',49,'Error Hierarchy Throwable','Error and Exception both extend Throwable; catching Throwable traps fatals too while TypeError surfaces strict_types violations.','try { risky(); }\ncatch (TypeError $e) { repair(); }\ncatch (Throwable $e) { report($e); }')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=49),'order','Order catch blocks specific to general.','{"items":["TypeError","Exception","Throwable"]}','{"order":[0,1,2]}','[]','Narrowest first always.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',50,'PDO Prepared Statements','PDO prepare plus execute separates code from data ending SQL injection; bound params never become SQL syntax.','$st = $pdo->prepare("SELECT * FROM u WHERE id = ?");\n$st->execute([$id]);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=50),'complete','Send parameters separately from SQL.','{"starter":"$st->___([$id]);"}','{}','[{"mode":"includes","value":"execute"}]','Runner receiving values array.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',51,'Composer Optimize','Install with --no-dev -o on servers building an authoritative classmap skipping PSR-4 directory scans.','composer dump-autoload -o')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=51),'mcq','Authoritative classmap trades flexibility for?','{"options":["size","lookup speed","security","compat"]}','{"answer":1}','[]','No filesystem stats.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',52,'Mini DI Container','Closure factories keyed by interface lazily build shared instances; hand-rolled teaches the pattern.','get(Payee::class) returns cached impl')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=52),'mcq','Containers share services via?','{"options":["clone","memoized instance","globals","reflection copy"]}','{"answer":1}','[]','Build once reuse.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',53,'Front Controller','Every HTTP request funnels through index.php centralizing bootstrap routing auth error handling.','RewriteRule . index.php [L]')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=53),'order','Order request pipeline.','{"items":["bootstrap","route match","controller","emit response"]}','{"order":[0,1,2,3]}','[]','Boot match act send.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',54,'Regex Router','Routes map patterns to handlers; named groups become controller params.','"/user/(?P<id>\d+)" => showUser($id)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=54),'complete','Named group syntax.','{"starter":"(?P<___>\\d+)"}','{}','[{"mode":"includes","value":"id"}]','Group identifier.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',55,'Middleware Onion','Each middleware wraps next(); auth logging CORS compose outermost to innermost around handlers.','fn($req,$next)=>$next(withHeader($req))')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=55),'order','Order log+auth onion layers.','{"items":["log enter","auth pass","core handler","log exit"]}','{"order":[0,1,2,3]}','[]','Wrap around core.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',56,'Request Object','Readonly Request parses method path query body once replacing scattered superglobal access.','readonly class Request { public array $query; }')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=56),'mcq','Value objects should be?','{"options":["mutable","readonly immutable","static","global arrays"]}','{"answer":1}','[]','Safe to pass around.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',57,'Validator Rules','Spec arrays map field to pipe-separated rules returning error maps reused across web and API.','validate($in,["email"=>"required|email"])')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=57),'complete','Rule separator character.','{"starter":"\"a\"=>\"required___int\""}','{}','[{"mode":"includes","value":"|"}]','Vertical bar.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',58,'Flash One-Shot','Session flash shows success notices exactly once consumed then unset classic post-redirect-get companion.','$_SESSION["flash"]="Saved"; unset after render')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=58),'mcq','Flash survives how many requests?','{"options":["zero","one","forever","until logout"]}','{"answer":1}','[]','Single hop.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',59,'CSRF Pairing','Random session token echoed into forms verified timing-safely on POST rejecting forged cross-site submissions.','hash_equals($_SESSION["csrf"], $_POST["csrf"] ?? "")')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=59),'complete','Timing-safe compare function.','{"starter":"hash___($a,$b)"}','{}','[{"mode":"includes","value":"equals"}]','Leak-free equality.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',60,'Password Reset Dance','Store SHA-256 of random token plus expiry email raw link verify hash not stale invalidate after use rotate password.','hash("sha256", $rawToken)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=60),'order','Order reset flow.','{"items":["request email","store hash+expiry","email raw link","verify + set new"]}','{"order":[0,1,2,3]}','[]','Ask persist deliver rotate.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',61,'Simple Rate Limit','Per-key counters in APCu or files sliding window rejects excess before expensive work runs.','if (++$hits[$key] > $cap) reject(429);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=61),'mcq','Rate limiting belongs when?','{"options":["after DB queries","before heavy work","inside views","post response"]}','{"answer":1}','[]','Fail fast early.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',62,'Upload Guards','is_uploaded_file move_uploaded_file finfo mime check size cap random rename outside webroot serve via script only.','move_uploaded_file($tmp, $randomDest)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=62),'complete','Confirm source was an HTTP upload.','{"starter":"___uploaded_file($tmp)"}','{}','[{"mode":"regex","value":"^(is|move)$"}]','Guard or move verb.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',63,'Stream Downloads','Content-Disposition attachment plus readfile() streams big files constant memory correct filenames quoted.','header("Content-Disposition: attachment; filename=\"r.pdf\"")')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=63),'mcq','readfile memory profile?','{"options":["loads whole file","chunked low memory","double copy","mmap only"]}','{"answer":1}','[]','Streams in chunks.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',64,'CSV Export Stream','fputcsv writes straight to php://output constant memory headers first so browsers download not render.','fputcsv(fopen("php://output","w"),$row)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=64),'complete','Stream wrapper target name.','{"starter":"php://___"}','{}','[{"mode":"includes","value":"output"}]','Not disk.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',65,'Keyset Pagination','Deep OFFSET scans discarded rows; WHERE id < :last ORDER BY id DESC LIMIT n stays O(log n) forever.','WHERE id < :cursor ORDER BY id DESC LIMIT 20')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=65),'mcq','OFFSET 100000 makes engine?','{"options":["seek directly","walk+discard 100k","cache jump","binary search"]}','{"answer":1}','[]','Throwaway traversal.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',66,'ORDER BY Allowlist','Sort keys from users must map through a whitelist array; direct interpolation enables ORDER BY injection and error-based schema leaks.','$col = $allowed[$_GET["sort"]] ?? "id";')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=66),'fix','Direct sort interpolation is injectable. Route through the allowlist lookup.','{"buggy":"$q = \"SELECT * FROM t ORDER BY \" . $sortIn;"}','{}','[{"mode":"includes","value":"$allowed"},{"mode":"excludes","value":". $sortIn"}]','Lookup table between user and SQL.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',67,'LIKE Wildcard Escape','addcslashes escapes percent underscore backslash preventing search-all blowups and pattern injection in LIKE clauses.','addcslashes($q, "%_\\\")')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=67),'complete','Helper escaping chosen specials.','{"starter":"____cslashes($q,\"%_\")"}','{}','[{"mode":"includes","value":"addslashes"}]','Backslash adder fn.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',68,'Flat Transactions','PDO transactions are flat; nested beginTransaction throws PDOException emulate nesting via explicit savepoints manually.','SAVEPOINT sp; ROLLBACK TO sp')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=68),'mcq','Nested beginTransaction behavior?','{"options":["auto savepoint","throws exception","silent ignore","commits inner"]}','{"answer":1}','[]','No stack support.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',69,'Migration Runner','migrations table records applied files loop pending each inside transaction recording success idempotent deploys.','INSERT INTO migrations(file) VALUES(?)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=69),'order','Order runner loop.','{"items":["scan files","skip applied","apply in tx","record row"]}','{"order":[0,1,2,3]}','[]','Scan filter apply log.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',70,'Layered Config','Defaults < dotenv < real environment precedence secrets stay out of git twelve-factor compliant apps.','getenv("DB_PASS") ?: $dotEnvValue')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=70),'mcq','Real env overrides dotenv because?','{"options":["slower","platform injected wins","encrypted","newer format"]}','{"answer":1}','[]','Runtime beats files.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',71,'Dotenv Parse','parse_ini_file loads KEY=VAL quotes comments into environment dev parity with prod injectors.','$_ENV += parse_ini_file(".env");')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=71),'mcq','Why never commit .env?','{"options":["routes inside","secrets inside","too large","tests fail"]}','{"answer":1}','[]','Credential leakage.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',72,'Output Escaper e()','One-letter e() helper wrapping htmlspecialchars ENT_QUOTES applied at every echo kills XSS systematically.','function e($s){return htmlspecialchars((string)$s,ENT_QUOTES);}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=72),'complete','Quote-set catching both directions.','{"starter":"ENT___"}','{}','[{"mode":"includes","value":"QUOTES"}]','Both quote styles.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',73,'Partials extract Scope','extract($__data, EXTR_SKIP) inside included templates isolates variables skip flag protects existing names.','include t.php after extract($__data,EXTR_SKIP)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=73),'mcq','EXTR_SKIP guards against?','{"options":["XSS","variable collisions","recursion","memory"]}','{"answer":1}','[]','No overwrites.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',74,'Reverse URL Generator','Route names plus params sprintf into hrefs single-point refactors links never rot across templates.','url("user.show",["id"=>5]) // /user/5')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=74),'complete','Substitution family used.','{"starter":"vsprintf or ___"}','{}','[{"mode":"includes","value":"sprintf"}]','Format string fn.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',75,'POST Redirect GET','Process POST then 303 Location exit refreshing never resubmits forms killing duplicate payments.','header("Location: /done",true,303); exit;')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=75),'mcq','PRG prevents?','{"options":["404s","double submits","CSS flash","timeouts"]}','{"answer":1}','[]','F5 safety.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',76,'Global Exception Page','set_exception_handler logs full trace renders friendly 500 users never see internals production discipline always.','set_exception_handler(function(Throwable $e){...})')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=76),'mcq','Users must never see?','{"options":["500 page","stack traces","friendly text","layout"]}','{"answer":1}','[]','Info disclosure risk.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',77,'Tiny File Logger','Append level timestamp context JSON lines per-day filenames simple grep-able rotation without dependencies.','file_put_contents($log,$line,FILE_APPEND)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=77),'order','Order severity ascending.','{"items":["debug","info","warning","error"]}','{"order":[0,1,2,3]}','[]','Quiet to loud.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',78,'Cron flock Lock','CLI scripts flock LOCK_EX|LOCK_NB exiting fast when previous run still holds preventing overlapping corruption.','flock($fp, LOCK_EX|LOCK_NB) or exit(0);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=78),'mcq','LOCK_NB acquire failure means?','{"options":["wait","exit immediately","retry loop","crash"]}','{"answer":1}','[]','Skip this tick.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',79,'Queue SKIP LOCKED','Jobs table workers claim rows SELECT FOR UPDATE SKIP LOCKED concurrent consumers never double process.','SELECT ... FOR UPDATE SKIP LOCKED LIMIT 1')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=79),'mcq','SKIP LOCKED lets workers?','{"options":["share rows","claim distinct rows","deadlock politely","block forever"]}','{"answer":1}','[]','Ignore claimed.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',80,'Multipart Mail','multipart/alternative ships plain plus HTML bodies spam filters friendlier escape HTML part still.','Alternative: text/plain + text/html parts')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=80),'mcq','multipart/alternative contains?','{"options":["attachments","two body formats","signatures","images only"]}','{"answer":1}','[]','Client picks richest supported.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',81,'cURL Wrapper','curl_setopt_array timeouts RETURNTRANSFER json decode wrapper retries small resilient API clients internal helper.','CURLOPT_TIMEOUT => 5, CURLOPT_RETURNTRANSFER => true')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=81),'complete','Capture response option.','{"starter":"CURLOPT___"}','{}','[{"mode":"includes","value":"RETURNTRANSFER"}]','Return instead of echo.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',82,'APCu Remember','remember(key,ttl,closure) caches computed values graceful fallback when APCu missing locally jitter TTL anti-stampede.','apcu_fetch miss -> compute -> apcu_store')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=82),'mcq','Stampede mitigation trick?','{"options":["jittered TTLs","longer locks","smaller keys","no caching"]}','{"answer":0}','[]','Stagger expiry.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',83,'OPcache Preload','OPcache stores compiled bytecode shared preloading warms hot classes at FPM start validate opcache_get_status.','opcache.preload=/app/bootstrap.php')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=83),'mcq','OPcache skips which work per request?','{"options":["SQL","parse+compile","sessions","headers"]}','{"answer":1}','[]','Bytecode ready.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',84,'Profile First','xdebug profile or traces locate N+1 loops slow queries measure baseline optimize biggest win re-measure honestly.','xdebug.mode=profile')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=84),'order','Order perf workflow.','{"items":["measure","find hotspot","optimize","re-measure"]}','{"order":[0,1,2,3]}','[]','Data driven changes.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',85,'Security Headers','X-Frame-Options DENY nosniff Referrer-Policy CSP report-only first HSTS after HTTPS confirmed headers suite.','X-Frame-Options: DENY')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=85),'complete','Anti-clickjacking header.','{"starter":"X-Frame-___: DENY"}','{}','[{"mode":"includes","value":"Options"}]','Framing directive suffix.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',86,'AV Scan Uploads','clamscan exec escaped args quarantine positives delete originals never trust client mime extension alone.','exec("clamscan ".escapeshellarg($path),$out,$code)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=86),'complete','Escape shell argument helper.','{"starter":"escapeshell___($p)"}','{}','[{"mode":"includes","value":"arg"}]','Argument suffix.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',87,'UUID v4 Homegrown','random_bytes 16 set version variant nibbles format 8-4-4-4-12 hex dashes RFC compliant distributed uniqueness no DB hit.','vsprintf("%s%s-%s-%s-%s-%s%s%s", str_split(bin2hex($b),4))')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=87),'order','Order v4 construction.','{"items":["16 bytes","version nibble","variant bits","dash formatting"]}','{"order":[0,1,2,3]}','[]','Random tag shape.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',88,'Slug Transliteration','iconv ASCII//TRANSLIT lowercase dash preg_replace trim dedupe with unique suffix check database collision.','iconv("UTF-8","ASCII//TRANSLIT",$title)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=88),'complete','Translit mode keyword.','{"starter":"ASCII//___"}','{}','[{"mode":"includes","value":"TRANSLIT"}]','Approximate letters.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',89,'Money In Cents','Integer cents everywhere number_format display division only at edges float math banned audits reconcile perfectly.','Money(int $cents) + /100 at render')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=89),'mcq','0.1+0.2 in floats equals?','{"options":["exactly 0.3","0.30000000000000004","compile error","null"]}','{"answer":1}','[]','Binary drift classic.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',90,'DatePeriod Billing','DateInterval ISO P1M steps DatePeriod iterates months clamping edge days documented behavior monthly billing cycles safe.','new DatePeriod($start, new DateInterval("P1M"), 12)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=90),'mcq','P1M means?','{"options":["past month","period one month","plus minute","page month"]}','{"answer":0}','[]','Period designator.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',91,'Fluent Collections','Collection wrapper map filter reduce returns new instances chaining readable pipelines testable pure transforms.','(new C($rows))->filter(f)->map(g)->values()')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=91),'mcq','Chaining requires methods return?','{"options":["void","new instance","same ref mutated","null"]}','{"answer":1}','[]','Immutable fluency.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',92,'Event Dispatcher','Listeners registered per event dispatcher notifies decoupling domain actions from mail analytics queue side effects.','dispatch(new OrderPlaced($order))')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=92),'mcq','Events separate domain logic from?','{"options":["validation","side effects","routing","queries"]}','{"answer":1}','[]','Reactions live elsewhere.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',93,'Percent Rollout Flags','crc32(userId) percent bucketing stable per-user gradual rollouts instant kill switch config-driven deploys decoupled.','crc32($uid) % 100 < $rollout')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=93),'mcq','Stable bucketing relies on hash being?','{"options":["fast","deterministic","secret","long"]}','{"answer":1}','[]','Same input same bucket.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',94,'API Versioning Choice','Path versioning /v2 simplest debuggable cache friendly header versioning cleaner URLs harder pick one document sunset policy.','/v2/users vs Accept: ...v2+json')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=94),'mcq','Path versioning pros?','{"options":["hidden","simple routing caching debugging","smaller payloads","secure"]}','{"answer":1}','[]','Visible explicit.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',95,'REST Action Map','Index show store update destroy consistent verb noun routes predictable clients generated docs OpenAPI alignment.','GET /posts | POST /posts | GET /posts/{id}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=95),'order','Order create response pieces.','{"items":["201 status","Location header","body resource"]}','{"order":[0,1,2]}','[]','Code, where, what.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',96,'Error Envelope','Uniform ok data error envelope machine codes human messages accurate statuses clients branch reliably problem+json aligned.','{"ok":false,"error":{"code":"not_found"}}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=96),'mcq','Error envelope pairs code with?','{"options":["trace","human message","query","env vars"]}','{"answer":1}','[]','Readable without internals.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',97,'SQLite Test Harness','Integration tests hit :memory: sqlite seeded fixtures hermetic milliseconds CI-friendly dialect caveats documented where MySQL differs.','new PDO("sqlite::memory:")')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=97),'mcq','In-memory sqlite gives tests?','{"options":["prod parity exact","speed + isolation","network realism","backups"]}','{"answer":1}','[]','Fresh every run.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',98,'PHPStan Baseline','Max level analysis baseline existing errors new code must be clean debt shrinks sprint by sprint measurable gate.','phpstan analyse --generate-baseline')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=98),'mcq','Baseline file stores?','{"options":["config","known old errors","docs","benchmarks"]}','{"answer":1}','[]','Grandfather legacy only.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',99,'Symlink Deploys','Releases timestamped current symlink flip atomic rollback previous instantly warm opcache health check before switch.','ln -sfn releases/2026-08 current')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=99),'order','Order atomic deploy steps.','{"items":["stage release","warm cache","flip symlink","health check"]}','{"order":[0,1,2,3]}','[]','Stage warm flip verify.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('php',100,'Go-Live Checklist','Tests green staging smoke backup restore rehearsed monitoring alerts wired runbook written deploy boring repeatable boring good.','checklists make launches dull on purpose')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='php' AND level_num=100),'order','Order final gates.','{"items":["CI green","staging smoke","backup tested","monitoring on"]}','{"order":[0,1,2,3]}','[]','Prove rehearse insure watch.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',1,'Print and Variables','print writes to stdout and accepts sep and end tweaks. Variables need no keyword and naming uses snake_case. f-strings interpolate expressions inside curly braces and are the modern formatting choice.','name = "Ada"
xp = 120
print(f"{name} has {xp} XP")
print(1, 2, 3, sep="-")
print("no newline", end="!")')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=1),'mcq','Which f-string prints Score: 130 given xp = 130?','{"options":["f\"Score: {xp}\"","\"Score: \" + xp","\"Score: %xp%\"","print.score(xp)"]}','{"answer":0}','[]','Curly braces interpolate.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',2,'Types and Input','input always returns a string so convert with int or float. Booleans capitalize as True and False. type reveals a value type and conversions fail loudly which keeps bugs visible.','age = int("25")
ratio = float("1.5")
print(type(age), isinstance(age, int))
print(True and False, not True)
print(age + ratio)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=2),'output','What prints?','{"code":"age = int(\"25\")\nratio = 1.5\nprint(age + ratio)"}','{"answer":"26.5"}','[]','Int plus float promotes.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',3,'Conditionals','Indentation defines blocks. elif chains branches and logical operators spell out in English with and or not. Empty containers and zero are falsy which keeps conditions natural.','score = 82
if score >= 90:
    grade = "A"
elif score >= 75:
    grade = "B"
else:
    grade = "C"
print(grade)

items = []
if not items:
    print("empty list")')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=3),'complete','Assign B when score reaches 75 using elif.','{"starter":"if score >= 90:\n    grade = \"A\"\n___\n    grade = \"B\""}','{}','[{"mode":"regex","value":"elif\\s+score\\s*>=\\s*75\\s*:"}]','elif with condition and colon.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',4,'Loops','for walks any iterable, range generates integer sequences with optional start stop and step, while loops on conditions and break plus continue steer flow. enumerate gives index and value together.','for i in range(1, 4):
    print(i)

langs = ["py", "sql"]
for idx, lang in enumerate(langs):
    print(idx, lang)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=4),'fix','Should print 1 2 3 but prints 0 1 2. Fix it.','{"buggy":"for i in range(3):\n    print(i)"}','{}','[{"mode":"regex","value":"range\\(\\s*1\\s*,\\s*4\\s*\\)"}]','range(start, stop) excludes stop.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',5,'Functions','def declares functions with default arguments, star-args collects extras into tuples and double-star kwargs into dicts. Returning multiple values returns a tuple you unpack at the call site.','def award(xp, bonus=10):
    return xp + bonus

def stats(*scores):
    return min(scores), max(scores)

low, high = stats(3, 9, 5)
print(award(50), low, high)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=5),'order','Assemble a stats function returning extremes.','{"items":["def stats(*scores):","    return min(scores), max(scores)","","low, high = stats(3, 9, 5)","print(low, high)"]}','{"order":[0,1,2,3,4]}','[]','Def, return, blank line, unpack, print.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',6,'Lists','Lists are ordered and mutable. Negative indexes count from the end, slices extract ranges, append and pop mutate and comprehensions transform declaratively in one readable line.','nums = [3, 1, 4]
nums.append(5)
print(nums[-1], nums[1:3])
nums.sort()
print(nums)

squares = [n * n for n in range(5)]
evens = [n for n in squares if n % 2 == 0]
print(squares, evens)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=6),'mcq','What does nums[-1] return?','{"options":["first item","last item","raises IndexError","empty"]}','{"answer":1}','[]','Negative indexes count backwards.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',7,'Dictionaries','Dicts map keys to values with constant time lookups. get supplies defaults, in tests membership and items walks pairs. Comprehensions reshape dictionaries neatly.','user = {"name": "Kim", "xp": 420}
print(user.get("rank", "unranked"))
user["xp"] += 80
for key, value in user.items():
    print(key, value)

lengths = {w: len(w) for w in ["html", "css"]}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=7),'output','What prints?','{"code":"user = {\"name\": \"Kim\", \"xp\": 420}\nprint(user.get(\"rank\", \"unranked\"))"}','{"answer":"unranked"}','[]','get falls back to the default.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',8,'String Methods','Strings are immutable and packed with helpers: strip cleans edges, split breaks into lists, join glues back, replace substitutes and startswith checks prefixes. Chaining reads left to right.','raw = "  Gamified Learning  "
clean = raw.strip()
print(clean.lower())
print(clean.replace(" ", "-"))
words = clean.split()
print("-".join(words))
print(clean.startswith("Gamify"))')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=8),'complete','Glue words back together with dashes.','{"starter":"words = clean.split()\nprint(___(\"-\", words))"}','{}','[{"mode":"regex","value":"\"?join\"?\\s*\\("},{"mode":"includes","value":"join"}]','The separator calls join.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',9,'Files and Errors','with opens files guaranteeing closure. Modes r and w handle reading and writing. try except and finally manage failures gracefully and raise signals problems with clear messages instead of silent corruption.','try:
    with open("notes.txt", "w") as f:
        f.write("progress saved\n")
    with open("notes.txt") as f:
        print(f.read().strip())
except FileNotFoundError:
    print("missing file")
finally:
    print("done")')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=9),'fix','Reading a missing file crashes the script. Catch it gracefully.','{"buggy":"with open(\"notes.txt\") as f:\n    print(f.read())"}','{}','[{"mode":"includes","value":"try:"},{"mode":"includes","value":"except FileNotFoundError"}]','Wrap with try and catch the specific error.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',10,'OOP Basics','class defines blueprints. init initializes new instances and self refers to the current object. Inheritance with super extends parents and dunder methods customize printing and operators.','class Player:
    def __init__(self, name, xp=0):
        self.name = name
        self.xp = xp

    def award(self, amount):
        self.xp += amount

    def __str__(self):
        return f"{self.name}:{self.xp}"

p = Player("Ada")
p.award(50)
print(p)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=10),'order','Assemble a Player class skeleton.','{"items":["class Player:","    def __init__(self, name):","        self.name = name","","p = Player(\"Ada\")"]}','{"order":[0,1,2,3,4]}','[]','Class, init, blank line, instantiate.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',11,'Virtual Environments and pip','venv isolates project dependencies from system Python. Create once, activate per shell, freeze versions for reproducibility.','python -m venv .venv\nsource .venv/bin/activate\npip install requests\npip freeze > requirements.txt')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=11),'mcq','Which command creates an isolated environment?','{"options":["pip isolate","python -m venv","venv new","env make"]}','{"answer":1}','[]','Module invocation style.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',12,'Modules and Packages','A file is a module, a folder with __init__.py is a package. Imports resolve via sys.path with relative dots inside packages.','from utils.text import slugify\nimport myapp.core as core')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=12),'complete','Import slugify from the text module inside utils package.','{"starter":"from utils.___ import slugify"}','{}','[{"mode":"includes","value":"text"}]','Submodule name.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',13,'The __main__ Guard','Code under if __name__ == "__main__" runs only when executed directly, keeping modules importable without side effects.','def main(): ...\nif __name__ == "__main__":\n    main()')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=13),'mcq','__name__ equals what when a file is imported?','{"options":["\"__main__\"","the module name","\"imported\"","None"]}','{"answer":1}','[]','Its own identity.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',14,'argparse CLIs','argparse builds --flags help text and type validation declaratively, turning scripts into professional command line tools.','p=argparse.ArgumentParser()\np.add_argument("--count",type=int,default=1)\na=p.parse_args(["--count","3"])')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=14),'complete','Accept an integer flag named limit.','{"starter":"p.add_argument(\"--limit\", ___=int)"}','{}','[{"mode":"includes","value":"type"}]','Conversion keyword.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',15,'Nested Comprehensions','Comprehensions nest for grids and filter inline, though beyond two levels a loop reads better than cleverness.','grid=[[r*c for c in range(3)] for r in range(3)]\nflat=[x for row in grid for x in row]')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=15),'output','First element of flat built from range(2) x range(2) multiplication?','{"code":"flat=[r*c for r in range(2) for c in range(2)]\\nflat[0]"}','{"answer":"0"}','[]','0 times anything.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',16,'Starred Unpacking','Star collects extras into lists and spreads iterables into calls or literals, making flexible signatures and merges trivial.','first,*rest=[1,2,3]\nmerged={**a,**b}\nprint(*items,sep=", ")')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=16),'output','Value of rest?','{"code":"a,*b,c=[1,2,3,4]\\nb"}','{"answer":"[2, 3]"}','[]','Middle slice.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',17,'Walrus Operator','Assignment expression := assigns inside conditions capturing computed values once, great for while-read loops.','while (chunk:=f.read(1024)):\n    process(chunk)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=17),'mcq','Where can walrus assignments legally appear?','{"options":["anywhere","inside expressions","only module level","only classes"]}','{"answer":1}','[]','Expression positions.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',18,'Slice Objects and Steps','Slices accept start stop step with negatives counting from end. Reversing and copying become one-liners without loops.','nums[::-1]\ncopy=nums[:]\nevery2=nums[::2]')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=18),'output','Result of "abcde"[::-1]?','{"code":"\"abcde\"[::-1]"}','{"answer":"edcba"}','[]','Step backwards.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',19,'itertools Power Tools','chain flattens product cross-joins permutations orders and groupby clusters sorted keys, replacing nested boilerplate.','list(itertools.chain([1],[2,3]))\nlist(itertools.product("ab",repeat=2))')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=19),'mcq','Which itertools function groups consecutive equal keys?','{"options":["cluster","groupby","chunkby","partition"]}','{"answer":1}','[]','Requires sorted input.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',20,'functools Helpers','lru_cache memoizes pure functions dramatically cutting recursion cost while partial freezes arguments creating presets.','@lru_cache(maxsize=None)\ndef fib(n): ...')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=20),'complete','Cache expensive lookups.','{"starter":"@lru_cache(___)\\ndef lookup(k): ..."}','{}','[{"mode":"includes","value":"maxsize"}]','Bound keyword argument.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',21,'Lambda Caveats','Lambdas capture variables late not values; loops binding lambdas surprise everyone until default args pin current values.','fns=[lambda i=i:i*2 for i in range(3)]')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=21),'fix','All three print 4 due to late binding. Pin each value.','{"buggy":"fns=[lambda: i*2 for i in range(3)]"}','{}','[{"mode":"regex","value":"lambda\\s+i=i"}]','Default parameter captures now.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',22,'nonlocal Closures','nonlocal lets inner functions rebind enclosing names enabling stateful closures like counters without classes.','def counter():\n    n=0\n    def inc():\n        nonlocal n\n        n+=1\n    return inc')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=22),'output','Without nonlocal, n+=1 inside inc raises which error?','{"code":"UnboundLocal... or?"}','{"answer":"UnboundLocalError"}','[]','Local-before-assignment confusion.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',23,'Simple Decorators','Decorators wrap functions adding behavior at definition time using @ syntax and functools.wraps preserving metadata.','def log(fn):\n    @wraps(fn)\n    def w(*a,**k):\n        print("call",fn.__name__)\n        return fn(*a,**k)\n    return w')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=23),'complete','Preserve the wrapped function name.','{"starter":"@functools.___\\ndef wrapped(...): ..."}','{}','[{"mode":"includes","value":"wraps"}]','Metadata copier.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',24,'Decorators With Arguments','Three nesting levels: factory takes options returning decorator returning wrapper. Read inside-out when debugging.','def retry(times):\n    def deco(fn):\n        def w(*a,**k):\n            for _ in range(times): 
                try: return fn(*a,**k)
                except Exception: pass
        return w
    return deco')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=24),'order','Order decoration call structure innermost outward.','{"items":["factory receives options","decorator receives the function","wrapper executes on each call"]}','{"order":[0,1,2]}','[]','Args then function then calls.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',25,'contextlib.contextmanager','Turn yield-based generators into context managers avoiding class boilerplate for setup teardown pairs.','@contextmanager\ndef timer():\n    t=time(); yield; print(time()-t)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=25),'complete','Split setup and cleanup around the with-body.','{"starter":"@contextmanager\\ndef cm():\\n    setup()\\n    ___\\n    teardown()"}','{}','[{"mode":"includes","value":"yield"}]','Hand control to body.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',26,'Typing Hints Basics','Annotations document intent for readers and checkers like mypy without runtime enforcement, cheap insurance on growing codebases.','def award(xp:int,bonus:int=10)->int:\n    return xp+bonus')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=26),'complete','Annotate the return as list of strings.','{"starter":"def names()->___: ..."}','{}','[{"mode":"regex","value":"list\\[str\\]"}]','Generic subscript syntax.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',27,'Optional and Union Hints','Optional[X] means X or None while unions allow alternatives since 3.10 written X | Y directly.','def find(uid:str)->User | None: ...')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=27),'mcq','Optional[str] expands to which union?','{"options":["str | bytes","str | None","Any | str","str only"]}','{"answer":1}','[]','Maybe missing.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',28,'dataclasses','@dataclass generates init repr eq from annotated fields slashing boilerplate for value objects with optional frozen immutability.','@dataclass(frozen=True)\nclass Point:\n    x:int\n    y:int')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=28),'fix','Points must never mutate after creation. Add the option.','{"buggy":"@dataclass\\nclass Point:\\n    x:int\\n    y:int"}','{}','[{"mode":"includes","value":"frozen=True"}]','Immutability flag.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',29,'namedtuple and TypedDict','namedtuple gives lightweight immutable records by index and name; TypedDict types dictionaries matching JSON payloads.','Point=namedtuple("Point","x y")\nUserT=TypedDict("UserT",{"name":str})')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=29),'output','Access pattern for namedtuple first field?','{"code":"p=Point(3,4)\\np.???"}','{"answer":"x"}','[]','Attribute style.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',30,'f-string Formatting','F-strings support debug = specifier alignment fill and numeric formats like .2f thousands commas and percent in braces.','print(f"{total:,.2f}")\nprint(f"{user=!s}")')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=30),'output','Format 1234.5 with two decimals and comma grouping.','{"code":"f\"{1234.5:,.2f}\""}','{"answer":"1,234.50"}','[]','Comma then dot-two.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',31,'pathlib Paths','Path objects join with slashes overload existence checks and replace os.path string surgery with object methods.','p=Path("data")/"users.csv"\nif p.exists(): text=p.read_text()')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=31),'complete','Read whole file through pathlib API.','{"starter":"text=p.___()"}','{}','[{"mode":"regex","value":"read_text"}]','Whole-file reader method.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',32,'os.walk Scanning','os.walk yields dirpath dirs files triples recursing trees lazily perfect for inventory scripts with pruning by mutating dirs.','for root,dirs,files in os.walk(base):\n    dirs[:] = [d for d in dirs if not d.startswith(".") ]')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=32),'mcq','How do you prune directories during walk?','{"options":["return False","del root","mutate dirs list in place","raise StopIteration"]}','{"answer":2}','[]','Filter before descending.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',33,'tempfile and shutil','tempfile creates sandbox paths auto-cleaned by context manager while shutil copies moves and deletes whole trees.','with tempfile.TemporaryDirectory() as d:\n    shutil.copy(src,d)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=33),'complete','Copy an entire directory tree.','{"starter":"shutil.___tree(src,dst)"}','{}','[{"mode":"includes","value":"copy"}]','Recursive copy verb.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',34,'csv Module','csv.reader maps rows to lists while DictReader keys them by header, both consuming file objects opened with newline empty.','with open(f,newline="") as fh:\n    for row in csv.DictReader(fh): ...')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=34),'mcq','Why open CSV files with newline="" ?','{"options":["speed","prevents blank-row bug on Windows translations","required encoding","no reason"]}','{"answer":1}','[]','Universal newline handoff to csv.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',35,'json Round Trips','json.dump writes objects to files with indent for humans while loads parses strings; custom classes need default or JSONEncoder hooks.','json.dumps(data,indent=2,sort_keys=True)\njson.loads(raw)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=35),'complete','Parse JSON from a raw string.','{"starter":"obj=json.___(raw)"}','{}','[{"mode":"includes","value":"loads"}]','String variant of load.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',36,'re Groups and finditer','Parenthesized groups extract parts with group(n) or named (?P<name>...) while finditer streams match objects over big texts.','m=re.search(r"(\d{4})-(\d{2})",s)\nm.group(2)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=36),'complete','Capture year with a named group.','{"starter":"re.search(r\"(?P<___>\\d{4})\",s)"}','{}','[{"mode":"includes","value":"P<"}]','Named group prefix syntax.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',37,'Counter deque defaultdict','collections trio covers tallying O(1) queue ends and auto-initialized dicts, deleting most manual guard clauses.','Counter(words).most_common(3)\nd=defaultdict(list); d[k].append(v)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=37),'mcq','Which structure returns zero for missing keys instead of KeyError?','{"options":["dict","defaultdict(int)","OrderedDict","ChainMap"]}','{"answer":1}','[]','Factory-backed defaults.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',38,'heapq Priority Queues','heapq maintains min-heaps on plain lists giving smallest-first pops for schedulers and top-k without full sorts.','heapq.heappush(h,(priority,item))\nheapq.heappop(h)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=38),'output','heappop returns smallest or largest?','{"code":"h=[]; heappush(h,5); heappush(h,1); heappop(h)"}','{"answer":"1"}','[]','Min-heap semantics.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',39,'Sorting Keys and Stability','sorted accepts key functions and guarantees stability so multi-pass sorts compose from least significant to most significant field.','sorted(users,key=lambda u:(-u.xp,u.name))')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=39),'output','Sort users xp descending then name ascending — sign trick on which field?','{"code":"key=lambda u:(???.xp,u.name)"}','{"answer":"-"}','[]','Negate number.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',40,'Set Algebra','Sets compute union difference symmetric difference and intersections in operators, ideal for permission and tag comparisons.','admins & active   # intersection\nwatched ^ trending # symmetric diff')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=40),'output','Result of {1,2} - {2,3}?','{"code":"{1,2}-{2,3}"}','{"answer":"{1}"}','[]','Left minus right.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',41,'frozenset Hashability','frozenset is immutable letting it live inside sets and dict keys, perfect for tag-combination lookups.','tags={frozenset({"a","b"}): "AB"}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=41),'mcq','Why does plain set fail as a dict key?','{"options":["too big","unhashable mutable","no order","JSON issue"]}','{"answer":1}','[]','Keys need immutability.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',42,'Custom Exceptions','Subclass Exception with clear names and extra fields so callers catch precisely instead of parsing messages.','class QuotaError(Exception):\n    def __init__(self,left):\n        super().__init__("quota exceeded")\n        self.left=left')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=42),'complete','Base class for application errors.','{"starter":"class AppError(___): ..."}','{}','[{"mode":"includes","value":"Exception"}]','Built-in parent.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',43,'logging Module','logging replaces prints with levels handlers and formatters configurable per environment, one line switch silences noise.','log=logging.getLogger(__name__)\nlog.info("synced %d rows",n)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=43),'mcq','Which call style defers formatting cost until enabled?','{"options":["log.info(f\"...\")","log.info(\"...\",args)","concat strings","print"]}','{"answer":1}','[]','Lazy percent-style args.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',44,'unittest Basics','unittest.TestCase organizes fixtures with setUp and assertion methods producing standard runner output for CI integration.','class T(TestCase):\n    def test_award(self):\n        self.assertEqual(award(50),60)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=44),'complete','Assert equality between expected and actual.','{"starter":"self.___(expected,actual)"}','{}','[{"mode":"includes","value":"assertEqual"}]','camelCase comparator.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',45,'pytest Style','pytest runs plain assert functions with introspection showing diffs plus fixtures injecting setup via argument names, less ceremony than unittest.','def test_award():\n    assert award(50)==60')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=45),'mcq','pytest discovers test files named how by default?','{"options":["check_*.py","test_*.py or *_test.py","spec.py","run_*.py"]}','{"answer":1}','[]','Prefix convention.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',46,'Generator Pipelines','Generators chain into lazy pipelines streaming data through stages with constant memory, ideal for ETL on huge logs.','lines=read(f)\nparsed=(parse(l) for l in lines)\nvalid=(p for p in parsed if p.ok)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=46),'output','When do parse calls actually execute?','{"code":"lazy pipeline consumption timing?"}','{"answer":"on iteration"}','[]','Pull-driven evaluation.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',47,'asyncio gather Basics','asyncio.gather schedules coroutines concurrently collecting results in order while exceptions surface per await_result policy.','results=await asyncio.gather(fetch(a),fetch(b))')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=47),'complete','Run many fetches concurrently awaiting all.','{"starter":"await asyncio.___(fetches)"}','{}','[{"mode":"includes","value":"gather"}]','Collective scheduler.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',48,'multiprocessing Intro','multiprocessing sidesteps GIL with real processes mapping chunks across cores for CPU-bound work like hashing images.','with Pool() as p:\n    out=p.map(hash_file,paths)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=48),'mcq','Which workload benefits from multiprocessing over threads?','{"options":["network IO waiting","CPU-bound computation","sleep timers","file downloads"]}','{"answer":1}','[]','GIL-bound math.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',49,'repr and str Conventions','__repr__ targets developers ideally eval-able while __str__ targets users falling back to repr when missing.','def __repr__(self):\n    return f"Point({self.x},{self.y})"')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=49),'mcq','Which dunder shows in REPL without print?','{"options":["__str__","__repr__","__format__","__display__"]}','{"answer":1}','[]','Developer representation wins.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',50,'property Decorator','@property exposes computed attributes with validation while NAME.setter guards assignment keeping API stable as internals evolve.','class Circle:\n    @property\n    def area(self): return math.pi*self.r**2')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=50),'complete','Expose balance as read-only attribute.','{"starter":"@___\\ndef balance(self): return self._bal"}','{}','[{"mode":"includes","value":"property"}]','Attribute-like accessor decorator.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',51,'Lockfiles','Pin exact versions in requirements.lock for reproducible builds across machines.','pip freeze > requirements.lock')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=51),'mcq','Why lock versions?','{"options":["style","reproducibility","speed","license"]}','{"answer":1}','[]','Same everywhere.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',52,'pyproject.toml','Modern packaging config lives in pyproject replacing setup.py declaratively.','[project]\nname="app"\nrequires-python=">=3.11"')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=52),'complete','Declare minimum Python.','{"starter":"requires-python=\"___3.11\""}','{}','[{"mode":"includes","value":">="}]','At least operator.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',53,'dataclasses field','field(default_factory=list) avoids shared mutable default bug across instances.','@dataclass\nclass T: items:list=field(default_factory=list)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=53),'mcq','Mutable default without factory causes?','{"options":["syntax error","shared state","slower","warning only"]}','{"answer":1}','[]','One list everywhere.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',54,'slots=True','slots=True preallocates attribute slots cutting memory and speeding access on many-instance classes.','@dataclass(slots=True)\nclass P: x:int')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=54),'mcq','__slots__ trades what for memory?','{"options":["speed","dynamic attrs","inheritance","repr"]}','{"answer":1}','[]','No dict anymore.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',55,'Protocol Typing','Protocol defines structural interfaces: any object matching shape passes without inheritance.','def draw(s:Drawable)... class Drawable(Protocol): def draw(self):...')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=55),'mcq','Protocols match by?','{"options":["inheritance","shape","name","hash"]}','{"answer":1}','[]','Duck typing formalized.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',56,'Generic Classes','class Repo[T] or Generic[T] types containers parameterized per instance.','class Repo(Generic[T]):\n def get(self,id:str)->T:...')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=56),'complete','Parameterize over type variable.','{"starter":"class Repo(___):"}','{}','[{"mode":"regex","value":"Generic\\[T\\]|\\[T\\]"}]','Bracketed T forms.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',57,'TypeVar Bounds','TypeVar("T", bound=Shape) restricts generics to a family enabling method calls inside.','T=TypeVar("T",bound=Shape)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=57),'mcq','bound= guarantees what inside body?','{"options":["nothing","Shape interface available","immutability","size"]}','{"answer":1}','[]','Callable members known.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',58,'cast and ignore','cast() documents intent for checkers zero runtime; targeted ignore comments beat blanket disables.','x=cast(int,raw) # checked upstream')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=58),'mcq','cast() executes at runtime?','{"options":["yes converts","no identity hint","raises if wrong","logs"]}','{"answer":1}','[]','Pure annotation.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',59,'enum module','Enum classes group named constants; auto() assigns values Flag combines bit flags.','class Color(Enum): RED=auto()\nclass Perms(Flag): R=4;W=2;X=1')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=59),'mcq','Which base supports | combining members?','{"options":["Enum","IntEnum","Flag","StrEnum"]}','{"answer":2}','[]','Bitwise set semantics.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',60,'Timezone-aware datetimes','Always attach tzinfo via timezone.utc store UTC convert at edges avoiding naive ambiguity.','datetime.now(timezone.utc).astimezone()')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=60),'complete','Build UTC-now stamp.','{"starter":"datetime.now(___)"}','{}','[{"mode":"includes","value":"timezone.utc"}]','UTC constant path.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',61,'zoneinfo Database','ZoneInfo("Europe/Paris") resolves real rules including DST from system tz database.','dt.astimezone(ZoneInfo("Asia/Tokyo"))')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=61),'mcq','zoneinfo handles which correctly?','{"options":["leap seconds","DST shifts","formats","locales"]}','{"answer":1}','[]','Seasonal hour jumps.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',62,'decimal Contexts','getcontext().prec controls global precision; localcontext scopes temporary settings money-safe math.','with localcontext() as c: c.prec=30; ...')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=62),'mcq','Decimal beats float for?','{"options":["speed","exact decimal fractions","memory","range"]}','{"answer":1}','[]','0.1 problem solved.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',63,'fractions','Fraction keeps exact rationals 1/3 never rounding ideal for combinatorics proofs.','Fraction(1,3)+Fraction(1,6)==Fraction(1,2)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=63),'output','Value of Fraction(2,4) normalized?','{"code":"simplification question"}','{"answer":"1/2"}','[]','Auto-reduced.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',64,'statistics Module','mean median stdev quantiles ship stdlib covering dashboards without numpy dependency.','stdev([1,2,3,4]) // ~1.29')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=64),'mcq','pstdev versus stdev divides by?','{"options":["n vs n-1","same","n+1","2n"]}','{"answer":0}','[]','Population vs sample.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',65,'secrets vs random','random is predictable MT19937; secrets token_bytes choice power tokens OTP codes.','secrets.token_urlsafe(32)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=65),'complete','Generate URL-safe random token.','{"starter":"secrets.token___(32)"}','{}','[{"mode":"includes","value":"urlsafe"}]','Web-safe flavor.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',66,'hashlib hmac','sha256 digests verify integrity hmac adds keyed signatures verifying authenticity not just content.','hmac.new(key,msg,sha256).hexdigest()')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=66),'mcq','HMAC adds what beyond hash?','{"options":["length","secret key","compression","salt"]}','{"answer":1}','[]','Authenticity key.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',67,'base64 Pitfalls','b64encode pads = and is NOT encryption; urlsafe_b64encode swaps +/ chars for tokens.','base64.urlsafe_b64encode(b).rstrip(b"=")')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=67),'mcq','base64 provides confidentiality?','{"options":["yes","no encoding only","with key","rot13 stronger"]}','{"answer":1}','[]','Readable by anyone.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',68,'urllib.parse urlencode','urlencode builds querystrings quoting safely; parse_qsl round-trips decoding plus signs properly.','urlencode({"q":"a b"}) # q=a+b')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=68),'complete','Parse querystring back to pairs.','{"starter":"parse___(qs)"}','{}','[{"mode":"includes","value":"qsl"}]','List-of-pairs parser.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',69,'socket TCP Echo','socket.create_server binds accept loop; recv send bytes protocol yours to define frame carefully.','conn,addr=srv.accept(); data=conn.recv(1024)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=69),'order','Order server socket lifecycle.','{"items":["create_server","accept","recv","send reply"]}','{"order":[0,1,2,3]}','[]','Bind then converse.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',70,'Threading Mix-in Server','socketserver ThreadingMixIn spawns thread per connection demo-grade concurrency trivially.','class Srv(ThreadingMixIn,TCPServer): daemon_threads=True')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=70),'mcq','daemon_threads=True means threads die when?','{"options":["on error","process exits","timeout","never"]}','{"answer":1}','[]','No waiting at shutdown.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',71,'subprocess Safety','run(list_args) avoids shell injection; shell=True string concat is the vuln capture output text kwarg.','subprocess.run(["git","log"],capture_output=True,text=True)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=71),'mcq','shell=True danger source?','{"options":["slow","injected metacharacters","no stdout","licensing"]}','{"answer":1}','[]','; rm -rf classic.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',72,'signal Graceful Shutdown','signal.signal SIGTERM handler flips running flag letting loops finish requests cleanly before exit.','signal.signal(signal.SIGTERM, lambda *a: shutdown.set())')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=72),'complete','Terminate signal constant name.','{"starter":"signal.___, handler)"}','{}','[{"mode":"includes","value":"SIGTERM"}]','Polite kill number 15.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',73,'atexit Hooks','atexit.register runs cleanup on normal interpreter exit not signals kills so pair with handlers.','atexit.register(conn.close)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=73),'mcq','atexit fires on SIGKILL?','{"options":["yes","no hard kill skips it","debug only"]}','{"answer":1}','[]','Uncatchable kill.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',74,'dictConfig Logging','logging.config.dictConfig centralizes formatters handlers levels one JSON-ish dict applied once.','dictConfig({"version":1,"handlers":{"f":{"class":"logging.FileHandler"}}})')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=74),'mcq','Dict config version key required value?','{"options":[1,"1.0","latest","none"]}','{"answer":0}','[]','Schema revision integer one.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',75,'Progress Carriage Return','print(end="") rewrites the same line showing percent progress; pad trailing spaces to clear ghost digits.','print(f"{pct:3d}%", end="\r")')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=75),'complete','Escape that returns cursor to line start.','{"starter":"end=\"\\___\""}','{}','[{"mode":"includes","value":"r"}]','Carriage return letter.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',76,'argparse Subcommands','add_subparsers powers git-style CLIs dispatching per verb help per command.','sub=p.add_subparsers(); p1=sub.add_parser("sync")')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=76),'mcq','Git-like verbs need which feature?','{"options":["positional loops","subparsers","nested argparse objects","flags only"]}','{"answer":1}','[]','Command dispatcher.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',77,'Env Files Loading','Parse KEY=VAL lines skipping comments into os.environ fallback defaults twelve-factor style.','os.environ.setdefault("PORT","8787")')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=77),'complete','Default when env missing.','{"starter":"os.environ.___default(\"PORT\",\"8787\")"}','{}','[{"mode":"includes","value":"set"}]','Only-if-absent setter.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',78,'sqlite3 Stdlib CRUD','sqlite3.connect executes parameterized ? placeholders commit transactions context-manager auto rollback on error.','con.execute("insert into t values(?)",(v,)); con.commit()')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=78),'mcq','With con: block commits or rolls back automatically?','{"options":["commits success rollback error","always rollback","manual only","noop"]}','{"answer":0}','[]','Context magic.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',79,'ExitStack Multi Cleanup','ExitStack stacks many context managers dynamic counts ensuring reverse-order teardown all-or-nothing.','with ExitStack() as st:\n f1=st.enter_context(open(a))')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=79),'mcq','ExitStack unwinds order?','{"options":["insertion","reverse insertion","random","parallel"]}','{"answer":1}','[]','Last-in-first-out.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',80,'singledispatch Overloads','functools.singledispatch routes calls by first argument type registering implementations per class clean OOP-free branching.','@sd.register\n_(df: pd.DataFrame): ...')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=80),'complete','Decorator registering alternate impl.','{"starter":"dispatch.___(...)"}','{}','[{"mode":"includes","value":"register"}]','Add-type keyword.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',81,'Iterator Protocol Class','Implement __iter__ returning self plus __next__ raising StopIteration makes objects for-loop ready.','def __next__(self):\n if done: raise StopIteration\n return v')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=81),'complete','Signal exhaustion exception name.','{"starter":"raise ___Iteration"}','{}','[{"mode":"includes","value":"Stop"}]','Loop-stop sentinel.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',82,'Generator close throw','gen.close injects GeneratorExit inside finally blocks release resources; throw raises at yield point.','try: yield\nfinally: file.close()')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=82),'mcq','close() triggers which exception inside?','{"options":["ValueError","GeneratorExit","StopIteration","RuntimeError"]}','{"answer":1}','[]','Special exit signal.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',83,'asyncio Queues','asyncio.Queue joins producer consumer coroutines put get await backpressure naturally bounded.','q=asyncio.Queue(maxsize=100)\nawait q.put(item); item=await q.get()')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=83),'mcq','Bounded full queue put does what?','{"options":["drops","awaits space","raises instantly","loops busy"]}','{"answer":1}','[]','Suspends producer politely.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',84,'ThreadPoolExecutor IO','Threads shine waiting on network disk; map submits callables collecting results order preserved.','with ThreadPoolExecutor(8) as ex: list(ex.map(fetch,urls))')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=84),'mcq','map results ordered how?','{"options":["completion","submission order","random","reversed"]}','{"answer":1}','[]','Input sequence kept.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',85,'Lock Condition Primitives','Lock guards critical sections Condition waits notifies cross-thread events beyond booleans.','cond=Condition(); cond.wait_for(lambda:ready)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=85),'complete','Block until predicate true.','{"starter":"cond.wait___(pred)"}','{}','[{"mode":"includes","value":"_for"}]','Predicate waiter suffix.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',86,'queue.Queue Workers Sentinels','thread-safe Queue feeds worker pool None sentinel tells workers exit gracefully after drain.','while (item:=q.get()) is not None: work(item)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=86),'mcq','Sentinel value convention?','{"options":["empty string","None","zero","-1 always"]}','{"answer":1}','[]','Universal stop object.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',87,'runtime_checkable Protocol','runtime_checkable lets isinstance test structural protocols though methods existence only not signatures.','@runtime_checkable class D(Protocol): def draw():..')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=87),'mcq','isinstance protocol check verifies?','{"options":["signatures deeply","attribute presence","behavior","types of returns"]}','{"answer":1}','[]','Names only shallow.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',88,'pytest Fixtures Parametrize','Fixtures inject setup via args parametrize multiplies cases one function many inputs expected outputs.','@pytest.mark.parametrize("n,out",[1,2],[2,4])')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=88),'complete','Decorator multiplying test cases.','{"starter":"@pytest.mark.___"}','{}','[{"mode":"includes","value":"parametrize"}]','Case-multiplier mark.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',89,'mock patch Boundaries','monkeypatch fixture replaces env attributes restoring after test keeping suites isolated hermetic.','monkeypatch.setattr(mod,"fetch",fake)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=89),'mcq','Patching restores originals when?','{"options":["never","test end automatic","explicit only","session end"]}','{"answer":1}','[]','Fixture teardown.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',90,'Coverage Branch Mode','branch coverage measures both decision paths taken not just line touches surfacing untested else arms.','pytest --cov --cov-branch')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=90),'mcq','Branch coverage tracks?','{"options":["lines hit","true AND false paths","imports","perf"]}','{"answer":1}','[]','Every fork direction.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',91,'cProfile Hotspots','cProfile stats sorts cumulative exposing slowest callees optimize algorithms first constants second.','python -m cProfile -s cumtime app.py')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=91),'mcq','Sort by cumtime reveals?','{"options":["self time","function plus children total","allocation","IO bytes"]}','{"answer":1}','[]','Whole subtree cost.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',92,'Weakref Caches','weakref.WeakValueDictionary caches letting GC reclaim unreferenced values preventing leak-by-cache.','cache=weakref.WeakValueDictionary()')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=92),'mcq','Weak cache entries vanish when?','{"options":["timeout","no strong refs remain","process restarts","LRU full"]}','{"answer":1}','[]','GC decides.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',93,'Pickle Security','pickle.load executes arbitrary code never unpickle untrusted data prefer JSON boundary formats.','json.loads(untrusted) instead')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=93),'mcq','Unpickling attacker data risks?','{"options":["crash only","code execution","slow reads","license issues"]}','{"answer":1}','[]','RCE classic.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',94,'Manual JSON Guards','Validate shape keys types explicitly at boundaries raising clear errors before business logic trusts payload.','if "id" not in obj or not isinstance(obj["id"],int): raise Bad')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=94),'order','Order boundary validation steps.','{"items":["check keys exist","check value types","normalize shapes","proceed logic"]}','{"order":[0,1,2,3]}','[]','Presence, type, shape, go.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',95,'CLI Exit Codes','sys.exit(0) success nonzero failure codes script pipelines grep-able automation contracts documented per code.','sys.exit(2) # usage error convention')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=95),'mcq','Convention exit code 0 means?','{"options":["error","success","retry","fatal only"]}','{"answer":1}','[]','Unix happy path.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',96,'console_scripts Entry Points','project.scripts table installs shell commands pointing at functions pipx-friendly distribution.','[project.scripts]\napp="app.cli:main"')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=96),'complete','Table linking command names.','{"starter":"[project.___]"}','{}','[{"mode":"includes","value":"scripts"}]','Executable declarations.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',97,'src Layout','src/ package layout prevents accidental imports of uninstalled code tests run against installed wheel reality.','src/app/__init__.py + tests outside')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=97),'mcq','src layout primarily prevents?','{"options":["long imports","testing wrong local copy","circular imports","lint errors"]}','{"answer":1}','[]','Import shadowing trap.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',98,'Formatting ruff black','Opinionated formatters end style debates run in CI diff-clean gatekeeping review focus logic.','ruff format . && ruff check .')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=98),'mcq','Auto-formatting biggest team win?','{"options":["beauty","review diff focus","speed","smaller files"]}','{"answer":1}','[]','No style nitpicks.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',99,'breakpoint pdb','breakpoint() builtin drops into pdb inspecting locals stepping n next c continue p print expr.','breakpoint(); u=x+y # inspect here')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=99),'mcq','pdb continue command letter?','{"options":["c","g","r","f"]}','{"answer":0}','[]','Single letter run-to-end.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('python',100,'Ship It Checklist','Types pass lint clean tests green coverage stable changelog tagged wheel built published semantic version discipline.','tag semver push build upload')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='python' AND level_num=100),'order','Order release pipeline tail.','{"items":["merge green CI","tag semver","build artifacts","publish index"]}','{"order":[0,1,2,3]}','[]','Gate, stamp, pack, ship.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',1,'SELECT Basics','SELECT chooses columns FROM a table. Star means all columns but production queries list exactly what they need. AS renames output columns and DISTINCT collapses duplicate rows.','SELECT username, xp FROM users;
SELECT username AS player FROM users;
SELECT DISTINCT language FROM lessons;')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=1),'mcq','What does SELECT * return?','{"options":["one column","all columns","all tables","row count"]}','{"answer":1}','[]','Star expands to everything available.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',2,'WHERE Filtering','WHERE keeps rows matching conditions. Combine with AND and OR, use IN for membership, BETWEEN for ranges, LIKE with percent wildcards for patterns and IS NULL for missing values since equals never matches NULL.','SELECT username FROM users WHERE xp > 500;
SELECT * FROM lessons WHERE language IN ("html", "css");
SELECT * FROM users WHERE username LIKE "a%";
SELECT * FROM messages WHERE read_at IS NULL;')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=2),'output','Which operator pair finds missing values?','{"code":"WHERE read_at ???"}','{"answer":"IS NULL"}','[]','Two words.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',3,'Ordering and Paging','ORDER BY sorts by columns ascending or descending with ties broken by later keys. LIMIT caps row count and OFFSET skips pages powering pagination interfaces.','SELECT username, xp FROM users ORDER BY xp DESC LIMIT 10;
SELECT title FROM lessons ORDER BY language ASC, level_num DESC;
SELECT * FROM snippets ORDER BY created_at DESC LIMIT 20 OFFSET 40;')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=3),'complete','Show the top ten users by xp, highest first.','{"starter":"SELECT username, xp FROM users ORDER BY xp ___ LIMIT ___;"}','{}','[{"mode":"regex","value":"DESC"},{"mode":"regex","value":"LIMIT\\s+10"}]','Descending direction and count of ten.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',4,'Aggregate Functions','Aggregates collapse many rows into one summary: COUNT counts, SUM totals, AVG averages and MIN MAX bound. They ignore NULL inputs which often saves you a filter step.','SELECT COUNT(*) FROM submissions;
SELECT AVG(xp) FROM users WHERE banned = 0;
SELECT MAX(score) FROM progress;')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=4),'mcq','Which aggregate reports the middle tendency most sensitive to outliers?','{"options":["COUNT","MIN","AVG","MAX"]}','{"answer":2}','[]','It divides a sum by a count.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',5,'GROUP BY and HAVING','GROUP BY partitions rows so aggregates compute per bucket. Every selected column outside aggregates must appear in GROUP BY. HAVING filters groups after aggregation while WHERE filters rows before grouping.','SELECT language, COUNT(*) AS total FROM lessons GROUP BY language;
SELECT user_id, SUM(score) AS s FROM progress GROUP BY user_id HAVING SUM(score) > 100;')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=5),'output','Which clause filters groups after aggregation?','{"code":"GROUP BY user_id ??? SUM(score) > 100"}','{"answer":"HAVING"}','[]','One word, starts with H.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',6,'INNER JOIN','JOIN merges rows from two tables wherever keys match and ON states the condition. Table aliases keep long queries readable and joined columns disambiguate shared names.','SELECT u.username, l.title
FROM progress p
JOIN users u ON u.id = p.user_id
JOIN lessons l ON l.id = p.lesson_id
WHERE p.passed = 1;')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=6),'complete','Complete the join condition linking progress to users.','{"starter":"SELECT u.username\nFROM progress p\nJOIN users u ON u.id ___ p.user_id;"}','{}','[{"mode":"regex","value":"ON\\s+u\\.id\\s*=\\s*p\\.user_id"}]','Equality between the key columns.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',7,'OUTER JOINS','LEFT JOIN keeps every left row filling missing right sides with NULL, perfect for finding gaps. RIGHT mirrors it and FULL keeps both sides. Filtering the NULL side detects orphans.','SELECT u.username, m.body
FROM users u
LEFT JOIN messages m ON m.recipient_id = u.id;

SELECT l.title
FROM lessons l
LEFT JOIN progress p ON p.lesson_id = l.id
WHERE p.user_id IS NULL;')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=7),'mcq','Which join lists ALL customers plus any matching orders, if any?','{"options":["INNER JOIN","LEFT JOIN","CROSS JOIN","SELF JOIN"]}','{"answer":1}','[]','Customers are the left side.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',8,'Modifying Data','INSERT adds rows listing columns explicitly, UPDATE changes matched rows and DELETE removes them. Guard both with WHERE because forgetting it hits every row. Transactions wrap multi-step changes so failures roll back cleanly.','INSERT INTO users (id, username) VALUES ("u1", "ada");
UPDATE users SET xp = xp + 20 WHERE id = "u1";
DELETE FROM sessions WHERE expires_at < datetime("now");
BEGIN;
COMMIT;')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=8),'fix','This update should give user u1 twenty xp but currently rewrites everyone. Add the guard.','{"buggy":"UPDATE users SET xp = xp + 20;"}','{}','[{"mode":"includes","value":"WHERE"},{"mode":"regex","value":"id\\s*=\\s*\"u1\"|user_id\\s*=\\s*\"u1\""}]','WHERE id matches the target.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',9,'Subqueries','Queries nest inside queries: scalar subqueries feed single values, IN lists test membership, EXISTS checks correlation efficiently and derived tables act as temporary inline views.','SELECT username FROM users
WHERE xp > (SELECT AVG(xp) FROM users);

SELECT title FROM lessons
WHERE id IN (SELECT lesson_id FROM progress WHERE passed = 1);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=9),'output','Which keyword checks row existence efficiently in a correlated subquery?','{"code":"WHERE ??? (SELECT 1 FROM friendships f ...)"}','{"answer":"EXISTS"}','[]','Six letters, verb-like.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',10,'Indexes and Schema Design','Indexes accelerate lookups at some write cost: CREATE INDEX on hot filter and join columns. Primary keys identify rows, foreign keys protect relationships and normalization removes duplication by splitting entities logically.','CREATE INDEX idx_progress_user ON progress(user_id);
CREATE INDEX idx_messages_recipient ON messages(recipient_id, read_at);
EXPLAIN QUERY PLAN SELECT * FROM progress WHERE user_id = "u1";')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=10),'order','Order the steps of adding an index and verifying its use.','{"items":["Decide the hot query pattern","CREATE INDEX idx_x ON t(col);","Run EXPLAIN QUERY PLAN","Confirm index appears in plan"]}','{"order":[0,1,2,3]}','[]','Measure intent, create, verify.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',11,'ROW_NUMBER','ROW_NUMBER() OVER(ORDER BY x) assigns unique sequential ranks even over ties, enabling top-N-per-group queries.','SELECT username,\n  ROW_NUMBER() OVER(ORDER BY xp DESC) AS pos\nFROM users;')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=11),'output','Which clause supplies the sort order inside the window?','{"code":"OVER(??? BY xp)"}','{"answer":"ORDER"}','[]','Same keyword as query sorting.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',12,'RANK DENSE_RANK','RANK leaves gaps after ties while DENSE_RANK never skips numbers; choose based on whether 1,2,2,4 or 1,2,2,3 fits semantics.','RANK() OVER(ORDER BY score DESC),\nDENSE_RANK() OVER(ORDER BY score DESC)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=12),'mcq','Scores 9,9,7: DENSE_RANK gives third row which number?','{"options":["3","2","4","1"]}','{"answer":1}','[]','No gaps version.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',13,'LAG LEAD','LAG peeks at previous rows LEAD at following ones computing deltas and streak transitions entirely in SQL.','xp - LAG(xp) OVER(ORDER BY day) AS daily_gain')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=13),'complete','Compare each row against its predecessor.','{"starter":"___(xp) OVER(ORDER BY d)"}','{}','[{"mode":"includes","value":"LAG"}]','Backwards peek.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',14,'Running Totals','SUM with empty ORDER BY partition accumulates row by row building running totals and moving windows without self joins.','SUM(amount) OVER(ORDER BY day\n  ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=14),'mcq','Default frame with ORDER BY in OVER ends where?','{"options":["next row only","current row","partition end","unbounded"]}','{"answer":1}','[]','Cumulative through present.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',15,'NTILE Buckets','NTILE(n) splits ordered rows into equal buckets quartiles deciles powering percentile reporting.','NTILE(4) OVER(ORDER BY xp DESC) AS quartile')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=15),'complete','Split players into four quartiles.','{"starter":"___(4) OVER(ORDER BY xp)"}','{}','[{"mode":"includes","value":"NTILE"}]','Tile the set.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',16,'FIRST_VALUE LAST_VALUE','Windowed first and last fetch boundary values per partition like opening price versus closing balance.','FIRST_VALUE(day) OVER(PARTITION BY uid ORDER BY d) AS start_day')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=16),'mcq','LAST_VALUE default frame causes what surprise?','{"options":["returns NULL always","sees only up to current row","whole partition","random row"]}','{"answer":1}','[]','Frame trap.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',17,'Multi Column Partitioning','PARTITION BY accepts multiple keys computing windows within composite groups like per-user-per-language progress.','COUNT(*) OVER(PARTITION BY user_id, language)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=17),'order','Order window function anatomy.','{"items":["function name","PARTITION BY keys","ORDER BY inside window"]}','{"order":[0,1,2]}','[]','What, group, sort.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',18,'CTEs WITH','Common table expressions name subqueries making complex logic readable and reusable within one statement.','WITH active AS (\n  SELECT * FROM users WHERE last_seen > date("now","-7 day")\n)\nSELECT * FROM active;')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=18),'complete','Introduce a named subquery.','{"starter":"___ top10 AS (...)"}','{}','[{"mode":"includes","value":"WITH"}]','Statement-opening keyword.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',19,'Recursive CTEs','Recursive CTE anchor plus self-referencing term walks trees org charts graphs with UNION ALL guarding infinite loops.','WITH RECURSIVE tree(id,path) AS (\n  SELECT id,name FROM folders WHERE parent IS NULL\n  UNION ALL\n  SELECT f.id, t.path||"/"||f.name\n  FROM folders f JOIN tree t ON f.parent=t.id\n)\nSELECT * FROM tree;')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=19),'mcq','Recursive CTE requires which keyword pair?','{"options":["LOOP REPEAT","RECURSIVE UNION ALL","WHILE JOIN","MAP REDUCE"]}','{"answer":1}','[]','Two words after WITH.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',20,'UNION vs UNION ALL','UNION deduplicates requiring extra sort work while UNION ALL streams everything faster when duplicates are impossible or desired.','SELECT lang FROM a\nUNION ALL\nSELECT lang FROM b')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=20),'output','Which returns rows faster when dupes cannot exist?','{"code":"UNION ???"}','{"answer":"ALL"}','[]','Skip dedupe pass.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',21,'INTERSECT EXCEPT','INTERSECT keeps common rows EXCEPT removes right-hand matches both deduplicating like UNION.','SELECT tag FROM a INTERSECT SELECT tag FROM b')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=21),'complete','Keep only tags shared by both sets.','{"starter":"... FROM a ___ SELECT ... FROM b"}','{}','[{"mode":"includes","value":"INTERSECT"}]','Overlap operator.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',22,'CASE Expressions','CASE WHEN chains inline conditionals into SELECT aggregates and pivots turning row data into columns.','SUM(CASE WHEN passed=1 THEN 1 ELSE 0 END) AS solved')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=22),'complete','Count only passed rows inside aggregate.','{"starter":"SUM(CASE WHEN passed=1 THEN 1 ___ 0 END)"}','{}','[{"mode":"includes","value":"ELSE"}]','Fallback arm keyword.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',23,'COALESCE NULLIF','COALESCE returns first non-null argument chaining defaults while NULLIF maps sentinel zeros to null for clean averages.','COALESCE(nickname, username, "anon")\nAVG(NULLIF(score,0))')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=23),'mcq','NULLIF(v,0) yields what when v equals zero?','{"options":["0","NULL","false","error"]}','{"answer":1}','[]','Converts sentinel to missing.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',24,'String Functions','concatenation upper lower substr length trim reshape display values though presentation ideally lives in application layer.','UPPER(SUBSTR(name,1,1)) || SUBSTR(name,2)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=24),'complete','Join two columns with a space between.','{"starter":"SELECT first ___ last FROM users;","flags":""}','{}','[{"mode":"regex","value":"\\|\\|"}]','Two pipes concatenate in SQLite.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',25,'ISO Date Storage','Store timestamps as ISO8601 UTC text or unix integers; comparisons then behave lexicographically correctly everywhere.','WHERE created_at >= datetime("now","-30 day")')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=25),'mcq','ISO date strings sort correctly with which comparison?','{"options":["numeric only","plain lexicographic","custom collation","never"]}','{"answer":1}','[]','Big-endian format gift.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',26,'Date Truncation Bucketing','date(value,"start of month") style modifiers bucket timestamps for grouping charts by day month week.','GROUP BY date(created_at, "start of day")')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=26),'complete','Bucket rows by calendar day.','{"starter":"date(ts, \"start of ___\")"}','{}','[{"mode":"includes","value":"day"}]','Smallest common bucket.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',27,'Grouping Expressions','GROUP BY accepts expressions not just columns enabling derived buckets while selected non-aggregates must appear verbatim.','GROUP BY strftime("%Y-%m", created_at)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=27),'fix','Selecting ungrouped raw column breaks strict mode. Wrap it in the same expression.','{"buggy":"SELECT created_at, COUNT(*)\\nFROM logs GROUP BY strftime(\"%Y-%m\",created_at);"}','{}','[{"mode":"regex","value":"strftime"}]','Match GROUP BY expression exactly.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',28,'EXISTS versus IN','EXISTS short-circuits on first match scaling better than IN lists for correlated checks and handles NULL gracefully.','WHERE EXISTS (\n  SELECT 1 FROM orders o WHERE o.uid=u.id\n)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=28),'mcq','Which construct silently drops results when the subquery returns NULL members?','{"options":["EXISTS","IN","JOIN","ANY"]}','{"answer":1}','[]','Three-valued logic trap.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',29,'NOT IN NULL Trap','NOT IN with any NULL in list returns nothing because x NOT IN (NULL) evaluates UNKNOWN; use NOT EXISTS instead.','WHERE id NOT IN (SELECT ref FROM t WHERE ref IS NOT NULL)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=29),'output','Safe alternative keyword pair?','{"code":"use NOT ??? instead"}','{"answer":"EXISTS"}','[]','Negated presence check.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',30,'Correlated UPDATE','UPDATE referencing outer table aliases updates targets from joined computed values in one statement.','UPDATE stats SET best = (\n  SELECT MAX(score) FROM runs r WHERE r.uid=stats.uid\n);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=30),'complete','Pull scalar from matching child row.','{"starter":"SET total = (SELECT SUM(amt) FROM l ___ l.uid=users.id)"}','{}','[{"mode":"includes","value":"WHERE"}]','Correlation predicate keyword.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',31,'Delete Duplicates Pattern','ROW_NUMBER partitioned by business key flagging >1 lets DELETE wipe extras keeping deterministic survivors.','DELETE FROM t WHERE id IN (\n  SELECT id FROM (\n    SELECT id, ROW_NUMBER() OVER(PARTITION BY email ORDER BY id) rn\n    FROM t\n  ) WHERE rn > 1\n);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=31),'mcq','Which rn values mark duplicates to delete?','{"options":["rn=1","rn>1","rn=0","all"]}','{"answer":1}','[]','First survives.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',32,'UPSERT ON CONFLICT','INSERT ON CONFLICT DO UPDATE atomically merges insert-or-update removing read-check-write races.','INSERT INTO kv(k,v) VALUES(?,?)\nON CONFLICT(k) DO UPDATE SET v=excluded.v;')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=32),'complete','Reference the failed-insert row values in update.','{"starter":"DO UPDATE SET v=___v.v;"}','{}','[{"mode":"includes","value":"excluded"}]','Special schema prefix.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',33,'CHECK Constraints','CHECK enforces domain rules at engine level catching bad app layers regardless of client bugs.','ALTER TABLE users ADD CHECK (xp >= 0);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=33),'complete','Forbid negative prices at schema level.','{"starter":"CREATE TABLE p(price INT ___(price>=0))"}','{}','[{"mode":"includes","value":"CHECK"}]','Rule keyword.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',34,'Composite UNIQUE','UNIQUE(a,b) permits repeated singles but bans exact pairs modeling membership uniqueness like one rating per user per snippet.','UNIQUE(user_id, snippet_id)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=34),'mcq','Composite unique allows duplicate of which member alone?','{"options":["none allowed","each individually","both together only rejected","first column"]}','{"answer":1}','[]','Only the full tuple conflicts.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',35,'DEFAULT and Generated Columns','DEFAULT fills omitted inserts while GENERATED ALWAYS AS computes derived columns maintained automatically.','price_cents INTEGER,\ntotal INTEGER GENERATED ALWAYS AS (qty*price_cents) STORED')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=35),'complete','Mark computed column as persisted.','{"starter":") STORED"}','{}','[{"mode":"includes","value":"STORED"}]','Virtual opposite word.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',36,'Composite Primary Keys','Pair keys model join tables naturally; every column participates in identity and foreign lookups.','PRIMARY KEY (student_id, course_id)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=36),'output','How many columns minimum make a composite key?','{"code":"composite key definition"}','{"answer":"two"}','[]','More than one.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',37,'Self-Referencing Trees','parent_id pointing to same table stores hierarchies; recursive CTEs or adjacency walking render depth.','CREATE TABLE folder(\n  id INTEGER PRIMARY KEY,\n  parent_id INTEGER REFERENCES folder(id)\n);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=37),'complete','Point child rows back at same table.','{"starter":"REFERENCES ___(id)"}','{}','[{"mode":"includes","value":"folder"}]','Its own table name.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',38,'Junction Tables','Many-to-many resolves into two FK columns composing the primary key, eliminating arrays-in-columns antipatterns.','CREATE TABLE enrollment(\n  student_id INT REFERENCES student(id),\n  course_id INT REFERENCES course(id),\n  PRIMARY KEY(student_id,course_id)\n);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=38),'mcq','Junction tables typically carry how many FKs?','{"options":["zero","one","two","four"]}','{"answer":2}','[]','One per side.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',39,'FK ON DELETE Actions','ON DELETE CASCADE removes children automatically, SET NULL orphans them intentionally, RESTRICT blocks deletion loudly.','FOREIGN KEY(uid) REFERENCES users(id) ON DELETE CASCADE')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=39),'complete','Auto-remove dependent rows with parent.','{"starter":"ON DELETE ___"}','{}','[{"mode":"includes","value":"CASCADE"}]','Waterfall word.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',40,'Views','Views save named queries presenting stable interfaces while hiding joins from consumers and simplifying permissions.','CREATE VIEW v_leaderboard AS\nSELECT username,xp FROM users WHERE banned=0 ORDER BY xp DESC;')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=40),'mcq','Standard views store what internally?','{"options":["data copies","the query only","indexes","snapshots"]}','{"answer":1}','[]','Virtual tables.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',41,'Index Leftmost Rule','Composite index (a,b,c) serves filters on a, ab, abc prefixes but skips scanning when leading column missing.','INDEX idx_msg(recipient_id, read_at) serves recipient-only too')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=41),'mcq','Index (a,b,c) fully serves WHERE on which filter?','{"options":["b only","c only","a AND b","b AND c"]}','{"answer":2}','[]','Must include leading column.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',42,'Covering Indexes','When index contains every selected column SQLite answers from index alone skipping table lookups marked by covering in plans.','CREATE INDEX cov ON progress(user_id) COVERING(score);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=42),'output','Covering indexes eliminate which costly step?','{"code":"skip ??? lookups"}','{"answer":"table"}','[]','Row fetch phase.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',43,'Reading EXPLAIN QUERY PLAN','EQ steps SCAN means full table walk while SEARCH USING INDEX confirms index usage; optimize worst offenders first.','EXPLAIN QUERY PLAN SELECT * FROM users WHERE xp>100;')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=43),'mcq','Which plan word signals a full scan?','{"options":["SEARCH","SCAN","LOOKUP","SEEK"]}','{"answer":1}','[]','Opposite of search here.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',44,'Transaction Discipline','BEGIN groups statements COMMIT seals ROLLBACK reverts ensuring multi-table changes succeed or vanish atomically.','BEGIN;\nUPDATE a...; UPDATE b...;\nCOMMIT;')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=44),'complete','Undo partial failure explicitly.','{"starter":"___;"}','{}','[{"mode":"includes","value":"ROLLBACK"}]','Reverse transaction keyword.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',45,'Isolation Anomalies','Read phenomena dirty reads non-repeatable reads phantoms escalate with weaker isolation levels informing locking strategy.','SERIALIZABLE > REPEATABLE READ > READ COMMITTED > READ UNCOMMITTED')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=45),'order','Order levels strongest to weakest.','{"items":["SERIALIZABLE","REPEATABLE READ","READ UNCOMMITTED"]}','{"order":[0,1,2]}','[]','Strictest first.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',46,'First Normal Form','1NF demands atomic cells no repeating groups; split comma-separated tags into child rows.','bad: tags="css,html"\ngood: rows in article_tags')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=46),'mcq','Storing comma separated lists violates which form?','{"options":["1NF","2NF","3NF","BCNF"]}','{"answer":0}','[]','Atomicity rule.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',47,'Second Normal Form','2NF removes partial dependencies where non-key columns rely on part of a composite key.','rating depends on (user,snippet) fully — fine\nuser_name depending only on user_id — move out')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=47),'complete','Dependencies covering only PART of the key violate which normal form?','{"starter":"That violates ___NF"}','{}','[{"mode":"includes","value":"2"}]','Partial dependency form.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',48,'Third Normal Form','3NF bans transitive dependencies where non-key columns determine other non-keys; zip code implying city belongs elsewhere.','city depends on zip, zip on id -> move city+zip out')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=48),'mcq','Non-key determining non-key describes which violation?','{"options":["partial","transitive","atomic","reflexive"]}','{"answer":1}','[]','Chain through middle column.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',49,'Deliberate Denormalization','Read replicas counters and cached sums trade write complexity for read speed measured against real traffic not guesses.','threads.reply_count updated via trigger')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=49),'mcq','Denormalization primarily buys what?','{"options":["storage savings","read performance","write speed","consistency"]}','{"answer":1}','[]','Faster queries pay price at writes.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',50,'Safe Migrations','Ship additive nullable columns first backfill in batches then enforce constraints avoiding long locks on live tables.','1 add nullable col\n2 backfill batches\n3 set NOT NULL with default')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=50),'order','Order safe migration phases.','{"items":["add nullable column","backfill in batches","enforce constraint"]}','{"order":[0,1,2]}','[]','Widen, fill, tighten.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',51,'Window Frames RANGE vs ROWS','ROWS counts physical rows RANGE groups peer values; RANGE with ORDER BY defaults to current peer group inclusive.','ROWS BETWEEN 2 PRECEDING AND CURRENT ROW')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=51),'mcq','Default frame with ORDER BY includes?','{"options":["next row","current peers back to partition start","only current","random"]}','{"answer":1}','[]','Cumulative peers.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',52,'EXCLUDE Clause','EXCLUDE CURRENT ROW / GROUP trims boundary rows from frames refining moving averages excluding self.','ROWS BETWEEN 3 PRECEDING AND CURRENT ROW EXCLUDE CURRENT ROW')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=52),'complete','Frame keyword dropping a row.','{"starter":"EXCLUDE ___ ROW"}','{}','[{"mode":"includes","value":"CURRENT"}]','Which row to drop.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',53,'GROUPING SETS ROLLUP','ROLLUP adds subtotals grand total; GROUPING SETS picks exact aggregation combos replacing multi-union reports.','GROUP BY ROLLUP(language, year)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=53),'mcq','ROLLUP(a,b) produces how many grouping levels?','{"options":["1","2","3","4"]}','{"answer":2}','[]','a,b then a then grand.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',54,'STRING_AGG Ordered Lists','Aggregate concatenation with ORDER BY inside builds comma lists per group deterministic ordering matters.','STRING_AGG(username,", " ORDER BY xp DESC)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=54),'complete','Separator argument position first.','{"starter":"STRING_AGG(name, ___)"}','{}','[{"mode":"includes","value":","}]','Glue string.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',55,'JSON1 Extraction','json_extract path queries JSON columns json_each expands arrays rows enabling hybrid document querying.','json_extract(payload, "$.user.id")')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=55),'complete','Root-of-document path token.','{"starter":"json_extract(p,\"___user.id\")"}','{}','[{"mode":"includes","value":"$"}]','Dollar prefix.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',56,'FTS External Content','FTS5 content= tables index external rowid-linked docs avoiding duplicate storage triggers keep sync.','CREATE VIRTUAL TABLE f USING fts5(t,content=lessons,content_rowid=id)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=56),'mcq','External content FTS stores?','{"options":["copies of text","index only","rowids only","nothing"]}','{"answer":1}','[]','Lean inverted index.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',57,'bm25 Ranking Snippets','ORDER BY bm25(fts) ranks relevance while snippet() highlights matched fragments building search UX server-side pure.','snippet(fts, 0, "<b>", "</b>", "...", 12)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=57),'complete','Relevance ranking function name.','{"starter":"ORDER BY ___(fts)"}','{}','[{"mode":"includes","value":"bm25"}]','Probabilistic ranker.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',58,'Partial Indexes','WHERE clause on index limits entries covering hot subset tiny fast targeted like unread mail only.','CREATE INDEX idx_unread ON msg(id) WHERE read_at IS NULL')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=58),'complete','Index filter keyword.','{"starter":"CREATE INDEX ... ___ read_at IS NULL"}','{}','[{"mode":"includes","value":"WHERE"}]','Condition suffix.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',59,'Expression Indexes','Index on lower(email) makes case-insensitive lookups use index instead of scan normalizing at write time.','CREATE INDEX ON users(lower(email))')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=59),'complete','Case-fold function inside index.','{"starter":"ON users(___email))"}','{}','[{"mode":"includes","value":"lower"}]','Lowercase fn.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',60,'B-tree Intuition','Sorted page tree binary-search style O(log n) range scans read sequentially leaf-to-leaf fast both point and ranges.','root -> branch -> sorted leaves linked')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=60),'order','Order b-tree lookup descent.','{"items":["root page","branch page","leaf page","row data"]}','{"order":[0,1,2,3]}','[]','Top to bottom.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',61,'Partitioning Concepts','Range/list/hash partitions split giant tables pruning scans archiving old data transparently via views.','PARTITION BY RANGE (created_at)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=61),'mcq','Partition pruning means?','{"options":["delete data","scan only relevant partitions","compress","replicate"]}','{"answer":1}','[]','Skip irrelevant chunks.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',62,'Sharding Key Choice','Shard by tenant or hash user distributing writes; cross-shard joins become app-level pain choose dimension matching access.','tenant_id % shard_count routing')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=62),'mcq','Bad sharding key causes?','{"options":["uniform load","hotspots skew","faster reads","no effect"]}','{"answer":1}','[]','Celebrity tenant problem.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',63,'Replication Lag Reality','Replicas trail primary; read-your-writes needs sticky routing session pinning after user mutations.','route writes->primary, reads->replica, sticky post-write')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=63),'mcq','User edits profile then reload sees stale on replica. Fix?','{"options":["wait longer","pin reads to primary briefly","write twice","ignore"]}','{"answer":1}','[]','Sticky window.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',64,'N+1 Detection Fix','Loop issuing per-row SELECTs murders latency batch with IN (...) single query map results back in app code.','SELECT * FROM t WHERE id IN (?,?..) then map')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=64),'complete','Batch fetch operator.','{"starter":"WHERE id ___ (...)"}','{}','[{"mode":"includes","value":"IN"}]','Membership keyword.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',65,'Bulk Insert Chunks','Multi-row INSERT VALUES batches cut round trips chunk ~500 respecting parameter limits drivers enforce.','INSERT INTO t VALUES (?,?,),(?,?)... x500')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=65),'mcq','Why chunk bulk inserts?','{"options":["style","parameter count limits","locks","licenses"]}','{"answer":1}','[]','Bound variable caps.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',66,'UPDATE FROM Join','UPDATE...FROM merges computed values joined from CTE staging sets bulk transformations set-based not looped.','UPDATE t SET v=s.v FROM staged s WHERE s.id=t.id')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=66),'complete','Clause joining source dataset.','{"starter":"UPDATE t SET v=s.v ___ staged s"}','{}','[{"mode":"includes","value":"FROM"}]','Source introduction.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',67,'Soft Deletes Pattern','deleted_at timestamp + filtered views + partial indexes keep history while queries see live set consistently.','WHERE deleted_at IS NULL everywhere via view')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=67),'mcq','Soft delete risk if forgotten filter?','{"options":["slower","ghost rows appear","crash","lock"]}','{"answer":1}','[]','Deleted data leaks.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',68,'Audit Trigger History','AFTER UPDATE trigger inserts old row into history table immutable timeline who-changed-what compliance ready.','CREATE TRIGGER ... AFTER UPDATE ON t BEGIN INSERT INTO t_hist...')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=68),'complete','Trigger timing for capturing changes.','{"starter":"AFTER ___ ON t"}','{}','[{"mode":"includes","value":"UPDATE"}]','Mutation event.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',69,'Optimistic Locking','version column compare-and-swap update checks affected rows =1 else conflict retry no locks held reading long.','UPDATE t SET v=v+1 WHERE id=? AND v=?')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=69),'mcq','Zero affected rows after optimistic update means?','{"options":["success","someone changed it","syntax error","no table"]}','{"answer":1}','[]','Race lost.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',70,'Materialized Summary Tables','Triggers or cron maintain pre-aggregated counters dashboards read O(1) accepting slight staleness tradeoff documented.','stats table updated by trigger on insert')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=70),'mcq','Summary tables trade freshness for?','{"options":["consistency","read speed","disk savings","security"]}','{"answer":1}','[]','Precomputed answers.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',71,'Star Schema Basics','Fact rows of events join dimension tables descriptive attributes OLAP star pattern queries slice dice fast.','fact_sales -> dim_date, dim_user, dim_product')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=71),'mcq','Star schema center table is the?','{"options":["dimension","fact","index","view"]}','{"answer":1}','[]','Measurements live here.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',72,'SCD Type 2','Slowly changing dimensions keep valid_from/to rows per version preserving history answering as-was questions.','valid_from <= date AND valid_to > date')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=72),'complete','SCD type that keeps full history number?','{"starter":"SCD Type ___"}','{}','[{"mode":"includes","value":"2"}]','One plus one.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',73,'Cohort Queries','First-action month per user joined back to activity months matrix retention visualization SQL-only analytics.','GROUP BY cohort_month, activity_month')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=73),'mcq','Retention matrix axes are?','{"options":["user vs admin","cohort month vs activity month","product vs price","none"]}','{"answer":1}','[]','When joined vs when active.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',74,'Funnel Conditional Aggregation','SUM(CASE step) across grouped sessions computes funnel conversion drops without fancy tooling.','SUM(CASE WHEN step=2 THEN 1 ELSE 0 END)*100/SUM(step>=1)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=74),'complete','Percent conversion operator.','{"starter":"* 100 / total"}','{}','[{"mode":"includes","value":"100"}]','Multiply by hundred.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',75,'Sessionization Gaps Islands','New session when gap exceeds timeout: LAG previous ts diff bucket cumulative sum islands technique classic.','CASE WHEN ts - lag > 30min THEN 1 ELSE 0 END SUM OVER')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=75),'mcq','Gaps-and-islands core primitive pair?','{"options":["LAG + running SUM","JOIN + UNION","LIKE + TRIM","PIVOT + CUBE"]}','{"answer":0}','[]','Peek backwards accumulate.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',76,'Keep Latest Row Dedupe','ROW_NUMBER over business key ORDER BY updated DESC keeping rn=1 deletes stale duplicates deterministic survives reruns.','QUALIFY or subquery rn=1 pattern')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=76),'mcq','Tie-breaker for identical timestamps pick?','{"options":["random","id DESC deterministic","alphabetical","skip"]}','{"answer":1}','[]','Reproducibility rule.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',77,'Closure Table Hierarchies','ancestor/descendant pairs depth column answers subtree ancestor queries instantly trading write complexity space.','closure(a_id,d_id,depth)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=77),'mcq','Closure table optimizes which queries?','{"options":["inserts","subtree+ancestors","full scans","joins to facts"]}','{"answer":1}','[]','Hierarchy reads.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',78,'Collations NOCASE Indexes','COLLATE NOCASE columns unique case-insensitive but plain lower() index often faster portable choice measure.','email TEXT COLLATE NOCASE UNIQUE')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=78),'mcq','NOCASE uniqueness blocks Ada AND ada?','{"options":["yes","no","only with flag","never"]}','{"answer":0}','[]','Folded comparison.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',79,'Store UTC Convert Edges','Persist UTC ISO strings convert to local at display layer never store local times DST ambiguity killed at root.','datetime(ts,"localtime") only in presentation')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=79),'mcq','Canonical storage timezone?','{"options":["server local","UTC always","user tz","EST"]}','{"answer":1}','[]','One true clock.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',80,'FILTER Clause Counts','COUNT(*) FILTER (WHERE cond) aggregates conditional metrics side-by-side cleaner than CASE soup modern engines.','COUNT(*) FILTER (WHERE passed) AS solved')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=80),'complete','Conditional aggregate keyword.','{"starter":"___ (WHERE passed)"}','{}','[{"mode":"includes","value":"FILTER"}]','Sieve clause.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',81,'SQL Comment Discipline','Leading comment states intent assumptions inputs outputs versioned alongside migrations archaeology prevention.','/* monthly retention v3: uses sessions_v2 */')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=81),'mcq','Complex query comments should explain?','{"options":["syntax","intent and assumptions","author name","jokes"]}','{"answer":1}','[]','Why not what.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',82,'Deterministic Test Data','Fixed seed fixtures golden expected result files make analytics tests stable catching regressions precisely.','INSERT fixed rows; assert exact output')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=82),'mcq','Flaky analytics tests usually stem from?','{"options":["slow disks","nondeterministic data/order","lint","caching"]}','{"answer":1}','[]','Ordering randomness.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',83,'Invariant Reconciliation','Assert SUM(child.amount)=parent.total rowcounts match sources nightly checks catching drift early cheap alerts.','SELECT 1 FROM parent p WHERE p.total<>(SELECT SUM..)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=83),'mcq','Reconciliation queries return?','{"options":["all rows","violations only ideally none","counts only","random sample"]}','{"answer":1}','[]','Exceptions list.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',84,'Resumable Backfills','Keyset cursor stored checkpoint batches process restart-safe idempotent upserts huge table migrations safe.','WHERE id > :cursor ORDER BY id LIMIT 10k')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=84),'complete','Cursor comparison direction for ascending keys.','{"starter":"id ___ :cursor"}','{}','[{"mode":"includes","value":">"}]','Greater than last seen.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',85,'Tenant Column Discipline','Shared-schema multi-tenancy demands tenant_id leading every index every query enforced middleware tests leak catastrophic otherwise.','INDEX (tenant_id, created_at)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=85),'mcq','Missing tenant filter risk severity?','{"options":["cosmetic","cross-tenant data leak","slow only","none"]}','{"answer":1}','[]','Worst case breach.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',86,'Retention Purge Batches','Scheduled deletes small batches loop until done avoiding lock storms vacuum afterwards reclaim space scheduling off-peak.','DELETE ... LIMIT 10000 loops')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=86),'mcq','Why batch large deletes?','{"options":["style","lock duration control","syntax","backups"]}','{"answer":1}','[]','Long locks block traffic.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',87,'Capacity Math Rows Bytes','Row size estimate times growth rate projects disk index overhead multiply factor 2-3x plan partitions before alarms fire not after.','rows * avg_bytes * 12mo * overhead')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=87),'mcq','Index storage typically adds what multiplier ballpark?','{"options":["zero","fraction to multiple of data size","exactly 1 byte","negative"]}','{"answer":1}','[]','Depends on indexed columns.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',88,'Query Plan Regression Watch','Capture EXPLAIN before/after upgrades stats changes plans flip silently regression tests pin critical query shapes.','save plans in CI snapshots diff')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=88),'mcq','Plan regressions appear after?','{"options":["style changes","stats/upgrades/data shifts","renames only","nothing"]}','{"answer":2}','[]','Optimizer rethinks.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',89,'Generated Columns Search','STORED generated column normalizes email lower trimmed indexed directly queries stay simple fast consistent.','email_norm GENERATED ALWAYS AS (lower(trim(email))) STORED')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=89),'complete','Persist generated value keyword.','{"starter":") ___"}','{}','[{"mode":"includes","value":"STORED"}]','Not VIRTUAL.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',90,'Idempotent Seed Scripts','ON CONFLICT DO NOTHING seeds fixed demo data safe repeated runs CI bootstrap reproducible environments instantly.','INSERT OR IGNORE INTO achievements ...')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=90),'mcq','Idempotent seeds allow?','{"options":["single run only","safe repeats","parallel writes only","manual steps"]}','{"answer":1}','[]','Run anytime same result.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',91,'Read Replicas Routing Rules','Analytics reads replicas OLTP stays primary heavy reporting isolated resource contention separated failure domains.','reporting -> replica; checkout -> primary')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=91),'order','Order workload placement.','{"items":["checkout write","dashboard reads","nightly reports"]}','{"order":[0,1,2]}','[]','Critical first primary, rest replica.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',92,'Connection Budgets','Serverless functions explode connections cap pooler transaction mode reuse clients close promptly budget math per service.','pool_size = cores * 2 + spindles myth check real waits')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=92),'mcq','Serverless DB connection danger?','{"options":["too few connections","connection storms exhausting limit","slow dns","tls only"]}','{"answer":1}','[]','Every instance connects.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',93,'Schema Review Checklist','Naming singular/plural consistent FKs indexed NOT NULL deliberate defaults no booleans that will become states review gate culture.','checklist beats memory under deadline')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=93),'mcq','Boolean flags that will grow into states should be?','{"options":["kept boolean","smallint enum-ish from start","text","split tables always"]}','{"answer":1}','[]','Room to evolve.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',94,'Anti-Patterns Catalog','EAV madness comma lists GUID sequential abuse premature sharding know the graveyard avoid heroically reinventing mistakes.','EAV = entity attribute value antipattern')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=94),'mcq','Comma-separated tags column violates?','{"options":["performance only","first normal form","indexes impossible note partial truth","all queries"]}','{"answer":1}','[]','Atomicity rule.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',95,'Documentation Queries','Self-describing column comments view definitions catalogued ER diagrams current-as-of dates future-you gratitude guaranteed.','COMMENT ON COLUMN notes')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=95),'mcq','Best documentation location?','{"options":["wiki only","adjacent to schema versioned","slack pins","memory"]}','{"answer":1}','[]','Lives and dies with DDL.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',96,'Backup Restore Drills','Backups untested are hopes schedule restore drills verify checksums rowcounts RTO measured real outages calm.','restore to scratch db monthly drill')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=96),'mcq','Untested backup equals?','{"options":["safety","hope not backup","double safety","archive tier"]}','{"answer":1}','[]','Prove recovery works.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',97,'Data Contracts Teams','Upstream producers commit schema semantics SLAs breaking-change process consumers build confidently contracts reviewed like APIs.','schema registry + change approvals')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=97),'mcq','Data contract protects whom primarily?','{"options":["producer","downstream consumers","DB vendor","admins"]}','{"answer":1}','[]','Surprise prevention.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',98,'Cost of DISTINCT','DISTINCT implies sort/dedupe work often masks missing join discipline fix modeling first dedupe last resort measured.','prefer EXISTS to dedupe later')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=98),'mcq','Frequent DISTINCT need signals?','{"options":["good joins","join fan-out bug","fast queries","correct model"]}','{"answer":1}','[]','Rows multiplied somewhere.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',99,'NULL Semantics Deep','NULL unknown propagates concat arithmetic comparisons three-valued logic COALESCE NULLIF IS DISTINCT FROM mastery separates pros.','x <> y excludes NULL rows silently!')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=99),'mcq','NULL = NULL evaluates to?','{"options":["true","false/unknown","error","one"]}','{"answer":1}','[]','Unknown never equals.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('sql',100,'Read the Manual Twice','Engine docs hide superpowers partial filters returning RETURNING UPSERT windows read release notes new versions upgrade joy deliberate study habit.','sqlite.org/docs reading plan')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='sql' AND level_num=100),'order','Order learning loop.','{"items":["read feature docs","prototype in scratch db","add to team cookbook"]}','{"order":[0,1,2]}','[]','Study, try, share.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',1,'XML Syntax and Roots','XML stores structured data as nested tagged elements. Exactly one root element wraps everything, tags are case sensitive and every opener closes. The optional declaration pins version and encoding on line one.','<?xml version="1.0" encoding="UTF-8"?>
<course>
  <lesson>Variables</lesson>
  <lesson>Loops</lesson>
</course>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=1),'mcq','How many root elements does well-formed XML allow?','{"options":["zero","exactly one","two","any number"]}','{"answer":1}','[]','Same rule as HTML documents.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',2,'Elements vs Attributes','Elements carry data while attributes annotate metadata about an element. Rule of thumb: information you might repeat, nest or display belongs in child elements while identifiers and types fit attributes.','<user id="42">
  <username>ada</username>
  <xp unit="points">900</xp>
</user>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=2),'output','In the example, which element holds the actual numeric value?','{"code":"<xp unit=\"points\">900</xp>"}','{"answer":"900"}','[]','Content sits between tags.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',3,'Well-formed Documents','Well-formed means parseable: proper nesting, closed tags and escaped reserved characters. Five entities cover conflicts and CDATA sections hold literal text like code samples without escaping.','<note>
  <text>5 &lt; 10 &amp; 10 &gt; 5</text>
  <code><![CDATA[if (a < b) { return; }]]></code>
</note>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=3),'complete','Escape the less-than symbol inside text content.','{"starter":"<text>5 ___ 10</text>"}','{}','[{"mode":"includes","value":"&lt;"}]','Ampersand, letters, semicolon.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',4,'Namespaces','Namespaces qualify element names so vocabularies can coexist. Declare with xmlns prefix equal to a URI then prefix tags. A default namespace applies to unprefixed descendants.','<feed xmlns="http://www.w3.org/2005/Atom" xmlns:app="http://www.w3.org/2007/app">
  <title>Mixed vocabulary</title>
  <app:edited>2026-01-01</app:edited>
</feed>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=4),'output','Which attribute declares a namespace prefix binding?','{"code":"<feed xmlns:app=\"...\">"}','{"answer":"xmlns:app"}','[]','Reserved word colon prefix.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',5,'DTD Validation','A Document Type Definition declares allowed structure: ELEMENT rules specify children and ATTLIST defines attributes with defaults. DTD is legacy but still common in document formats.','<!DOCTYPE catalog [
  <!ELEMENT catalog (book+)>
  <!ELEMENT book EMPTY>
  <!ATTLIST book isbn CDATA #REQUIRED>
]>
<catalog>
  <book isbn="978-1"/>
</catalog>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=5),'mcq','In a DTD, which keyword marks a required attribute?','{"options":["#REQUIRED","#OPTIONAL","#FIXED","#IMPLIED_ONLY"]}','{"answer":0}','[]','Hash tag shouting necessity.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',6,'XSD Schemas','XML Schema supersedes DTD using XML syntax itself. It types elements as strings integers or dates, controls cardinality with minOccurs and maxOccurs and defines complexTypes for structured children.','<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema">
  <xs:element name="score">
    <xs:simpleType>
      <xs:restriction base="xs:int">
        <xs:minInclusive value="0"/>
      </xs:restriction>
    </xs:simpleType>
  </xs:element>
</xs:schema>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=6),'complete','Allow the item element to appear zero or more times.','{"starter":"<xs:element name=\"item\" minOccurs=\"0\" ___=\"unbounded\"/>"}','{}','[{"mode":"includes","value":"maxOccurs"}]','The sibling of minOccurs.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',7,'XPath Basics','XPath addresses nodes like a filesystem path. Single slash steps from the root, double slash searches anywhere, @ selects attributes and bracket predicates filter. Functions like position narrow selections further.','/course/lesson[1]
//lesson[@type="quiz"]
//user[xp > 500]/username
//chapter[position() = last()]')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=7),'output','Write the XPath symbol that selects an attribute in a predicate.','{"code":"//lesson[@type=\"quiz\"]"}','{"answer":"@"}','[]','One character, also used in emails.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',8,'XSLT Transformations','XSLT turns XML into HTML or other XML using template rules. match hooks templates onto node patterns, apply-templates recurses, value-of extracts text and for-each loops explicitly.','<xsl:stylesheet version="1.0">
  <xsl:template match="/course">
    <ul>
      <xsl:for-each select="lesson">
        <li><xsl:value-of select="."/></li>
      </xsl:for-each>
    </ul>
  </xsl:template>
</xsl:stylesheet>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=8),'order','Order an XSLT loop emitting list items.','{"items":["<xsl:for-each select=\"lesson\">","  <li>","    <xsl:value-of select=\".\"/>","  </li>","</xsl:for-each>"]}','{"order":[0,1,2,3,4]}','[]','Open loop, open li, extract, close, close.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',9,'XML in the Wild','RSS feeds syndicate content, SOAP wraps remote calls in envelopes and countless config formats from Maven to Android layouts speak XML. SVG draws vector graphics as XML you can hand edit.','<rss version="2.0">
  <channel>
    <title>Daily Challenge</title>
    <item><title>Streak day 7</title></item>
  </channel>
</rss>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=9),'mcq','Which technology wraps RPC calls in XML envelopes?','{"options":["RSS","SOAP","SVG","Atom"]}','{"answer":1}','[]','Four letters, sounds slippery.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',10,'Design Best Practices','Prefer schema-first design, stable element ordering for consumers, ISO dates and UTF-8 everywhere. Keep documents shallow, name elements after domain nouns and disable external entity resolution to block XXE attacks.','<order id="1042" currency="USD">
  <created-at>2026-08-26T09:30:00Z</created-at>
  <item sku="SKU-9">
    <qty>2</qty>
    <price>19.99</price>
  </item>
</order>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=10),'output','Which attack class comes from resolving external entities?','{"code":"Acronym: ???"}','{"answer":"XXE"}','[]','Xml plus the entity acronym.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',11,'Encoding Declarations','The XML declaration may pin an encoding but mismatches between declaration and true bytes produce fatal parse errors; always save with matching charset.','<?xml version="1.0" encoding="ISO-8859-1"?>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=11),'mcq','What happens when declared encoding differs from actual bytes?','{"options":["auto-fix","fatal parse error","silent mojibake","warning only"]}','{"answer":1}','[]','Parsers refuse to guess.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',12,'Numeric Character References','Any Unicode codepoint embeds via &#8364; decimal or &#x20AC; hex even when the file encoding cannot represent it directly.','<price>100&#x20AC;</price>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=12),'complete','Insert euro sign via hexadecimal reference.','{"starter":"<price>100&#x___;</price>"}','{}','[{"mode":"includes","value":"x20AC"}]','Hex prefix letter then code.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',13,'Custom DTD Entities','Internal DTD subsets define reusable entities expanding shorthand tokens across huge documents at parse time.','<!DOCTYPE doc [\n  <!ENTITY co "CodeQuest Inc">\n]>\n<doc>&co; rocks</doc>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=13),'mcq','Where do custom entities expand?','{"options":["in editor","at parse time","on export","never"]}','{"answer":1}','[]','Parser substitution.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',14,'CDATA Limits','CDATA sections cannot contain their own terminator sequence; split nested cases as ]]]><![CDATA[> to embed literally.','<code><![CDATA[array[i]]>0]]></code>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=14),'fix','This CDATA ends early on ]]>. Split the sequence.','{"buggy":"<x><![CDATA[a]]b]]></x>"}','{}','[{"mode":"regex","value":"\\]\\]><!\\[CDATA\\["}]','Close reopen trick.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',15,'Comments and PIs','Comments never nest and processing instructions target applications like xml-stylesheet binding presentation to documents.','<?xml-stylesheet href="s.xsl"?>\n<!-- single level only -->')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=15),'mcq','Can XML comments nest?','{"options":["yes","no","one level","with flag"]}','{"answer":1}','[]','First close wins.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',16,'Attribute Whitespace','Parsers normalize attribute whitespace replacing newlines tabs with spaces so multi-line attribute values collapse unexpectedly.','<msg text="line1\nline2">\nbecomes "line1 line2"')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=16),'mcq','Attribute newlines normalize into what?','{"options":["removed","spaces","&nl;","tabs"]}','{"answer":1}','[]','Single space replacement.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',17,'Empty Element Styles','Self-closing <tag/> equals <tag></tag>; serialization choice matters for HTML consumers where some void elements reject explicit closes.','<br /> equivalent <br></br> only in XML mode')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=17),'output','Which slash style marks an empty XML element?','{"code":"<item???>"}','{"answer":"/"}','[]','Trailing character.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',18,'xml:space Preserve','Default parsers may trim insignificant whitespace; xml:space="preserve" protects significant spaces for code samples poetry.','<pre xml:space="preserve">  kept  </pre>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=18),'complete','Protect interior whitespace programmatically.','{"starter":"<code xml:___=\"preserve\">"}','{}','[{"mode":"includes","value":"space"}]','Reserved attribute suffix.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',19,'Line Ending Normalization','Parsers convert CRLF and CR into LF during parsing meaning byte-exact round trips require care with signatures hashes.','\r\n -> \n always after parse')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=19),'mcq','After parsing, what line endings remain in text nodes?','{"options":["CRLF preserved","LF only","CR only","original bytes"]}','{"answer":1}','[]','Unix-style normalization.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',20,'Document Order','Document order defines canonical comparison sequence depth-first root-left traversal underpinning XPath positions diffing.','first child precedes second sibling subtree fully')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=20),'order','Order traversal sequence correctly.','{"items":["root","first child","its descendants","next sibling"]}','{"order":[0,1,2,3]}','[]','Depth before breadth.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',21,'DOM Model Memory','DOM builds full tree in RAM proportional to document size often 5-10x bloat, fine for configs deadly for gigabyte feeds.','document.getElementById style random access')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=21),'mcq','DOM random access costs what tradeoff?','{"options":["no cost","high memory","slow build only","lost order"]}','{"answer":1}','[]','Convenience eats RAM.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',22,'SAX Streaming Model','SAX pushes start end character events linearly enabling constant-memory processing of arbitrarily large documents.','startElement / characters / endElement callbacks')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=22),'order','Order SAX callback flow for <a>x</a>.','{"items":["startElement a","characters x","endElement a"]}','{"order":[0,1,2]}','[]','Tag open, text, tag close.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',23,'Pull Parsing StAX Concept','Pull parsers let consumer drive next() iteration versus push SAX, simplifying state machines for selective extraction.','while(parser.next()==START_ELEMENT){...}')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=23),'mcq','Who controls iteration pace in pull parsing?','{"options":["parser","consumer code","OS","random"]}','{"answer":1}','[]','You ask for more.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',24,'Well-formed versus Valid','Well-formed means syntax-parseable; valid additionally conforms to a schema grammar. Validators need both stages passing.','parse OK != schema OK')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=24),'complete','Grammar conformance term.','{"starter":"A document conforming to XSD is ___."}','{}','[{"mode":"includes","value":"valid"}]','Beyond well-formed.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',25,'Canonicalization c14n','Canonical XML applies fixed rules sorting attributes resolving entities producing byte-stable output for digital signatures.','c14n sorts attrs unified quoting trimmed text')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=25),'mcq','Why canonicalize before signing?','{"options":["smaller","stable bytes across serializers","faster","encryption"]}','{"answer":1}','[]','Signature needs identical input.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',26,'XInclude','XInclude composes documents from parts via xi:include href with parse=text or xml modes and fallback handling.','<xi:include href="chapter1.xml"/>\n<xi:fallback>missing</xi:fallback>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=26),'complete','Name inclusion element prefix pair.','{"starter":"<___:include href=\"x.xml\"/>"}','{}','[{"mode":"includes","value":"xi"}]','Standard namespace prefix letters.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',27,'xml:base Resolution','xml:base rewrites relative URI resolution per subtree like HTML base scoped to elements.','<doc xml:base="https://cdn.x.io/img/">\n  <pic href="a.png"/>\n</doc>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=27),'output','pic href resolves against which base?','{"code":"xml:base inheritance question"}','{"answer":"https://cdn.x.io/img/"}','[]','Nearest ancestor base.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',28,'XLink Simple Links','XLink types simple extends standard href semantics to arbitrary elements enabling linkable anything vocabularies.','<ref xlink:type="simple" xlink:href="/x">go</ref>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=28),'mcq','Simple XLink requires which two attributes minimum?','{"options":["type+href","src+alt","rel+rev","id+ref"]}','{"answer":0}','[]','Declare kind then target.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',29,'SVG Basic Shapes','rect circle ellipse line polyline polygon cover most diagrams with viewBox making them scale responsively.','<svg viewBox="0 0 100 100">\n  <rect width="80" height="80" rx="8"/>\n</svg>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=29),'complete','Round rectangle corners uniformly.','{"starter":"<rect ___=\"8\"/>"}','{}','[{"mode":"includes","value":"rx"}]','Radius-x attribute.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',30,'SVG path and transform','path d commands M L C Z draw arbitrary outlines while transform translate rotate scales groups together.','<g transform="rotate(45 50 50)">\n  <rect x="40" y="40" width="20" height="20"/>\n</g>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=30),'mcq','Which d command closes a subpath?','{"options":["Z","X","C","Q"]}','{"answer":0}','[]','Final uppercase letter alphabetically late.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',31,'RSS Structure','rss channel carries title link description then item entries each optionally guid pubDate enclosure for podcast media.','<rss version="2.0"><channel>\n  <title>T</title><item><guid>i1</guid></item>\n</channel></rss>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=31),'order','Order minimal RSS nesting.','{"items":["rss","channel","item","guid"]}','{"order":[0,1,2,3]}','[]','Wrapper to entry to id.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',32,'Atom versus RSS','Atom standardizes ids required dates RFC3339 and author elements fixing RSS ambiguities plus feed-level pagination links.','<feed xmlns="http://www.w3.org/2005/Atom">\n  <entry><id>tag:x,1</id><updated>2026-01-01T00:00:00Z</updated></entry>\n</feed>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=32),'mcq','Which format mandates unique stable entry IDs?','{"options":["RSS 0.9","Atom","both","neither"]}','{"answer":1}','[]','IETF RFC4287 spec.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',33,'Sitemap Protocol','sitemap.xml lists url loc lastmod changefreq priority capped at fifty thousand URLs per file with index files chaining more.','<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n <url><loc>/p</loc><lastmod>2026-08-26</lastmod></url>\n</urlset>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=33),'complete','Wrap each page entry element.','{"starter":"<urlset ...>\\n  <___><loc>/p</loc></___>\\n</urlset>"}','{}','[{"mode":"includes","value":"<url>"}]','Singular wrapper name.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',34,'SOAP Envelope Fault','SOAP wraps payloads in Envelope Body with standardized Fault children carrying faultcode faultstring detail for machine-readable errors.','<Envelope><Body>\n <Fault><faultcode>s:Client</faultcode></Fault>\n</Body></Envelope>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=34),'mcq','SOAP errors ride inside which container element?','{"options":["<Error>","<Fault>","<Exception>","<Problem>"]}','{"answer":1}','[]','Capital F singular.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',35,'WSDL Anatomy','WSDL describes service operations types messages bindings ports letting toolkits generate clients automatically.','definitions > types > message > portType > binding > service')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=35),'order','Order WSDL top-level sections logically.','{"items":["types","message","portType","binding","service"]}','{"order":[0,1,2,3,4]}','[]','Data, envelopes, abstract calls, wire format, address.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',36,'Maven POM Coordinates','groupId artifactId version uniquely identify artifacts while dependencies sections declare transitive graphs resolved from repositories.','<project>\n <modelVersion>4</modelVersion>\n <artifactId>app</artifactId>\n</project>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=36),'mcq','Maven coordinate triple includes group artifact and what?','{"options":["hash","version","author","license"]}','{"answer":1}','[]','GAV acronym ending.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',37,'Android Layout Resources','Android UI ships as XML layouts inflating at runtime with id attributes bridging to Kotlin views via generated references.','<LinearLayout>\n <TextView android:id="@+id/title"/>\n</LinearLayout>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=37),'complete','Declare new view identifier syntax.','{"starter":"android:id=\"@___id/title\""}','{}','[{"mode":"includes","value":"+@"}]','Plus sign creates constant.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',38,'XSLT Named Templates','Named templates act like functions receiving parameters callable via call-template promoting reusable transformation logic.','<template name="cell">\n <param name="v"/>\n <td><value-of select="$v"/></td>\n</template>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=38),'complete','Invoke reusable template by name.','{"starter":"<call-template ___=\"cell\"/>"}','{}','[{"mode":"includes","value":"name"}]','Identifier selector attribute.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',39,'xsl:sort Ordering','apply-templates and for-each accept sort children controlling data-type order case-order language aware collations.','<for-each select="user">\n <sort select="xp" data-type="number" order="descending"/>\n</for-each>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=39),'fix','Numeric column sorted as text (10 before 9). Fix data-type.','{"buggy":"<sort select=\"xp\" data-type=\"text\"/>"}','{}','[{"mode":"includes","value":"number"}]','Explicit numeric typing.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',40,'Params versus Variables','xsl:param allows caller overrides with defaults while variable is fixed within scope shadowing follows standard lexical rules.','$depth param vs internal $idx var')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=40),'mcq','Which construct callers may supply?','{"options":["variable","param","constant","let"]}','{"answer":1}','[]','Parameterizable values.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',41,'XPath Axes','Axes navigate relationally: parent ancestor preceding-sibling following descendant enabling upward sideways queries not just downward paths.','//li[@id="me"]/following-sibling::li[1]')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=41),'complete','Select the immediately NEXT sibling list item.','{"starter":"//li/following-sibling::li[_]"}','{}','[{"mode":"includes","value":"[1]"}]','Positional predicate.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',42,'XPath Functions','String number boolean function library enables substring-before contains normalize-space floor rounding inside predicates.','//user[string-length(name)>4]')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=42),'complete','Trim outer whitespace inside predicate.','{"starter":"//u[___-space(name)=\"ada\"]"}','{}','[{"mode":"includes","value":"normalize"}]','Whitespace squasher function.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',43,'XSD complexType sequence choice','complexType models structured children: sequence fixes order, choice permits alternatives, all unordered once each.','<xs:sequence>\n <xs:element ref="street"/>\n <xs:element ref="zip"/>\n</xs:sequence>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=43),'mcq','Children may appear in ANY order using which compositor?','{"options":["sequence","choice","all","group"]}','{"answer":2}','[]','Unordered once each.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',44,'XSD Facets','Restriction facets length minLength pattern enumeration bounds simple types precisely without custom code.','<xs:restriction base="xs:string">\n <xs:pattern value="[A-Z]{2}"/>\n</xs:restriction>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=44),'complete','Limit values to fixed allowed set.','{"starter":"<xs:enumeration ___=\"USD\"/>"}','{}','[{"mode":"includes","value":"value"}]','Every option repeats same attr.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',45,'targetNamespace elementFormDefault','targetNamespace names produced elements; elementFormDefault qualified forces instance documents to prefix local elements too.','<xs:schema\n targetNamespace="https://shop.x.io/v2"\n elementFormDefault="qualified">')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=45),'mcq','Which setting requires prefixes on local elements in instances?','{"options":["qualified","unqualified","strict","lax"]}','{"answer":0}','[]','Namespace-visible everywhere.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',46,'import versus include','xs:include merges same-targetNamespace schemas while xs:import brings differing namespaces together compositionally.','$schema imports common types namespace')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=46),'mcq','Cross-NAMESPACE reuse uses which element?','{"options":["include","import","extend","link"]}','{"answer":1}','[]','Different ns keyword.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',47,'Namespace Versioning','Version via distinct namespaces (/v2) keeping v1 documents forever valid; additive changes may stay unversioned with careful rules.','xmlns:ord2="https://shop.x.io/order/v2"')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=47),'mcq','Breaking field removal should trigger what?','{"options":["nothing","new namespace version","same ns silently","comment"]}','{"answer":1}','[]','Consumers opt-in explicitly.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',48,'XXE Attack Mechanics','External entity resolution lets attackers read files SSRF ping intranets billion-laughs exhausting memory through recursive expansion.','<!ENTITY xxe SYSTEM "file:///etc/passwd">')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=48),'mcq','XXE leverages which XML feature?','{"options":["comments","external entities","namespaces","CDATA"]}','{"answer":1}','[]','SYSTEM keyword feature.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',49,'XXE Defenses','Disable DTD processing entirely where possible otherwise restrict external entities resolve locally whitelist schemas only.','factory.setFeature("http://apache.org/xml/features/disallow-doctype-decl", true)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=49),'complete','Strongest parser hardening disables what wholesale?','{"starter":"disallow-___-decl"}','{}','[{"mode":"includes","value":"doctype"}]','Declarations root element word.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',50,'Size Optimization Tradeoffs','Pretty printing doubles sizes via indent whitespace; production pipelines minify while archives consider binary XML EXI compressing deeply.','$xml = preg_replace("/>\s+</","><",$xml);')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=50),'output','Machine-to-machine payloads should ship how?','{"code":"minified or pretty?"}','{"answer":"minified"}','[]','Humans read pretty.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',51,'SAX Handler State Machines','Track element depth current path building state machines handling nested same-name elements without libraries magic.','depth++; if(qname=="item"&&depth==3) startItem()')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=51),'mcq','Nested identical tags require tracking?','{"options":["colors","path/depth context","encoding","versions"]}','{"answer":1}','[]','Where am I in tree.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',52,'Streaming Large Feeds','Constant-memory parse transforms emit filtered output while reading gigabyte exports progress every N records.','read 10k -> flush batch -> continue loop')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=52),'order','Order streaming pipeline.','{"items":["open reader","loop events","batch output","flush periodic"]}','{"order":[0,1,2,3]}','[]','Stream transform batch flush.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',53,'XML Diffing Semantics','Structural diff ignores whitespace attribute order comparing canonical forms semantic changes surfaced precisely for reviews.','canonicalize both then compare bytes')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=53),'mcq','Diff tools should first?','{"options":["sort lines","canonicalize documents","drop attributes","pretty print only"]}','{"answer":1}','[]','Normalize then differ.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',54,'Round-Trip Fidelity','Parse-serialize cycles lose comments PIs doctype ordering; preserve via lexical handlers or accept documented losses.','DOM round trip drops comments by default')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=54),'mcq','Which typically survives round trips?','{"options":["comments","elements+text","doctype internal subset","formatting whitespace exactly"]}','{"answer":1}','[]','Core info model only.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',55,'Binary XML EXI Concept','EXI schema-informed compression shrinks XML 10-100x IoT bandwidth constrained devices W3C standard niche but real.','EXI = efficient XML interchange')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=55),'mcq','EXI trades what for size?','{"options":["validity","human readability","schema need","speed always worse"]}','{"answer":1}','[]','Machines read fine.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',56,'XML Signatures Concept','xmlsec enveloped signatures canonicalize digest sign Reference transforms verifying subsets tamper-evident SAML WS-Security base.','SignedInfo Reference DigestValue SignatureValue')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=56),'order','Order signature verification steps.','{"items":["canonicalize","digest reference","compare DigestValue","verify SignatureValue key"]}','{"order":[0,1,2,3]}','[]','Canonicalize hash check chain.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',57,'XML Encryption EncryptedData','EncryptedData element replaces sensitive subtrees keys wrapped per recipient granular partial document encryption standards-based.','<EncryptedData> replaces <CreditCard>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=57),'mcq','Encryption granularity operates at?','{"options":["file only","element level","attribute only char","line"]}','{"answer":1}','[]','Subtree swap.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',58,'SAML Assertions Shape','Assertion Subject AttributeStatement Signature SSO federation XML at scale clock skew NotBefore NotOnOrAfter gotchas classic.','<Conditions NotBefore NotOnOrAfter>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=58),'mcq','Skewed server clocks cause which SAML failure?','{"options":["signature fail","time window rejection","namespace error","encryption fail"]}','{"answer":1}','[]','Validity window miss.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',59,'Office OOXML Anatomy','xlsx docx are zip packages of XML parts relationships manifest navigating structure programmatically without Office.','unzip report.xlsx -> xl/worksheets/sheet1.xml')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=59),'complete','OOXML container format is a?','{"starter":"a ___ file"}','{}','[{"mode":"includes","value":"zip"}]','Archive standard.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',60,'Relationships Part','_rels/.rels maps part Ids Type Targets resolving hyperlinks images embedded parts indirection layer everything linked.','r:id="rId4" -> target media/image2.png')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=60),'mcq','Broken relationship targets cause?','{"options":["silent ignore","repair prompts corruption warnings","faster open","nothing visible"]}','{"answer":1}','[]','Office repair dialog.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',61,'Namespace-Aware Comparisons','{uri}local equals not prefix string; prefixes arbitrary bindings matter never textual tag comparisons in code.','QName equality uses namespace URI + local')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=61),'mcq','Prefix change with same URI breaks code that compares?','{"options":["QNames properly","raw prefix strings","URIs","local names only"]}','{"answer":1}','[]','String prefix fragile.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',62,'Default Namespace Pitfalls','Unprefixed children inherit default ns only ELEMENTS not attributes ever unprefixed-no-namespace classic confusion source.','xmlns="A" attr stays no-namespace')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=62),'mcq','Default namespace applies to?','{"options":["attributes too","elements only","both","comments"]}','{"answer":1}','[]','Half the doc.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',63,'Attribute Form Qualified Edge','elementFormDefault qualified plus attributeFormDefault unqualified common combo instances prefix elements bare attributes expected.','<o:item o:id="1" note="x">')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=63),'mcq','In that combo attributes are in?','{"options":["target ns","no namespace","parent ns","random"]}','{"answer":1}','[]','Unqualified default.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',64,'Schema Evolution Additive First','Add optional elements new namespaces version enums additively consumers tolerant unknown skip forward compat preserved.','unknown-element skip policy clients')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=64),'order','Order safe evolution ladder.','{"items":["add optional field","document it","require after sunset window"]}','{"order":[0,1,2]}','[]','Add announce enforce.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',65,'Tolerant Reader Pattern','Consumers ignore unknown fields elements missing defaults resilience microservices independence deploy decoupling Postel law.','ignore unknown; default missing; never strict on read')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=65),'mcq','Tolerant reader follows which principle?','{"options":["strict in what you send lenient accept","strict everywhere","reject unknown","version lock"]}','{"answer":0}','[]','Postel robustness.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',66,'XSD any anyAttribute Escape Hatch','any processContents skip/lax extension points schemas evolve without breaking validators controlled openness documented.','<xs:any processContents=lax minOccurs=0/>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=66),'complete','Validate only if schema known setting.','{"starter":"processContents=\"___\""}','{}','[{"mode":"includes","value":"lax"}]','Gentle validation word.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',67,'Abstract Elements Substitution','abstract head elements force concrete substitutionGroup members polymorphic documents schema-enforced variants.','<xs:element name=payment abstract=true/>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=67),'mcq','Abstract elements appear in instances?','{"options":["always","never directly","optional","as attrs"]}','{"answer":1}','[]','Concrete replacements required.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',68,'Keyref Referential Integrity','xs:key xs:keyref enforce cross-references within documents like FKs orders referencing existing products validated.','keyref refers to key constraint selector fields')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=68),'order','Order keyref definition pieces.','{"items":["declare key name+selector+field","declare keyref refer","instances must match"]}','{"order":[0,1,2]}','[]','Primary then foreign.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',69,'XPath 2.0 for..in','for $x in expr return builds sequences mapping XPath beyond paths functional flavor available engines 2.0+.','for $u in //user return $u/@id')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=69),'mcq','XPath 2.0 adds which major constructs?','{"options":["loops conditionals","only attributes","binary data","graphics"]}','{"answer":0}','[]','FLWOR-lite expressions.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',70,'if then else in XPath','XPath conditionals inside predicates value selection conditional formatting pure query expressiveness upgrade.','if (xp>500) then "gold" else "silver"')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=70),'complete','XPath conditional opening keyword.','{"starter":"___ (...) then .. else .."}','{}','[{"mode":"includes","value":"if"}]','Two letters.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',71,'Quantifiers some every','some $x in satisfies existential every universal checks boolean logic over sequences concise validation rules.','every $i in items satisfies $i/qty > 0')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=71),'complete','Universal quantifier keyword.','{"starter":"___ $i in items"}','{}','[{"mode":"includes","value":"every"}]','All rows must pass.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',72,'XSLT Keys Indexing','xsl:key declares indexed lookups key() O(1) joins inside transforms replacing n-squared nested for-eaches.','key("userById", @uid) direct hit')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=72),'mcq','xsl:key primarily improves?','{"options":["output size","lookup performance","syntax","portability"]}','{"answer":1}','[]','Indexed retrieval.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',73,'XSLT Number Formatting','format-number picture patterns ###,##0.00 percent roman numerals locale decimal-separator grouping control.','format-number(v,"#,##0.00")')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=73),'complete','Pattern forcing two decimals.','{"starter":"#,##0.__"}','{}','[{"mode":"includes","value":"00"}]','Decimal zeros.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',74,'Result Documents Multiple Outputs','XSLT 2 xsl:result-document emits multiple files single transform splitting chapters reports one pass.','result-document href="ch{n}.html"')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=74),'mcq','Multi-output requires XSLT version?','{"options":["1.0","2.0+","any","3 only"]}','{"answer":1}','[]','Second major spec.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',75,'Character Maps Serialization','character-map maps chars to entity strings serialization customization legacy consumers expecting named refs.','char map &#8212; to &mdash; output')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=75),'mcq','Character maps act during?','{"options":["parse","serialization","validation","transform matching"]}','{"answer":1}','[]','Output stage.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',76,'Grouping Adjacent v3','group-adjacent group-starting-with patterns segment flat lists into logical groups sessions sections XSLT 2 grouping trio.','group-starting-with=h2 chapter split')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=76),'complete','Start new group AT heading pattern.','{"starter":"group-starting___=h2"}','{}','[{"mode":"includes","value":"-with"}]','Suffix phrase.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',77,'Regular Expressions XSLT 2','matches replace tokenize bring regex into transforms text processing pipelines without external steps.','tokenize(csv,",") items directly')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=77),'complete','Split string function name.','{"starter":"___(s,\",\")"}','{}','[{"mode":"includes","value":"tokenize"}]','Token generator.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',78,'Dates Durations XPath 2','xs:date arithmetic monthDuration add years months days timezone aware comparisons scheduling transforms.','current-date() + yearMonthDuration(P1Y)')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=78),'complete','One-year duration lexical form.','{"starter":"___(P1Y)"}','{}','[{"mode":"includes","value":"yearMonthDuration"}]','Y-M duration fn.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',79,'Validation Pipeline Stages','Wellformed parse schema validate business-rule validate (schematron/xslt) layered catching cheap errors first fast feedback.','fail fast escalate cost ordered')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=79),'order','Order validation cost ascending.','{"items":["well-formedness","xsd schema","business rules xslt"]}','{"order":[0,1,2]}','[]','Cheap syntax first.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',80,'Schematron Rules Concept','Assert-based rules with human messages test business constraints beyond grammar reports readable failures authors love.','<assert test="total=@sum">Mismatch!</assert>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=80),'mcq','Schematron expresses?','{"options":["datatypes","business assertions","namespaces","encoding"]}','{"answer":1}','[]','Rule-based validation.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',81,'Pipeline Tools Chain','xmllint xsltproc saxon xmlstarlet compose shell pipelines unix philosophy small sharp tools scripted CI gates.','xmllint --noout --schema x.xsd doc.xml')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=81),'mcq','xmllint --noout means?','{"options":["no output unless error","strip nodes","no network","binary mode"]}','{"answer":0}','[]','Silence success.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',82,'CI Schema Gates','PR pipeline validates sample docs against schema failing merges early contract enforcement culture automated trust.','validate changed xml in ci job')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=82),'order','Order CI gate steps.','{"items":["checkout","run validator","fail on stderr"]}','{"order":[0,1,2]}','[]','Pull verify block.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',83,'Error Message Quality','Parser errors cite line column byte offsets log full context snippet reproducible bug reports faster triage always.','error at line 42 col 8 near <item>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=83),'mcq','Best bug report includes?','{"options":["screenshot only","minimal doc + exact parser message","feelings","stack of app"]}','{"answer":1}','[]','Reproduce smallest.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',84,'Memory Tuning Parsers','Buffer sizes entity expansion limits DTD disabled feature flags tune parsers safely hardening defaults documented matrix.','setFeature disallow-doctype true etc')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=84),'order','Order parser hardening flags priority.','{"items":["disable DTD","limit entity expansions","whitelist external sources"]}','{"order":[0,1,2]}','[]','Biggest attack first.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',85,'Encoding Detection Order','BOM wins then declared encoding then UTF-8 default detection layers mislabeled files still parse predictably documented.','BOM > declaration > utf-8 fallback')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=85),'mcq','UTF-16 files require BOM because?','{"options":["style","byte order ambiguity","compression","history none"]}','{"answer":1}','[]','Endianness marker.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',86,'Whitespace Text Node Traps','Indenting source XML inserts text nodes breaking naive DOM walks strip or normalize deliberately predictable models.','getChildNodes includes #text between elements!')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=86),'mcq','Pretty-printed XML causes DOM iteration surprises from?','{"options":["attributes","whitespace text nodes","entities","CDATA"]}','{"answer":1}','[]','Invisible children.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',87,'Mixed Content Modeling','Elements containing text interleaved children mixed=true docs prose markup vs data-centric pure elements design decision explicit.','mixed content: <p>hi <b>b</b></p>')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=87),'mcq','Data-centric documents prefer which model?','{"options":["mixed rich","element-only structured","pure text","attribute heavy"]}','{"answer":1}','[]','Machine consumption.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',88,'Empty versus Null Semantics','Empty string null missing three states agree team-wide semantics document mapping decisions explicitly prevent bugs.','<v></v> vs absent vs xsi:nil')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=88),'mcq','Three distinct value states commonly conflated?','{"options":["empty nil absent","red blue green","tag attr text","v1 v2 v3"]}','{"answer":0}','[]','Presence trichotomy.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',89,'ID IDREF Legacy Links','DTD-era id idref linking still validated by parsers lightweight internal referential integrity where schemas absent.','IDREF points to existing ID or invalid')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=89),'mcq','ID values must be valid as?','{"options":["numbers","NCName unique","UUIDs","URLs"]}','{"answer":1}','[]','Name token uniqueness.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',90,'PI Uses Stylesheet Hints','Processing instructions carry app directives php templates old xml-stylesheet binding instructions not data separation clean.','<?php echo ?> inside xml servers')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=90),'mcq','PI target identifies?','{"options":["version","which application handles it","encoding","root element"]}','{"answer":1}','[]','Named processor.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',91,'Large Attribute Values Caution','Huge base64 blobs belong CDATA or external parts not attributes memory blowups tooling chokes design limits documented.','inline binary = antipattern use attachment part')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=91),'mcq','Binary payloads best practice location?','{"options":["attribute","external part + link","comment","PI"]}','{"answer":1}','[]','Reference rather than embed.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',92,'Comments Are Not Storage','TODO notes metadata belong version control not shipped production XML leaking internals bloat payloads discipline review.','strip comments at build publish step')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=92),'mcq','Production payloads should contain comments?','{"options":["yes helpful","stripped via build","doubled","encrypted"]}','{"answer":1}','[]','Clean artifacts.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',93,'Locale Collations Data','Language-aware sorting needs collation spec in queries transforms uca strength accents case ordering deliberate choice.','collation strength secondary vs primary')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=93),'mcq','Primary collation strength ignores?','{"options":["letters","case+accents","numbers","punctuation only"]}','{"answer":1}','[]','Base letter focus.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',94,'Versioned Vocab Docs','Publish human vocabulary reference generated from XSD annotations every element meaning examples consumers self-serve support drops.','annotation/documentation auto-dokka gen html')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=94),'complete','XSD child carrying human docs.','{"starter":"<xs:___>explain</xs:___>"}','{}','[{"mode":"includes","value":"documentation"}]','Annotation sibling element.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',95,'Golden Files Testing','Sample input plus expected output pairs committed diff actual in CI regression net refactors fearless deterministic.','golden/*.xml compared byte-exact post-canonicalize')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=95),'mcq','Golden comparisons should run after?','{"options":["raw serialize","canonicalization","minification","encryption"]}','{"answer":1}','[]','Normalize noise away.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',96,'Fuzzing Parsers Security','Fuzz malformed inputs against your parser config crash hangs leaks found pre-attackers hardening verified empirically regularly.','oss-fuzz style random mutation corpus')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=96),'mcq','Fuzzing discovers which class of bugs?','{"options":["logic typos","parser crashes/hangs","style","spelling"]}','{"answer":1}','[]','Robustness chaos.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',97,'Migration Tooling XSLT Bridge','Legacy XML to JSON modern stacks XSLT bridge transforms once archived mapping documented reversible audits kept.','old.xml --xslt--> json archive both')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=97),'order','Order migration safety steps.','{"items":["build transform","parallel-run compare","cutover","keep rollback snapshot"]}','{"order":[0,1,2,3]}','[]','Translate verify switch retain.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',98,'Monitoring Parse Errors Rates','Production telemetry counts parse failures by type spike alerts catch producer regressions before customers call dashboards.','error_rate by code alert threshold')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=98),'mcq','Sudden parse-error surge indicates?','{"options":["holiday","upstream producer change/breakage","weather","nothing"]}','{"answer":1}','[]','Contract violated somewhere.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',99,'Documentation Examples Executable','Every doc example validated in CI samples never rot snippets tested truthfulness documentation-as-code culture enforced.','examples dir linted tested in build')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=99),'mcq','Executable documentation prevents?','{"options":["boredom","rotting outdated samples","compile errors","reviews"]}','{"answer":1}','[]','Snippets drift silently.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
INSERT INTO lessons (language,level_num,title,theory,example_code) VALUES ('xml',100,'Teach Back Principles','Final synthesis: well-formed always validate deliberately namespaces consciously stream big sign carefully tolerate reads document everything teach someone solidify mastery.','mentor a teammate week challenge')
ON CONFLICT(language,level_num) DO UPDATE SET title=excluded.title, theory=excluded.theory, example_code=excluded.example_code;
INSERT INTO challenges (lesson_id,type,prompt,payload_json,solution_json,tests_json,hint,hint_cost,xp_reward)
VALUES ((SELECT id FROM lessons WHERE language='xml' AND level_num=100),'order','Order mastery reinforcement loop.','{"items":["learn feature","apply in project","teach teammate","write cookbook entry"]}','{"order":[0,1,2,3]}','[]','Study do explain write.',15,20)
ON CONFLICT(lesson_id) DO UPDATE SET type=excluded.type, prompt=excluded.prompt, payload_json=excluded.payload_json, solution_json=excluded.solution_json, tests_json=excluded.tests_json, hint=excluded.hint;
