const document = (title, body) => `<!DOCTYPE html>
<html lang="en">
<head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>${title}</title></head>
<body>
<a href="#main">Skip to content</a>
<header><a href="#main">${title}</a></header>
<main id="main">
${body}
</main>
<footer><p>End of ${title.toLowerCase()}.</p></footer>
</body>
</html>`;
export default [
['Semantic developer profile', 'Build a complete profile document with a meaningful title, a skip link and sections named by headings. Use a definition list for paired facts and a real link to navigate to the project section.', document('Developer profile', `<h1>Ada, software student</h1>
<p>I am learning to build useful browser tools.</p>
<nav aria-label="Profile sections"><a href="#projects">Projects</a><a href="#skills">Skills</a></nav>
<section id="projects" aria-labelledby="projects-heading"><h2 id="projects-heading">Projects</h2><article><h3>Task board</h3><p>A local task planner with saved progress.</p></article></section>
<section id="skills" aria-labelledby="skills-heading"><h2 id="skills-heading">Skills</h2><dl><dt>Languages</dt><dd>HTML, CSS and JavaScript</dd><dt>Currently learning</dt><dd>Accessible forms</dd></dl></section>`), ['<html lang="en">', 'href="#main"', 'aria-label="Profile sections"', 'aria-labelledby="projects-heading"', '<dl>']],
['Structured article page', 'Create an article with an author line, a machine-readable publication date and a table of contents that links to actual sections. Keep article-specific footer information inside the article.', document('Understanding browser storage', `<article aria-labelledby="article-title">
<header><h1 id="article-title">Understanding browser storage</h1><p>By Ada · <time datetime="2026-01-15">15 January 2026</time></p></header>
<nav aria-label="Article contents"><ol><li><a href="#strings">Store strings</a></li><li><a href="#json">Encode objects</a></li></ol></nav>
<section id="strings"><h2>Store strings</h2><p>Browser storage stores keys and values as strings.</p><pre><code>localStorage.setItem("theme", "dark");</code></pre></section>
<section id="json"><h2>Encode objects</h2><p>Use <code>JSON.stringify</code> when saving structured data.</p></section>
<footer><p>Read the code in your browser console before changing it.</p></footer>
</article>`), ['<article aria-labelledby', '<time datetime=', 'aria-label="Article contents"', '<pre><code>', '<section id="json">']],
['Accessible registration form', 'Build a registration form with visible labels, browser-native validation and help text linked through aria-describedby. Use fieldset and legend for grouped choices. This static exercise validates locally and does not claim to create a server account.', document('Registration form practice', `<h1>Practice a registration form</h1>
<p>This exercise checks form fields in your browser.</p>
<form method="get" action="#result">
<p><label for="username">Username</label><input id="username" name="username" required minlength="3" maxlength="24" autocomplete="username" aria-describedby="username-help"><small id="username-help">Use 3 to 24 characters.</small></p>
<p><label for="email">Email</label><input id="email" name="email" type="email" required autocomplete="email"></p>
<fieldset><legend>Learning pace</legend><label><input type="radio" name="pace" value="daily" checked>Daily</label><label><input type="radio" name="pace" value="weekly">Weekly</label></fieldset>
<p><label><input type="checkbox" required>I understand this is a practice form.</label></p>
<button type="submit">Validate fields</button>
</form>
<section id="result"><h2>Form exercise</h2><p>The browser blocks submission until the required fields are valid.</p></section>`), ['for="username"', 'aria-describedby="username-help"', 'type="email" required', '<fieldset><legend>', '<button type="submit">']],
['Documentation page with examples', 'Design a documentation hierarchy with an overview, a parameter table and an example. Give data tables a caption and explicit header scopes so the relationships remain readable without visual styling.', document('Task API documentation', `<h1>Task API</h1>
<nav aria-label="Documentation"><a href="#create">Create a task</a><a href="#errors">Errors</a></nav>
<section id="create"><h2>Create a task</h2><p>Send a JSON object with a nonempty title.</p>
<table><caption>Request fields</caption><thead><tr><th scope="col">Field</th><th scope="col">Type</th><th scope="col">Required</th></tr></thead><tbody><tr><th scope="row">title</th><td>string</td><td>Yes</td></tr></tbody></table>
<pre><code>{"title":"Write a test"}</code></pre></section>
<section id="errors"><h2>Errors</h2><dl><dt>400</dt><dd>The title is missing or empty.</dd><dt>401</dt><dd>The request needs authentication.</dd></dl></section>`), ['aria-label="Documentation"', '<caption>Request fields</caption>', 'scope="col"', 'scope="row"', '<pre><code>']],
['Native disclosure gallery', 'Create a gallery of inline SVG illustrations with text alternatives. Use details and summary for optional explanations instead of requiring JavaScript. Inline graphics keep the exercise self-contained.', document('Layout studies', `<h1>Layout studies</h1>
<ul><li><article><h2>Two-column layout</h2><svg role="img" aria-labelledby="columns-title" viewBox="0 0 200 100" width="200"><title id="columns-title">Two equally sized columns</title><rect x="5" y="5" width="90" height="90" fill="#265b3a"/><rect x="105" y="5" width="90" height="90" fill="#8cb871"/></svg><details><summary>Read the layout rule</summary><p>Two columns share the available width with a gap between them.</p></details></article></li>
<li><article><h2>Stacked layout</h2><svg role="img" aria-labelledby="stack-title" viewBox="0 0 200 100" width="200"><title id="stack-title">Two stacked horizontal regions</title><rect x="5" y="5" width="190" height="40" fill="#265b3a"/><rect x="5" y="55" width="190" height="40" fill="#8cb871"/></svg><details><summary>Read the stacking rule</summary><p>Stack regions when the screen no longer supports two readable columns.</p></details></article></li></ul>`), ['<svg role="img"', 'aria-labelledby="columns-title"', '<title id="columns-title">', '<details><summary>', 'viewBox="0 0 200 100"']],
['Course outline with completion controls', 'Build a lesson outline using an ordered list, progress and native checkboxes. Label progress explicitly and use headings to distinguish the course overview from its lesson list.', document('HTML course outline', `<h1>HTML foundations</h1>
<p><label for="course-progress">Course completion</label><progress id="course-progress" value="1" max="4">1 of 4 lessons</progress></p>
<section aria-labelledby="outline-heading"><h2 id="outline-heading">Lessons</h2><ol><li><label><input type="checkbox" checked>Document structure</label></li><li><label><input type="checkbox">Links and navigation</label></li><li><label><input type="checkbox">Forms and validation</label></li><li><label><input type="checkbox">Complete document project</label></li></ol></section>
<aside aria-labelledby="practice-heading"><h2 id="practice-heading">Practice advice</h2><p>Open each example in a browser and navigate it with the keyboard.</p></aside>`), ['<progress id="course-progress"', 'max="4"', 'aria-labelledby="outline-heading"', '<ol>', '<aside aria-labelledby']],
['Event information page', 'Mark dates with time, provide a schedule table, and make address and contact details available as text. Avoid using a table for the overall page layout.', document('Browser tools workshop', `<h1>Browser tools workshop</h1><p><time datetime="2026-04-20T10:00:00Z">20 April 2026, 10:00 UTC</time></p>
<section><h2>Location</h2><address>Learning studio, Central district<br><a href="mailto:events@example.test">events@example.test</a></address></section>
<section><h2>Schedule</h2><table><caption>Workshop sessions</caption><thead><tr><th scope="col">Time</th><th scope="col">Session</th></tr></thead><tbody><tr><th scope="row">10:00</th><td>Read a page structure</td></tr><tr><th scope="row">11:00</th><td>Build an accessible form</td></tr></tbody></table></section>
<section><h2>Preparation</h2><ul><li>A browser with developer tools</li><li>A text editor</li></ul></section>`), ['<time datetime=', '<address>', 'href="mailto:', '<caption>Workshop sessions</caption>', '<th scope="row">']],
['Product specification page', 'Present a product description, structured specifications and a quantity control with native bounds. Use a definition list for attributes and separate product information from the practice order form.', document('Programming notebook', `<h1>Programming notebook</h1><p>A notebook for sketches, code traces and debugging notes.</p>
<section><h2>Specifications</h2><dl><dt>Pages</dt><dd>120</dd><dt>Paper</dt><dd>Dot grid</dd><dt>Binding</dt><dd>Lay-flat</dd></dl></section>
<section><h2>Practice an order</h2><p>This form demonstrates quantity validation.</p><form method="get" action="#order-result"><label for="quantity">Quantity</label><input id="quantity" name="quantity" type="number" min="1" max="10" step="1" value="1" required><button type="submit">Validate quantity</button></form></section>
<section id="order-result"><h2>Order exercise</h2><p>A valid quantity is a whole number between one and ten.</p></section>`), ['<dl>', 'for="quantity"', 'type="number"', 'min="1" max="10" step="1"', 'id="order-result"']],
['Blog archive and article previews', 'Create a blog archive with independent articles, publication dates and links to matching page sections. Use short summaries as paragraphs and reserve headings for article titles.', document('Learning journal', `<h1>Learning journal</h1><p>Notes from building a first browser app.</p>
<nav aria-label="Journal topics"><a href="#state">Application state</a><a href="#testing">Testing</a></nav>
<article id="state"><header><h2>Saving application state</h2><time datetime="2026-02-01">1 February 2026</time></header><p>Separate the state model from the code that renders it. This makes restoring saved data easier to test.</p><details><summary>Read the experiment</summary><p>Reload the page after changing one saved task and compare the restored state.</p></details></article>
<article id="testing"><header><h2>Testing a boundary</h2><time datetime="2026-02-03">3 February 2026</time></header><p>An empty title is a useful test case because it should fail before the state changes.</p></article>`), ['aria-label="Journal topics"', '<article id="state">', '<time datetime="2026-02-01">', '<details><summary>', '<article id="testing">']],
['Complete accessible portfolio document', 'Combine landmarks, descriptive navigation, projects, a skills table and a contact section in one complete portfolio. Verify every fragment link has a destination and every heading follows the document hierarchy.', document('Ada | Browser application developer', `<h1>Ada builds browser tools</h1><p>Projects in semantic HTML, responsive CSS and JavaScript.</p>
<nav aria-label="Portfolio"><a href="#work">Work</a><a href="#skills">Skills</a><a href="#contact">Contact</a></nav>
<section id="work"><h2>Selected projects</h2><article><h3>Task board</h3><p>A task planner with local persistence and keyboard controls.</p><ul><li>Validated input</li><li>Saved state</li><li>Accessible controls</li></ul></article><article><h3>Expense report</h3><p>A category report using integer monetary amounts.</p></article></section>
<section id="skills"><h2>Skills</h2><table><caption>Practice areas</caption><thead><tr><th scope="col">Area</th><th scope="col">Applied in</th></tr></thead><tbody><tr><th scope="row">HTML</th><td>Forms and landmarks</td></tr><tr><th scope="row">JavaScript</th><td>State and validation</td></tr></tbody></table></section>
<section id="contact"><h2>Contact</h2><p><a href="mailto:ada@example.test">Email Ada</a></p></section>`), ['aria-label="Portfolio"', '<section id="work">', '<h3>Expense report</h3>', '<caption>Practice areas</caption>', '<section id="contact">']]
];
