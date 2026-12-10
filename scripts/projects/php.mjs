export default [
['Validated contact form', 'Separate form validation from rendering. Validate email with the built-in filter, cap message length, escape output at the HTML boundary, and return field-specific errors.', `<?php
declare(strict_types=1);
function validateContact(array $input): array {
    $errors = [];
    $name = trim((string)($input['name'] ?? ''));
    $email = filter_var($input['email'] ?? '', FILTER_VALIDATE_EMAIL);
    $message = trim((string)($input['message'] ?? ''));
    if ($name === '' || strlen($name) > 100) $errors['name'] = 'Enter a name up to 100 characters';
    if ($email === false) $errors['email'] = 'Enter a valid email';
    if ($message === '' || strlen($message) > 2000) $errors['message'] = 'Enter a message up to 2000 characters';
    return ['data' => ['name' => $name, 'email' => $email, 'message' => $message], 'errors' => $errors];
}
$result = validateContact(['name' => 'Ada', 'email' => 'ada@example.test', 'message' => 'Hello']);
if ($result['errors'] === []) echo htmlspecialchars($result['data']['name'], ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
else echo json_encode($result['errors'], JSON_THROW_ON_ERROR);`, ['declare(strict_types=1)', 'FILTER_VALIDATE_EMAIL', "$errors['name']", "$errors['message']", 'htmlspecialchars']],
['Password-based login service', 'Hash passwords with PHP password_hash and verify them with password_verify. Return one generic failure for unknown users and incorrect passwords, and never include the hash in a public profile.', `<?php
declare(strict_types=1);
function authenticate(array $users, string $username, string $password): array {
    $user = $users[strtolower($username)] ?? null;
    $hash = $user['password_hash'] ?? password_hash('unusable-fallback', PASSWORD_DEFAULT);
    $valid = password_verify($password, $hash);
    if ($user === null || !$valid || ($user['banned'] ?? false)) throw new RuntimeException('Invalid credentials');
    return ['id' => $user['id'], 'username' => $user['username']];
}
$users = ['ada' => ['id' => 1, 'username' => 'Ada', 'password_hash' => password_hash('example-password', PASSWORD_DEFAULT), 'banned' => false]];
$profile = authenticate($users, 'ADA', 'example-password');
echo json_encode($profile, JSON_THROW_ON_ERROR);`, ['$users[strtolower($username)]', 'password_verify', "throw new RuntimeException('Invalid credentials')", "return ['id'", 'PASSWORD_DEFAULT']],
['PDO task repository', 'Use SQLite through PDO with exception mode and prepared statements. Keep identifiers out of interpolated SQL and return typed row structures instead of HTML.', `<?php
declare(strict_types=1);
$db = new PDO('sqlite::memory:');
$db->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
$db->exec('CREATE TABLE tasks (id INTEGER PRIMARY KEY, title TEXT NOT NULL, done INTEGER NOT NULL DEFAULT 0 CHECK(done IN (0,1)))');
function addTask(PDO $db, string $title): int {
    if (trim($title) === '') throw new InvalidArgumentException('Title required');
    $statement = $db->prepare('INSERT INTO tasks(title) VALUES (?)');
    $statement->execute([trim($title)]);
    return (int)$db->lastInsertId();
}
$id = addTask($db, 'Write tests');
$update = $db->prepare('UPDATE tasks SET done = 1 WHERE id = ?');
$update->execute([$id]);
echo json_encode($db->query('SELECT id, title, done FROM tasks')->fetchAll(PDO::FETCH_ASSOC), JSON_THROW_ON_ERROR);`, ['PDO::ERRMODE_EXCEPTION', "if (trim($title) === '')", "$db->prepare('INSERT", '$statement->execute([trim($title)])', '$update->execute([$id])']],
['JSON request router', 'Build a pure router that returns status, headers and body. Restrict methods and routes, encode JSON with exceptions, and keep sending the HTTP response outside the routing logic.', `<?php
declare(strict_types=1);
function route(string $method, string $path): array {
    $headers = ['Content-Type' => 'application/json', 'X-Content-Type-Options' => 'nosniff'];
    if ($method !== 'GET') return [405, $headers + ['Allow' => 'GET'], ['error' => 'Method not allowed']];
    if ($path === '/health') return [200, $headers, ['status' => 'ok']];
    if (preg_match('~^/projects/([0-9]+)$~', $path, $match)) {
        $projects = [1 => ['id' => 1, 'title' => 'Task board']];
        $project = $projects[(int)$match[1]] ?? null;
        return $project === null ? [404, $headers, ['error' => 'Project not found']] : [200, $headers, $project];
    }
    return [404, $headers, ['error' => 'Route not found']];
}
[$status, $headers, $body] = route('GET', '/projects/1');
echo $status . ' ' . json_encode($body, JSON_THROW_ON_ERROR);`, ["'X-Content-Type-Options' => 'nosniff'", "if ($method !== 'GET')", "if ($path === '/health')", "preg_match('~^/projects/([0-9]+)$~'", 'JSON_THROW_ON_ERROR']],
['Safe document filenames', 'Create a document store that accepts simple filenames rather than filesystem paths. Write into an owned directory, reject traversal, and verify the full write count before returning success.', `<?php
declare(strict_types=1);
function saveDocument(string $directory, string $name, string $content): string {
    if (!preg_match('/^[a-z0-9-]+[.]txt$/D', $name)) throw new InvalidArgumentException('Invalid document name');
    if (strlen($content) > 100000) throw new InvalidArgumentException('Document too large');
    $path = $directory . DIRECTORY_SEPARATOR . $name;
    $written = file_put_contents($path, $content, LOCK_EX);
    if ($written !== strlen($content)) throw new RuntimeException('Incomplete write');
    return $path;
}
$directory = sys_get_temp_dir() . '/notes-' . bin2hex(random_bytes(8));
if (!mkdir($directory, 0700)) throw new RuntimeException('Cannot create directory');
$path = saveDocument($directory, 'first-note.txt', 'Hello PHP');
try { echo file_get_contents($path); }
finally { unlink($path); rmdir($directory); }`, ["preg_match('/^[a-z0-9-]+[.]txt$/D'", 'strlen($content) > 100000', 'DIRECTORY_SEPARATOR', 'file_put_contents($path, $content, LOCK_EX)', '$written !== strlen($content)']],
['Moderation queue', 'Represent pending records explicitly, reject repeat decisions, and apply an allowlisted moderation action. Keep an audit entry for each successful decision.', `<?php
declare(strict_types=1);
final class ModerationQueue {
    private array $items = [];
    private array $audit = [];
    public function submit(int $id, string $body): void {
        if (isset($this->items[$id])) throw new RuntimeException('Duplicate item');
        $this->items[$id] = ['body' => $body, 'state' => 'pending'];
    }
    public function decide(int $id, string $action): void {
        if (!in_array($action, ['approved', 'rejected'], true)) throw new InvalidArgumentException('Invalid decision');
        if (($this->items[$id]['state'] ?? null) !== 'pending') throw new RuntimeException('Item not pending');
        $this->items[$id]['state'] = $action;
        $this->audit[] = ['id' => $id, 'action' => $action];
    }
    public function audit(): array { return $this->audit; }
}
$queue = new ModerationQueue();
$queue->submit(1, 'A useful comment');
$queue->decide(1, 'approved');
echo json_encode($queue->audit(), JSON_THROW_ON_ERROR);`, ['private array $items', 'isset($this->items[$id])', "in_array($action, ['approved', 'rejected'], true)", "!== 'pending'", '$this->audit[]']],
['Signed webhook verifier', 'Verify an HMAC signature over a timestamp and exact raw body. Reject stale timestamps, compare signatures with hash_equals, and decode JSON only after authentication.', `<?php
declare(strict_types=1);
function verifyWebhook(string $body, string $timestamp, string $signature, string $secret, int $now): array {
    if (!ctype_digit($timestamp) || abs($now - (int)$timestamp) > 300) throw new RuntimeException('Expired webhook');
    $expected = hash_hmac('sha256', $timestamp . '.' . $body, $secret);
    if (!hash_equals($expected, $signature)) throw new RuntimeException('Invalid signature');
    $payload = json_decode($body, true, 32, JSON_THROW_ON_ERROR);
    if (!is_array($payload) || !isset($payload['event_id'])) throw new InvalidArgumentException('Invalid payload');
    return $payload;
}
$secret = 'local-webhook-test-key';
$timestamp = (string)time();
$body = '{"event_id":"evt-1","type":"saved"}';
$signature = hash_hmac('sha256', $timestamp . '.' . $body, $secret);
echo verifyWebhook($body, $timestamp, $signature, $secret, time())['event_id'];`, ['abs($now - (int)$timestamp) > 300', "hash_hmac('sha256'", 'hash_equals($expected, $signature)', 'json_decode($body, true, 32, JSON_THROW_ON_ERROR)', "isset($payload['event_id'])"]],
['Pagination and report filters', 'Allowlist report statuses, clamp page size, filter before slicing, and return total matches separately from the current page. Preserve a stable identifier order.', `<?php
declare(strict_types=1);
function report(array $rows, string $status, int $page, int $pageSize): array {
    if (!in_array($status, ['open', 'done'], true)) throw new InvalidArgumentException('Invalid status');
    $page = max(1, $page);
    $pageSize = max(1, min(100, $pageSize));
    $matches = array_values(array_filter($rows, fn(array $row): bool => $row['status'] === $status));
    usort($matches, fn(array $a, array $b): int => $a['id'] <=> $b['id']);
    return ['total' => count($matches), 'items' => array_slice($matches, ($page - 1) * $pageSize, $pageSize)];
}
$rows = [['id' => 3, 'status' => 'open'], ['id' => 1, 'status' => 'open'], ['id' => 2, 'status' => 'done']];
echo json_encode(report($rows, 'open', 1, 1), JSON_THROW_ON_ERROR);`, ["in_array($status, ['open', 'done'], true)", '$pageSize = max(1, min(100', 'array_filter($rows', 'usort($matches', 'array_slice($matches']],
['Unit-tested invoice calculation', 'Calculate invoice totals in integer cents. Enforce positive quantities and bounded discounts, then verify both successful calculations and rejected inputs with explicit checks.', `<?php
declare(strict_types=1);
function invoice(array $lines, int $discount): int {
    if ($discount < 0 || $discount > 100) throw new InvalidArgumentException('Invalid discount');
    $subtotal = 0;
    foreach ($lines as $line) {
        if (!is_int($line['cents']) || !is_int($line['quantity']) || $line['cents'] < 0 || $line['quantity'] < 1) throw new InvalidArgumentException('Invalid line');
        $subtotal += $line['cents'] * $line['quantity'];
    }
    return (int)round($subtotal * (100 - $discount) / 100);
}
$total = invoice([['cents' => 1250, 'quantity' => 2]], 10);
if ($total !== 2250) throw new RuntimeException('Total test failed');
$rejected = false;
try { invoice([], 101); } catch (InvalidArgumentException $error) { $rejected = true; }
if (!$rejected) throw new RuntimeException('Validation test failed');
echo 'Invoice verified';`, ['$discount < 0 || $discount > 100', "is_int($line['cents'])", "$subtotal += $line['cents']", 'return (int)round', 'if (!$rejected)']],
['Application service with repository injection', 'Finish a notes application by composing an interface, an in-memory repository and a validating service. Tests can swap the repository without changing the domain behavior.', `<?php
declare(strict_types=1);
interface NoteRepository {
    public function save(string $text): array;
    public function all(): array;
}
final class MemoryNotes implements NoteRepository {
    private array $notes = [];
    public function save(string $text): array {
        $note = ['id' => count($this->notes) + 1, 'text' => $text];
        $this->notes[] = $note;
        return $note;
    }
    public function all(): array { return $this->notes; }
}
final class NoteService {
    public function __construct(private NoteRepository $repository) {}
    public function create(string $text): array {
        if (trim($text) === '') throw new InvalidArgumentException('Text required');
        return $this->repository->save(trim($text));
    }
}
$repository = new MemoryNotes();
$service = new NoteService($repository);
$note = $service->create(' Learn composition ');
if ($note['text'] !== 'Learn composition' || count($repository->all()) !== 1) throw new RuntimeException('Workflow failed');
echo 'Application verified';`, ['interface NoteRepository', 'implements NoteRepository', 'private NoteRepository $repository', 'return $this->repository->save(trim($text))', 'count($repository->all()) !== 1']]
];
