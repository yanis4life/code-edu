export default [
['Responsive reading layout', 'Build a readable page container using logical properties and a fluid width. Apply border-box sizing, preserve visible focus, and let the content width shrink safely on narrow screens.', `:root { --ink: #173523; --paper: #f3f5eb; --space: 1.5rem; }
*, *::before, *::after { box-sizing: border-box; }
body { margin: 0; color: var(--ink); background: var(--paper); font-family: Georgia, serif; line-height: 1.7; }
main { width: min(65ch, calc(100% - 2 * var(--space))); margin-inline: auto; padding-block: 3rem; }
h1 { font-size: clamp(2rem, 6vw, 4rem); line-height: 1.08; }
img { max-width: 100%; height: auto; }
a { color: #245927; text-underline-offset: 0.2em; }
:focus-visible { outline: 3px solid #326e30; outline-offset: 4px; }
@media (max-width: 30rem) { :root { --space: 1rem; } }`, ['box-sizing: border-box', 'width: min(65ch', 'margin-inline: auto', 'font-size: clamp', ':focus-visible']],
['Application dashboard grid', 'Separate navigation from the main workspace using CSS Grid. Give the flexible column a zero minimum so long content cannot force horizontal overflow, then stack the layout at a content-driven breakpoint.', `.app { display: grid; grid-template-columns: 14rem minmax(0, 1fr); min-height: 100dvh; }
.navigation { padding: 1.5rem; border-inline-end: 1px solid #ccd4c5; }
.workspace { min-width: 0; padding: clamp(1rem, 3vw, 3rem); }
.metrics { display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 1rem; }
.metric { padding: 1.5rem; border: 1px solid #ccd4c5; border-radius: 0.5rem; overflow-wrap: anywhere; }
@media (max-width: 60rem) { .metrics { grid-template-columns: repeat(2, minmax(0, 1fr)); } }
@media (max-width: 45rem) { .app { grid-template-columns: 1fr; } .navigation { border-inline-end: 0; border-bottom: 1px solid #ccd4c5; } }
@media (max-width: 25rem) { .metrics { grid-template-columns: 1fr; } }`, ['grid-template-columns: 14rem minmax(0, 1fr)', '.workspace { min-width: 0', 'repeat(4, minmax(0, 1fr))', '@media (max-width: 45rem)', '@media (max-width: 25rem)']],
['Editorial typography system', 'Define a small type scale with fluid headings and a bounded text measure. Separate code typography from prose and preserve line wrapping for long URLs.', `:root { --body-size: 1rem; --measure: 68ch; --leading: 1.7; }
body { font: var(--body-size) / var(--leading) Georgia, serif; color: #203524; }
h1, h2, h3 { font-family: Arial, sans-serif; line-height: 1.15; letter-spacing: -0.025em; }
h1 { font-size: clamp(2.25rem, 5vw, 4.5rem); }
h2 { font-size: clamp(1.75rem, 3vw, 2.5rem); }
p, li { max-width: var(--measure); overflow-wrap: anywhere; }
p + p { margin-block-start: 1em; }
code, pre { font-family: "Courier New", monospace; }
pre { overflow-x: auto; padding: 1.25rem; background: #e5ecdf; }
blockquote { border-inline-start: 3px solid #446b3b; padding-inline-start: 1.5rem; margin-inline: 0; }`, ['--measure: 68ch', 'line-height: 1.15', 'font-size: clamp(2.25rem', 'overflow-wrap: anywhere', 'pre { overflow-x: auto']],
['Product card collection', 'Create a responsive card grid with content-driven column counts. Make each card a flex column so its action aligns at the bottom while descriptions remain different lengths.', `.cards { display: grid; grid-template-columns: repeat(auto-fit, minmax(min(100%, 17rem), 1fr)); gap: 1.5rem; }
.card { display: flex; flex-direction: column; padding: 1.5rem; border: 1px solid #b8c7b1; border-radius: 0.5rem; background: #f5f7ef; transition: transform 160ms ease; }
.card h2 { margin-block: 0 1rem; font-size: 1.35rem; }
.card p { margin-block: 0 1.5rem; line-height: 1.6; }
.card .action { margin-block-start: auto; padding-block: 0.75rem; color: #234a22; }
.card:focus-within { outline: 3px solid #41763b; outline-offset: 3px; }
@media (hover: hover) { .card:hover { transform: translateY(-2px); } }
@media (prefers-reduced-motion: reduce) { .card { transition: none; } .card:hover { transform: none; } }`, ['repeat(auto-fit, minmax(min(100%, 17rem), 1fr))', 'flex-direction: column', 'margin-block-start: auto', '.card:focus-within', 'prefers-reduced-motion: reduce']],
['Scrollable data table', 'Keep a data table readable on small screens by placing it inside a scroll container. Use sticky column headers and align numeric cells without hiding data.', `.table-region { max-width: 100%; overflow-x: auto; border: 1px solid #bac7b5; border-radius: 0.5rem; }
table { border-collapse: collapse; width: 100%; min-width: 36rem; font-family: Arial, sans-serif; }
caption { text-align: start; padding: 1rem; font-weight: 700; }
th, td { padding: 0.875rem 1rem; border-bottom: 1px solid #d5ddcf; text-align: start; }
thead th { position: sticky; top: 0; background: #e3ebdb; color: #193b20; }
tbody tr:last-child > * { border-bottom: 0; }
.numeric { text-align: end; font-variant-numeric: tabular-nums; }
tbody tr:focus-within { background: #eef4e5; }
.table-region:focus-visible { outline: 3px solid #41763b; outline-offset: 3px; }`, ['overflow-x: auto', 'border-collapse: collapse', 'position: sticky', 'font-variant-numeric: tabular-nums', '.table-region:focus-visible']],
['Light and dark theme tokens', 'Assign colors by role and switch only the role tokens in a dark theme. Declare color-scheme so native controls match, and check text, borders and focus colors in both themes.', `:root { color-scheme: light; --surface: #f5f7ef; --ink: #1c3524; --muted: #4b6051; --line: #a6b7a0; --action: #2b5b29; }
:root[data-theme="dark"] { color-scheme: dark; --surface: #142119; --ink: #ecf3e6; --muted: #b1c3af; --line: #536a52; --action: #b5e17d; }
body { margin: 0; background: var(--surface); color: var(--ink); font: 1rem/1.6 Arial, sans-serif; }
.panel { border: 1px solid var(--line); padding: 1.5rem; }
.secondary { color: var(--muted); }
a { color: var(--action); text-underline-offset: 0.2em; }
button { font: inherit; color: var(--surface); background: var(--action); border: 0; padding: 0.75rem 1.25rem; }
:focus-visible { outline: 3px solid var(--action); outline-offset: 4px; }`, ['color-scheme: light', ':root[data-theme="dark"]', 'background: var(--surface)', 'color: var(--muted)', 'outline: 3px solid var(--action)']],
['Accessible motion system', 'Limit motion to short feedback transitions and an initial entrance. Disable animation and smooth scrolling for reduced-motion preferences, and keep content visible without animations.', `.button { display: inline-flex; min-height: 44px; align-items: center; padding: 0.75rem 1.25rem; background: #2a5c30; color: #fff; border: 0; transition: transform 150ms ease, background 150ms ease; }
@media (hover: hover) { .button:hover { transform: translateY(-2px); background: #1e4a24; } }
.button:active { transform: translateY(1px); }
.button:disabled { opacity: 0.6; cursor: not-allowed; transform: none; }
.entrance { animation: enter 350ms ease-out both; }
@keyframes enter { from { opacity: 0; transform: translateY(8px); } to { opacity: 1; transform: none; } }
@media (prefers-reduced-motion: reduce) { html { scroll-behavior: auto; } .entrance { animation: none; } .button { transition: none; } .button:hover, .button:active { transform: none; } }`, ['min-height: 44px', '@media (hover: hover)', '.button:disabled', '@keyframes enter', '.entrance { animation: none; }']],
['Reusable spacing and component tokens', 'Build a small token system and use it consistently across fields, panels and actions. Prefer gap over margins between layout children and leave native focus visible.', `:root { --space-1: 0.25rem; --space-2: 0.5rem; --space-3: 1rem; --space-4: 1.5rem; --space-5: 2rem; --radius: 0.375rem; --line: #a8b9a2; --ink: #1a3522; }
.stack { display: flex; flex-direction: column; gap: var(--space-3); }
.cluster { display: flex; flex-wrap: wrap; gap: var(--space-2); align-items: center; }
.panel { padding: var(--space-4); border: 1px solid var(--line); border-radius: var(--radius); }
.field { display: grid; gap: var(--space-2); }
.field label { color: var(--ink); font-weight: 600; }
input, select, textarea { font: inherit; padding: var(--space-3); border: 1px solid var(--line); border-radius: var(--radius); max-width: 100%; }
button { min-height: 44px; padding: var(--space-2) var(--space-4); border-radius: var(--radius); }
:focus-visible { outline: 3px solid #2d6b32; outline-offset: 3px; }`, ['--space-3: 1rem', '.stack { display: flex', 'flex-wrap: wrap', '.field { display: grid', 'max-width: 100%']],
['Container-aware component library', 'Use container queries to adapt a component to its allocated space. The parent establishes a query container; the child changes composition without assuming the viewport width.', `.component-slot { container-type: inline-size; }
.project { display: grid; grid-template-columns: 1fr; gap: 1rem; padding: 1.5rem; border: 1px solid #adbea4; border-radius: 0.5rem; }
.project-image { aspect-ratio: 4 / 3; width: 100%; object-fit: cover; }
.project-copy { min-width: 0; }
.project-copy p { overflow-wrap: anywhere; line-height: 1.6; }
.project a { display: inline-flex; align-items: center; min-height: 44px; color: #2a602b; }
@container (min-width: 35rem) { .project { grid-template-columns: minmax(0, 1fr) minmax(0, 1.5fr); align-items: center; } }
@supports not (container-type: inline-size) { .project { max-width: 38rem; } }`, ['container-type: inline-size', 'grid-template-columns: 1fr', 'aspect-ratio: 4 / 3', '@container (min-width: 35rem)', '@supports not']],
['Complete responsive portfolio stylesheet', 'Integrate tokens, navigation, a project grid, forms and print styling. Provide a single-column mobile layout and ensure the portfolio remains useful when printed without background colors.', `:root { --paper: #f2f5eb; --ink: #1d3424; --line: #b5c4ab; --accent: #2a5f2b; }
* { box-sizing: border-box; }
body { margin: 0; background: var(--paper); color: var(--ink); font: 1rem/1.65 Arial, sans-serif; }
.wrap { width: min(72rem, calc(100% - 3rem)); margin-inline: auto; }
header, footer { display: flex; justify-content: space-between; flex-wrap: wrap; gap: 1rem; padding-block: 1.5rem; }
nav { display: flex; flex-wrap: wrap; gap: 1.5rem; }
a { color: var(--accent); text-underline-offset: 0.2em; }
nav a, button { min-height: 44px; display: inline-flex; align-items: center; }
section { padding-block: clamp(2rem, 6vw, 5rem); border-top: 1px solid var(--line); }
h1 { font-size: clamp(2.5rem, 7vw, 5rem); line-height: 1.05; max-width: 16ch; }
.projects { display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 1.5rem; }
.project { min-width: 0; border: 1px solid var(--line); padding: 1.5rem; }
.field { display: grid; gap: 0.5rem; margin-bottom: 1rem; }
input, textarea { font: inherit; padding: 0.75rem; border: 1px solid var(--line); max-width: 100%; }
:focus-visible { outline: 3px solid var(--accent); outline-offset: 4px; }
@media (max-width: 45rem) { .projects { grid-template-columns: 1fr; } .wrap { width: calc(100% - 2rem); } }
@media print { body { color: #000; background: #fff; } nav, form { display: none; } .projects { display: block; } .project { break-inside: avoid; } }`, ['width: min(72rem', 'repeat(3, minmax(0, 1fr))', ':focus-visible', '@media (max-width: 45rem)', '@media print']]
];
