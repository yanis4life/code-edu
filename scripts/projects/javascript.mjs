export default [
  {
    title: 'Task board with persistent state',
    overview: 'Build the data layer of a task board. Each task has an identifier, a title and a completion flag. Keep browser persistence behind a small storage interface so the logic also runs in Node. Reject empty titles and update tasks by identifier rather than by their position in an array.',
    code: `const storage = new Map();
const store = { getItem: key => storage.get(key) ?? null, setItem: (key, value) => storage.set(key, value) };
class TaskBoard {
  constructor(store) {
    this.store = store;
    this.tasks = JSON.parse(store.getItem('tasks') || '[]');
  }
  save() { this.store.setItem('tasks', JSON.stringify(this.tasks)); }
  add(title) {
    if (!title.trim()) throw new Error('A title is required');
    const task = { id: crypto.randomUUID(), title: title.trim(), done: false };
    this.tasks.push(task);
    this.save();
    return task;
  }
  complete(id) {
    this.tasks = this.tasks.map(task => task.id === id ? { ...task, done: true } : task);
    this.save();
  }
  remaining() { return this.tasks.filter(task => !task.done); }
}
const board = new TaskBoard(store);
const task = board.add('Write a test');
board.complete(task.id);
console.log(board.remaining().length);`,
    steps: [
      ['Restore saved state', "this.tasks = JSON.parse(store.getItem('tasks') || '[]');", 'Parse the saved JSON once when the board is constructed. An absent key represents an empty board, so the fallback must be the JSON array string.'],
      ['Validate new tasks', "if (!title.trim()) throw new Error('A title is required');", 'Reject whitespace-only titles before allocating an identifier or changing storage. This keeps invalid tasks out of every view.'],
      ['Persist a task list', "save() { this.store.setItem('tasks', JSON.stringify(this.tasks)); }", 'Storage holds strings. Serialize the current task array at the storage boundary instead of making callers know how persistence works.'],
      ['Complete a task immutably', 'this.tasks = this.tasks.map(task => task.id === id ? { ...task, done: true } : task);', 'Match the stable identifier, copy the selected object, and preserve every other task. A title can change without changing identity.'],
      ['Integrate the board workflow', 'remaining() { return this.tasks.filter(task => !task.done); }', 'Run add, complete and remaining as one workflow. The final count is zero because the only task has been completed.']
    ]
  },
  {
    title: 'Shopping cart with integer prices',
    overview: 'Build a cart that calculates money in integer cents. A Map merges repeated products by SKU. Validate quantities, calculate a subtotal, apply a bounded discount, and format currency only at the display boundary.',
    code: `class Cart {
  constructor() { this.lines = new Map(); }
  add(sku, cents, quantity = 1) {
    if (!Number.isInteger(cents) || cents < 0 || !Number.isInteger(quantity) || quantity < 1) throw new Error('Invalid line');
    const previous = this.lines.get(sku);
    if (previous && previous.cents !== cents) throw new Error('Price changed');
    this.lines.set(sku, { cents, quantity: quantity + (previous?.quantity || 0) });
  }
  subtotal() { return [...this.lines.values()].reduce((sum, line) => sum + line.cents * line.quantity, 0); }
  total(discount = 0) {
    if (discount < 0 || discount > 100) throw new Error('Invalid discount');
    return Math.round(this.subtotal() * (100 - discount) / 100);
  }
}
const cart = new Cart();
cart.add('book', 1250, 2);
cart.add('pen', 200);
console.log(new Intl.NumberFormat('en-US', { style: 'currency', currency: 'USD' }).format(cart.total(10) / 100));`,
    steps: [
      ['Validate cents and quantities', "if (!Number.isInteger(cents) || cents < 0 || !Number.isInteger(quantity) || quantity < 1) throw new Error('Invalid line');", 'Integer cents avoid fractional currency drift. Reject negative prices and fractional or zero quantities before touching the cart.'],
      ['Merge repeated products', 'this.lines.set(sku, { cents, quantity: quantity + (previous?.quantity || 0) });', 'A SKU identifies one product line. Adding the same SKU increases quantity while preserving a single line.'],
      ['Calculate the subtotal', 'subtotal() { return [...this.lines.values()].reduce((sum, line) => sum + line.cents * line.quantity, 0); }', 'Multiply each unit price by its quantity and reduce the lines from a zero starting balance. Empty carts therefore total zero.'],
      ['Apply a bounded discount', 'return Math.round(this.subtotal() * (100 - discount) / 100);', 'A percentage is applied once to the subtotal. Round back to integer cents after the calculation.'],
      ['Format the final receipt', "console.log(new Intl.NumberFormat('en-US', { style: 'currency', currency: 'USD' }).format(cart.total(10) / 100));", 'Convert cents to currency units only when formatting. The program prints $24.30 for a subtotal of 2700 cents and a ten percent discount.']
    ]
  },
  {
    title: 'Quiz engine with replay protection',
    overview: 'Build a quiz engine that validates question identifiers and accepts one answer for each question. Keep correct answers in the engine, expose a safe public question view, and compute the result from recorded answers.',
    code: `class Quiz {
  constructor(questions) {
    this.questions = new Map(questions.map(question => [question.id, question]));
    this.answers = new Map();
  }
  publicQuestions() { return [...this.questions.values()].map(({ answer, ...question }) => question); }
  answer(id, choice) {
    const question = this.questions.get(id);
    if (!question) throw new Error('Unknown question');
    if (this.answers.has(id)) throw new Error('Already answered');
    if (!Number.isInteger(choice) || choice < 0 || choice >= question.options.length) throw new Error('Invalid option');
    this.answers.set(id, choice === question.answer);
  }
  result() { return { correct: [...this.answers.values()].filter(Boolean).length, answered: this.answers.size, total: this.questions.size }; }
}
const quiz = new Quiz([{ id: 'types', prompt: 'typeof 3?', options: ['number', 'string'], answer: 0 }]);
quiz.answer('types', 0);
console.log(JSON.stringify(quiz.result()));`,
    steps: [
      ['Index questions by identifier', 'this.questions = new Map(questions.map(question => [question.id, question]));', 'A Map makes identifier lookup explicit. Do not confuse an array position with a stable question identifier.'],
      ['Hide correct answers in the public view', 'publicQuestions() { return [...this.questions.values()].map(({ answer, ...question }) => question); }', 'Object rest creates a new public object without the answer property. Returning the original question would reveal the solution.'],
      ['Reject repeated submissions', "if (this.answers.has(id)) throw new Error('Already answered');", 'A second answer must not replace the first. Check the answer map before recording correctness.'],
      ['Validate the option index', "if (!Number.isInteger(choice) || choice < 0 || choice >= question.options.length) throw new Error('Invalid option');", 'Reject coercible strings and out-of-range indexes instead of accepting whatever compares equal.'],
      ['Produce a result summary', 'result() { return { correct: [...this.answers.values()].filter(Boolean).length, answered: this.answers.size, total: this.questions.size }; }', 'Keep total questions separate from answered questions. This program reports one correct answer out of one question.']
    ]
  },
  {
    title: 'Expense report grouped by category',
    overview: 'Build a small financial reporting pipeline. Validate incoming rows, aggregate integer amounts by category, sort the output, and keep the original rows unchanged. The same pure reporting function can serve a table or an API.',
    code: `function expenseReport(rows) {
  const totals = new Map();
  for (const row of rows) {
    if (!row.category || !Number.isSafeInteger(row.cents) || row.cents < 0) throw new Error('Invalid expense');
    totals.set(row.category, (totals.get(row.category) || 0) + row.cents);
  }
  return [...totals].map(([category, cents]) => ({ category, cents })).sort((a, b) => b.cents - a.cents);
}
const expenses = [{ category: 'travel', cents: 1500 }, { category: 'food', cents: 800 }, { category: 'travel', cents: 500 }];
const report = expenseReport(expenses);
console.log(JSON.stringify(report));
console.log(report.reduce((sum, row) => sum + row.cents, 0));`,
    steps: [
      ['Validate expense records', "if (!row.category || !Number.isSafeInteger(row.cents) || row.cents < 0) throw new Error('Invalid expense');", 'Validate every row before aggregation. Safe integers keep the monetary totals within the exact range of JavaScript numbers.'],
      ['Accumulate category totals', 'totals.set(row.category, (totals.get(row.category) || 0) + row.cents);', 'The first row starts a category at zero; later rows add to its existing total. Travel becomes 2000 cents.'],
      ['Sort a report without mutating input', 'return [...totals].map(([category, cents]) => ({ category, cents })).sort((a, b) => b.cents - a.cents);', 'Sort the newly created report rows, not the original expense list. The comparator puts the largest amount first.'],
      ['Build a representative fixture', "const expenses = [{ category: 'travel', cents: 1500 }, { category: 'food', cents: 800 }, { category: 'travel', cents: 500 }];", 'Use repeated categories to test aggregation rather than a fixture in which every category appears once.'],
      ['Reconcile the grand total', 'console.log(report.reduce((sum, row) => sum + row.cents, 0));', 'The sum of the category totals must match the sum of all original expenses. The printed total is 2800 cents.']
    ]
  },
  {
    title: 'Retryable API client',
    overview: 'Build a fetch wrapper with bounded retries. Retry temporary server failures, stop immediately for permanent client failures, and keep waiting injectable so tests do not sleep. The included transport is deterministic and makes no external request.',
    code: `const pause = milliseconds => new Promise(resolve => setTimeout(resolve, milliseconds));
async function getJson(url, { transport = fetch, wait = pause, attempts = 3 } = {}) {
  if (!Number.isInteger(attempts) || attempts < 1 || attempts > 5) throw new Error('Invalid attempt count');
  for (let attempt = 0; attempt < attempts; attempt++) {
    const response = await transport(url);
    if (response.ok) return response.json();
    if (response.status < 500 || attempt === attempts - 1) throw new Error('Request failed: ' + response.status);
    await wait(100 * 2 ** attempt);
  }
}
let requests = 0;
const transport = async () => ++requests < 2 ? new Response('', { status: 503 }) : Response.json({ ready: true });
const result = await getJson('https://api.example.test/status', { transport, wait: async () => {} });
console.log(result.ready, requests);`,
    steps: [
      ['Bound retry attempts', "if (!Number.isInteger(attempts) || attempts < 1 || attempts > 5) throw new Error('Invalid attempt count');", 'A caller cannot request an unlimited retry loop. Accept a small positive integer and reject every other value.'],
      ['Return successful JSON', 'if (response.ok) return response.json();', 'Read the response as JSON only after the transport returns a success status. Return early so a successful request is not retried.'],
      ['Distinguish permanent failures', "if (response.status < 500 || attempt === attempts - 1) throw new Error('Request failed: ' + response.status);", 'Client errors such as 404 should fail immediately. The last temporary failure must also stop rather than falling out of the loop.'],
      ['Use exponential backoff', 'await wait(100 * 2 ** attempt);', 'The delay grows as 100, 200 and 400 milliseconds. Injecting wait lets a test capture delays without slowing the suite.'],
      ['Test a transient failure end to end', 'const result = await getJson(\'https://api.example.test/status\', { transport, wait: async () => {} });', 'The fake transport fails once and then succeeds. The program prints true and 2, proving that it retried exactly once.']
    ]
  },
  {
    title: 'Event bus with unsubscribe',
    overview: 'Build a small event bus for a browser application. Store listeners by event name, return a cleanup function when subscribing, and emit over a snapshot so listeners can safely remove themselves.',
    code: `class EventBus {
  constructor() { this.listeners = new Map(); }
  on(type, listener) {
    if (!this.listeners.has(type)) this.listeners.set(type, new Set());
    this.listeners.get(type).add(listener);
    return () => this.listeners.get(type)?.delete(listener);
  }
  emit(type, payload) {
    for (const listener of [...(this.listeners.get(type) || [])]) listener(payload);
  }
}
const bus = new EventBus();
const received = [];
const stop = bus.on('saved', item => received.push(item.id));
bus.emit('saved', { id: 7 });
stop();
bus.emit('saved', { id: 8 });
console.log(received.join(','));`,
    steps: [
      ['Create a listener set', 'if (!this.listeners.has(type)) this.listeners.set(type, new Set());', 'A Set avoids duplicate subscriptions of the same function for the same event. Initialize it only on the first subscription.'],
      ['Register a listener', 'this.listeners.get(type).add(listener);', 'Keep event types separate so a saved event cannot notify listeners for an unrelated event.'],
      ['Return a cleanup function', 'return () => this.listeners.get(type)?.delete(listener);', 'The returned closure remembers the event type and listener. Components can clean up without knowing the storage structure.'],
      ['Emit from a snapshot', 'for (const listener of [...(this.listeners.get(type) || [])]) listener(payload);', 'Copy listeners before iterating. Changes made during a callback affect future emissions instead of changing the current iteration.'],
      ['Verify unsubscribe behavior', "console.log(received.join(','));", 'Emit once, unsubscribe, and emit again. Only identifier 7 reaches the listener, which confirms cleanup actually works.']
    ]
  },
  {
    title: 'Search index with ranked matches',
    overview: 'Build a search function that normalizes both query and documents, requires every query word, and ranks title matches before body-only matches. Return stable results without changing the document list.',
    code: `function search(documents, query) {
  const words = query.toLowerCase().trim().split(/\\s+/).filter(Boolean);
  if (!words.length) return [];
  return documents.map(document => {
    const title = document.title.toLowerCase();
    const body = document.body.toLowerCase();
    if (!words.every(word => (title + ' ' + body).includes(word))) return null;
    return { ...document, rank: words.filter(word => title.includes(word)).length };
  }).filter(Boolean).sort((a, b) => b.rank - a.rank || a.id - b.id);
}
const docs = [{ id: 1, title: 'JavaScript arrays', body: 'Map and filter collections' }, { id: 2, title: 'Array methods', body: 'JavaScript map' }];
console.log(search(docs, 'javascript').map(document => document.id).join(','));`,
    steps: [
      ['Normalize query words', 'const words = query.toLowerCase().trim().split(/\\s+/).filter(Boolean);', 'Normalize case and split on runs of whitespace. Removing empty tokens keeps a whitespace-only query from matching every document.'],
      ['Handle an empty query', 'if (!words.length) return [];', 'An empty query returns no results. This is a deliberate product rule rather than an accidental match on an empty string.'],
      ['Require every search word', "if (!words.every(word => (title + ' ' + body).includes(word))) return null;", 'Use every for an AND search. A document is included only if all query words appear somewhere in its title or body.'],
      ['Rank title matches', 'return { ...document, rank: words.filter(word => title.includes(word)).length };', 'A copied result object can include ranking information without adding mutable search state to the original document.'],
      ['Stabilize equal ranks', '}).filter(Boolean).sort((a, b) => b.rank - a.rank || a.id - b.id);', 'Sort high ranks first and break ties by identifier. The same query therefore produces the same ordering.']
    ]
  },
  {
    title: 'Inventory with atomic stock rules',
    overview: 'Build an inventory domain model that prevents overselling. Validate requests before applying changes and return a receipt recording the remaining stock. Keep database persistence outside the model.',
    code: `class Inventory {
  constructor(stock) { this.stock = new Map(Object.entries(stock)); }
  reserve(sku, quantity) {
    if (!Number.isInteger(quantity) || quantity < 1) throw new Error('Invalid quantity');
    if (!this.stock.has(sku)) throw new Error('Unknown product');
    const available = this.stock.get(sku);
    if (available < quantity) throw new Error('Insufficient stock');
    const remaining = available - quantity;
    this.stock.set(sku, remaining);
    return { sku, quantity, remaining };
  }
}
const inventory = new Inventory({ keyboard: 5 });
console.log(JSON.stringify(inventory.reserve('keyboard', 2)));
try { inventory.reserve('keyboard', 4); } catch (error) { console.log(error.message); }
console.log(inventory.stock.get('keyboard'));`,
    steps: [
      ['Validate a reservation quantity', "if (!Number.isInteger(quantity) || quantity < 1) throw new Error('Invalid quantity');", 'Negative or fractional reservations would corrupt stock accounting. Reject them before reading or writing a product.'],
      ['Reject unknown products', "if (!this.stock.has(sku)) throw new Error('Unknown product');", 'Distinguish a missing SKU from a product with zero stock. Map.has checks existence directly.'],
      ['Prevent overselling', "if (available < quantity) throw new Error('Insufficient stock');", 'Check availability before subtracting. A failed request must leave the previous stock unchanged.'],
      ['Apply a successful reservation', 'this.stock.set(sku, remaining);', 'Commit the new amount after all validations pass. The first reservation reduces keyboard stock from five to three.'],
      ['Check the failed-operation boundary', "console.log(inventory.stock.get('keyboard'));", 'The second reservation fails because only three units remain. The final stock must still be three.']
    ]
  },
  {
    title: 'Command dispatcher with explicit errors',
    overview: 'Build a small command router. Parse a command name separately from its arguments, register handlers in a Map, reject unknown commands, and let each handler validate its own input.',
    code: `class Commands {
  constructor() { this.handlers = new Map(); }
  register(name, handler) {
    if (this.handlers.has(name)) throw new Error('Duplicate command');
    this.handlers.set(name, handler);
  }
  run(line) {
    const [name, ...args] = line.trim().split(/\\s+/);
    const handler = this.handlers.get(name);
    if (!handler) throw new Error('Unknown command');
    return handler(args);
  }
}
const commands = new Commands();
commands.register('sum', args => {
  if (!args.length || args.some(value => !Number.isFinite(Number(value)))) throw new Error('Numbers required');
  return args.map(Number).reduce((sum, value) => sum + value, 0);
});
console.log(commands.run('sum 4 5 6'));`,
    steps: [
      ['Reject duplicate command registration', "if (this.handlers.has(name)) throw new Error('Duplicate command');", 'An accidental duplicate should fail visibly instead of silently replacing behavior.'],
      ['Parse a command line', 'const [name, ...args] = line.trim().split(/\\s+/);', 'Destructure the first token as the command name and pass the rest as arguments. Whitespace separates tokens in this small grammar.'],
      ['Reject unknown commands', "if (!handler) throw new Error('Unknown command');", 'Do not attempt to invoke an undefined value. Give callers a specific domain error.'],
      ['Validate all numeric arguments', "if (!args.length || args.some(value => !Number.isFinite(Number(value)))) throw new Error('Numbers required');", 'Reject an empty command and any non-numeric argument. A single bad value must not turn the result into NaN.'],
      ['Integrate registration and execution', "console.log(commands.run('sum 4 5 6'));", 'Register the sum handler, dispatch the command and check its return value. The result is 15.']
    ]
  },
  {
    title: 'Portfolio data service with HTTP responses',
    overview: 'Build a request handler using standard Request and Response objects. Support a project list and individual project routes, validate methods, return JSON errors with real statuses, and keep unknown identifiers distinct from malformed routes.',
    code: `const projects = [{ id: 1, title: 'Task board', tags: ['javascript', 'storage'] }, { id: 2, title: 'Search tool', tags: ['javascript', 'search'] }];
function handle(request) {
  const url = new URL(request.url);
  if (request.method !== 'GET') return Response.json({ error: 'Method not allowed' }, { status: 405, headers: { Allow: 'GET' } });
  if (url.pathname === '/projects') {
    const tag = url.searchParams.get('tag');
    return Response.json(tag ? projects.filter(project => project.tags.includes(tag)) : projects);
  }
  const match = /^\\/projects\\/(\\d+)$/.exec(url.pathname);
  if (match) {
    const project = projects.find(project => project.id === Number(match[1]));
    return project ? Response.json(project) : Response.json({ error: 'Project not found' }, { status: 404 });
  }
  return Response.json({ error: 'Route not found' }, { status: 404 });
}
const response = handle(new Request('https://portfolio.example.test/projects?tag=storage'));
console.log(response.status, (await response.json()).length);`,
    steps: [
      ['Parse URLs with the platform API', 'const url = new URL(request.url);', 'Use URL for path and query parsing. String splitting becomes fragile once query values are encoded.'],
      ['Declare supported methods', "if (request.method !== 'GET') return Response.json({ error: 'Method not allowed' }, { status: 405, headers: { Allow: 'GET' } });", 'A read-only service rejects writes with 405 and an Allow header instead of silently treating them as reads.'],
      ['Filter projects by a tag', 'return Response.json(tag ? projects.filter(project => project.tags.includes(tag)) : projects);', 'Only apply the filter when the query parameter exists. Return an empty JSON array when no project matches.'],
      ['Match a complete identifier route', 'const match = /^\\/projects\\/(\\d+)$/.exec(url.pathname);', 'Anchor both ends of the route expression and accept only decimal digits for the identifier.'],
      ['Run the service contract', "console.log(response.status, (await response.json()).length);", 'Call the handler through a real Request. The storage tag returns status 200 and exactly one project.']
    ]
  }
];
