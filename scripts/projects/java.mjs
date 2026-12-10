export default [
['Task planner with immutable records', 'Use an immutable record for tasks and a LinkedHashMap repository for stable display order. Completion replaces a value instead of mutating the original record.', `import java.util.*;
public class Main {
  record Task(int id, String title, boolean done) {}
  static class Planner {
    private final Map<Integer, Task> tasks = new LinkedHashMap<>();
    private int nextId = 1;
    Task add(String title) {
      if (title.isBlank()) throw new IllegalArgumentException("Title required");
      Task task = new Task(nextId++, title.strip(), false);
      tasks.put(task.id(), task);
      return task;
    }
    void complete(int id) {
      Task task = Objects.requireNonNull(tasks.get(id), "Unknown task");
      tasks.put(id, new Task(id, task.title(), true));
    }
    long remaining() { return tasks.values().stream().filter(task -> !task.done()).count(); }
  }
  public static void main(String[] args) {
    Planner planner = new Planner();
    Task task = planner.add("Write tests");
    planner.complete(task.id());
    System.out.println(planner.remaining());
  }
}`, ['record Task', 'private final Map', 'if (title.isBlank())', 'tasks.put(id, new Task', 'long remaining()']],
['Expense report using BigDecimal', 'Use decimal arithmetic for money, merge values by category, and round only at the presentation boundary. Avoid constructing BigDecimal from a binary floating-point value.', `import java.math.*;
import java.util.*;
public class Main {
  record Expense(String category, BigDecimal amount) {}
  static Map<String, BigDecimal> totals(List<Expense> expenses) {
    Map<String, BigDecimal> result = new TreeMap<>();
    for (Expense expense : expenses) {
      if (expense.amount().signum() < 0) throw new IllegalArgumentException("Negative expense");
      result.merge(expense.category(), expense.amount(), BigDecimal::add);
    }
    return Collections.unmodifiableMap(result);
  }
  public static void main(String[] args) {
    List<Expense> rows = List.of(new Expense("travel", new BigDecimal("12.50")), new Expense("travel", new BigDecimal("2.25")));
    totals(rows).forEach((category, amount) -> System.out.println(category + ": " + amount.setScale(2, RoundingMode.HALF_UP)));
  }
}`, ['record Expense', 'new TreeMap', 'expense.amount().signum() < 0', 'result.merge', 'Collections.unmodifiableMap']],
['Delimited data importer', 'Read simple semicolon-separated records through BufferedReader. Validate column count and positive scores, then aggregate accepted records. This format deliberately excludes embedded delimiters and is not a general CSV parser.', `import java.io.*;
import java.util.*;
public class Main {
  record Score(String name, int points) {}
  static List<Score> parse(Reader input) throws IOException {
    BufferedReader reader = new BufferedReader(input);
    List<Score> scores = new ArrayList<>();
    String line;
    while ((line = reader.readLine()) != null) {
      String[] cells = line.split(";", -1);
      if (cells.length != 2 || cells[0].isBlank()) throw new IllegalArgumentException("Invalid row");
      int points = Integer.parseInt(cells[1]);
      if (points < 0) throw new IllegalArgumentException("Negative score");
      scores.add(new Score(cells[0].strip(), points));
    }
    return List.copyOf(scores);
  }
  public static void main(String[] args) throws IOException {
    List<Score> scores = parse(new StringReader("Ada;90\\nGrace;80\\n"));
    System.out.println(scores.stream().mapToInt(Score::points).sum());
  }
}`, ['BufferedReader reader', 'while ((line = reader.readLine())', 'cells.length != 2', 'Integer.parseInt', 'return List.copyOf']],
['Bounded parallel worker', 'Submit independent jobs to a fixed thread pool, preserve result order through futures, and shut the executor down in a finally block. Bound concurrency instead of creating one thread per input.', `import java.util.*;
import java.util.concurrent.*;
public class Main {
  static List<Integer> squares(List<Integer> values) throws Exception {
    ExecutorService executor = Executors.newFixedThreadPool(2);
    try {
      List<Future<Integer>> pending = new ArrayList<>();
      for (int value : values) pending.add(executor.submit(() -> Math.multiplyExact(value, value)));
      List<Integer> results = new ArrayList<>();
      for (Future<Integer> future : pending) results.add(future.get());
      return results;
    } finally {
      executor.shutdown();
    }
  }
  public static void main(String[] args) throws Exception {
    System.out.println(squares(List.of(2, 3, 4)));
  }
}`, ['Executors.newFixedThreadPool(2)', 'List<Future<Integer>>', 'Math.multiplyExact', 'future.get()', 'executor.shutdown()']],
['HTTP request builder', 'Create a bounded HTTP client configuration and validate a response independently from transport. A timeout prevents a remote service from holding a worker indefinitely. The example builds a request without contacting the network.', `import java.net.URI;
import java.net.http.*;
import java.time.Duration;
public class Main {
  static HttpRequest request(String url) {
    URI uri = URI.create(url);
    if (!"https".equals(uri.getScheme())) throw new IllegalArgumentException("HTTPS required");
    return HttpRequest.newBuilder(uri).timeout(Duration.ofSeconds(5)).header("Accept", "application/json").GET().build();
  }
  static String decode(int status, String body) {
    if (status != 200) throw new IllegalStateException("Unexpected HTTP status " + status);
    if (body.length() > 1000000) throw new IllegalArgumentException("Response too large");
    return body;
  }
  public static void main(String[] args) {
    HttpClient client = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(5)).build();
    HttpRequest request = request("https://api.example.test/projects");
    System.out.println(request.method() + " " + decode(200, "[]"));
  }
}`, ['URI uri = URI.create', '!"https".equals', 'timeout(Duration.ofSeconds(5))', 'if (status != 200)', 'connectTimeout(Duration.ofSeconds(5))']],
['Library checkout service', 'Model available books with a Set and borrowed books with a Map. Synchronize checkout so the availability check and removal form one critical section.', `import java.util.*;
public class Main {
  static class Library {
    private final Set<String> available = new HashSet<>();
    private final Map<String, String> borrowed = new HashMap<>();
    Library(Collection<String> books) { available.addAll(books); }
    synchronized void checkout(String book, String person) {
      if (person.isBlank()) throw new IllegalArgumentException("Borrower required");
      if (!available.remove(book)) throw new IllegalStateException("Book unavailable");
      borrowed.put(book, person);
    }
    synchronized void returnBook(String book) {
      if (borrowed.remove(book) == null) throw new IllegalStateException("Book not borrowed");
      available.add(book);
    }
  }
  public static void main(String[] args) {
    Library library = new Library(List.of("Java notes"));
    library.checkout("Java notes", "Ada");
    library.returnBook("Java notes");
    System.out.println(library.available.size());
  }
}`, ['new HashSet', 'synchronized void checkout', '!available.remove(book)', 'borrowed.put', 'borrowed.remove(book) == null']],
['Atomic file save', 'Write a document to a temporary sibling file and replace the destination atomically when supported. Fall back to a normal replacement only when the filesystem explicitly reports that atomic moves are unsupported.', `import java.nio.file.*;
import java.nio.charset.StandardCharsets;
import java.io.IOException;
public class Main {
  static void save(Path target, String content) throws IOException {
    Path temporary = Files.createTempFile(target.getParent(), "draft-", ".tmp");
    try {
      Files.writeString(temporary, content, StandardCharsets.UTF_8);
      try { Files.move(temporary, target, StandardCopyOption.ATOMIC_MOVE, StandardCopyOption.REPLACE_EXISTING); }
      catch (AtomicMoveNotSupportedException error) { Files.move(temporary, target, StandardCopyOption.REPLACE_EXISTING); }
    } finally { Files.deleteIfExists(temporary); }
  }
  public static void main(String[] args) throws IOException {
    Path directory = Files.createTempDirectory("notes-");
    Path target = directory.resolve("note.txt");
    try { save(target, "Hello Java"); System.out.println(Files.readString(target)); }
    finally { Files.deleteIfExists(target); Files.deleteIfExists(directory); }
  }
}`, ['Files.createTempFile', 'StandardCharsets.UTF_8', 'StandardCopyOption.ATOMIC_MOVE', 'catch (AtomicMoveNotSupportedException', 'Files.deleteIfExists(temporary)']],
['Search with deterministic ranking', 'Build a case-insensitive search over records. Normalize with Locale.ROOT so behavior does not depend on a machine locale, then sort results with a stable identifier tie-breaker.', `import java.util.*;
public class Main {
  record Document(int id, String title, String body) {}
  static List<Document> search(List<Document> documents, String query) {
    String normalized = query.strip().toLowerCase(Locale.ROOT);
    if (normalized.isEmpty()) return List.of();
    return documents.stream().filter(document -> (document.title() + " " + document.body()).toLowerCase(Locale.ROOT).contains(normalized)).sorted(Comparator.comparingInt(Document::id)).toList();
  }
  public static void main(String[] args) {
    List<Document> documents = List.of(new Document(2, "Collections", "Java maps"), new Document(1, "Java records", "Immutable data"));
    search(documents, "JAVA").forEach(document -> System.out.println(document.id() + ": " + document.title()));
  }
}`, ['record Document', 'toLowerCase(Locale.ROOT)', 'if (normalized.isEmpty())', '.filter(document', 'Comparator.comparingInt(Document::id)']],
['Inventory with domain exceptions', 'Keep stock updates behind a synchronized service. Validate positive quantities and use exact arithmetic to catch integer overflow. A rejected reservation leaves the quantity unchanged.', `import java.util.*;
public class Main {
  static class Inventory {
    private final Map<String, Integer> stock = new HashMap<>();
    synchronized void restock(String sku, int quantity) {
      if (quantity <= 0) throw new IllegalArgumentException("Positive quantity required");
      stock.put(sku, Math.addExact(stock.getOrDefault(sku, 0), quantity));
    }
    synchronized int reserve(String sku, int quantity) {
      if (quantity <= 0) throw new IllegalArgumentException("Positive quantity required");
      int available = stock.getOrDefault(sku, 0);
      if (available < quantity) throw new IllegalStateException("Insufficient stock");
      stock.put(sku, available - quantity);
      return available - quantity;
    }
  }
  public static void main(String[] args) {
    Inventory inventory = new Inventory();
    inventory.restock("book", 5);
    System.out.println(inventory.reserve("book", 2));
  }
}`, ['if (quantity <= 0)', 'Math.addExact', 'int available =', 'if (available < quantity)', 'stock.put(sku, available - quantity)']],
['Testable application composition', 'Compose a service with an injected repository interface. Keep validation in the service and persistence in the repository. An in-memory implementation makes the full workflow testable without infrastructure.', `import java.util.*;
public class Main {
  record Note(int id, String text) {}
  interface Repository { Note save(String text); List<Note> all(); }
  static class MemoryRepository implements Repository {
    private final List<Note> notes = new ArrayList<>();
    public Note save(String text) { Note note = new Note(notes.size() + 1, text); notes.add(note); return note; }
    public List<Note> all() { return List.copyOf(notes); }
  }
  static class Notes {
    private final Repository repository;
    Notes(Repository repository) { this.repository = repository; }
    Note create(String text) {
      if (text.isBlank()) throw new IllegalArgumentException("Text required");
      return repository.save(text.strip());
    }
  }
  public static void main(String[] args) {
    Repository repository = new MemoryRepository();
    Notes notes = new Notes(repository);
    Note note = notes.create(" Learn composition ");
    if (!note.text().equals("Learn composition") || repository.all().size() != 1) throw new AssertionError("Workflow failed");
    System.out.println("Application verified");
  }
}`, ['interface Repository', 'implements Repository', 'return List.copyOf(notes)', 'Notes(Repository repository)', 'throw new AssertionError']]
];
