export default [
['Immutable task planner', 'Use data classes and copy to model task completion. Keep identifiers independent from list indexes and expose a read-only view of repository data.', `data class Task(val id: Int, val title: String, val done: Boolean = false)
class Planner {
    private val tasks = linkedMapOf<Int, Task>()
    private var nextId = 1
    fun add(title: String): Task {
        require(title.isNotBlank()) { "Title required" }
        val task = Task(nextId++, title.trim())
        tasks[task.id] = task
        return task
    }
    fun complete(id: Int): Task {
        val task = tasks[id] ?: error("Unknown task")
        return task.copy(done = true).also { tasks[id] = it }
    }
    fun remaining(): List<Task> = tasks.values.filterNot { it.done }
}
fun main() {
    val planner = Planner()
    val task = planner.add("Write tests")
    planner.complete(task.id)
    println(planner.remaining().size)
}`, ['data class Task', 'require(title.isNotBlank())', 'tasks[id] ?: error', 'task.copy(done = true)', 'filterNot { it.done }']],
['Safe record parser', 'Represent success and failure with a sealed interface. Use toIntOrNull rather than throwing for normal invalid input, and handle every result variant with an exhaustive when expression.', `sealed interface Parsed {
    data class Valid(val name: String, val score: Int) : Parsed
    data class Invalid(val reason: String) : Parsed
}
fun parse(line: String): Parsed {
    val cells = line.split(';')
    if (cells.size != 2 || cells[0].isBlank()) return Parsed.Invalid("Invalid row")
    val score = cells[1].toIntOrNull() ?: return Parsed.Invalid("Score must be an integer")
    if (score !in 0..100) return Parsed.Invalid("Score outside range")
    return Parsed.Valid(cells[0].trim(), score)
}
fun main() {
    for (line in listOf("Ada;90", "Grace;bad")) {
        println(when (val result = parse(line)) {
            is Parsed.Valid -> "\${result.name}: \${result.score}"
            is Parsed.Invalid -> result.reason
        })
    }
}`, ['sealed interface Parsed', 'cells.size != 2', 'toIntOrNull()', 'score !in 0..100', 'is Parsed.Invalid ->']],
['Decimal expense report', 'Group expenses using BigDecimal and fold. Validate every amount before aggregation and sort by category for reproducible output.', `import java.math.BigDecimal
data class Expense(val category: String, val amount: BigDecimal)
fun report(rows: List<Expense>): Map<String, BigDecimal> {
    require(rows.all { it.amount.signum() >= 0 }) { "Negative expense" }
    return rows.groupBy { it.category }.mapValues { (_, values) ->
        values.fold(BigDecimal.ZERO) { total, expense -> total + expense.amount }
    }.toSortedMap()
}
fun main() {
    val rows = listOf(Expense("travel", BigDecimal("12.50")), Expense("food", BigDecimal("4.20")), Expense("travel", BigDecimal("2.50")))
    report(rows).forEach { (category, total) -> println("$category: $total") }
}`, ['data class Expense', 'rows.all { it.amount.signum() >= 0 }', 'rows.groupBy', 'values.fold(BigDecimal.ZERO)', '.toSortedMap()']],
['Bounded background jobs', 'Use the JVM executor API from Kotlin to process independent jobs with bounded concurrency. Retrieve futures in input order and guarantee shutdown even when a job fails.', `import java.util.concurrent.Callable
import java.util.concurrent.Executors
fun squares(values: List<Int>): List<Int> {
    val executor = Executors.newFixedThreadPool(2)
    return try {
        val futures = values.map { value -> executor.submit(Callable { Math.multiplyExact(value, value) }) }
        futures.map { it.get() }
    } finally {
        executor.shutdown()
    }
}
fun main() {
    println(squares(listOf(2, 3, 4)))
}`, ['Executors.newFixedThreadPool(2)', 'executor.submit(Callable', 'Math.multiplyExact', 'futures.map { it.get() }', 'executor.shutdown()']],
['Typed HTTP request configuration', 'Build a standard JVM HTTP request from Kotlin. Require HTTPS and enforce request and connection timeouts. Keep response validation separate so it can be tested without a network request.', `import java.net.URI
import java.net.http.HttpClient
import java.net.http.HttpRequest
import java.time.Duration
fun request(url: String): HttpRequest {
    val uri = URI.create(url)
    require(uri.scheme == "https") { "HTTPS required" }
    return HttpRequest.newBuilder(uri).timeout(Duration.ofSeconds(5)).header("Accept", "application/json").GET().build()
}
fun decode(status: Int, body: String): String {
    check(status == 200) { "Unexpected status: $status" }
    require(body.length <= 1000000) { "Response too large" }
    return body
}
fun main() {
    val client = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(5)).build()
    val request = request("https://api.example.test/projects")
    println("\${request.method()} \${decode(200, "[]")}")
}`, ['URI.create(url)', 'require(uri.scheme == "https")', 'timeout(Duration.ofSeconds(5))', 'check(status == 200)', 'connectTimeout(Duration.ofSeconds(5))']],
['Inventory reservation service', 'Hide a mutable stock map behind synchronized operations. Validate quantities, use exact addition for restocking, and prevent a failed reservation from changing state.', `class Inventory {
    private val stock = mutableMapOf<String, Int>()
    @Synchronized fun restock(sku: String, quantity: Int) {
        require(quantity > 0) { "Positive quantity required" }
        stock[sku] = Math.addExact(stock[sku] ?: 0, quantity)
    }
    @Synchronized fun reserve(sku: String, quantity: Int): Int {
        require(quantity > 0) { "Positive quantity required" }
        val available = stock[sku] ?: 0
        check(available >= quantity) { "Insufficient stock" }
        val remaining = available - quantity
        stock[sku] = remaining
        return remaining
    }
}
fun main() {
    val inventory = Inventory()
    inventory.restock("book", 5)
    println(inventory.reserve("book", 2))
}`, ['@Synchronized fun restock', 'require(quantity > 0)', 'Math.addExact', 'check(available >= quantity)', 'stock[sku] = remaining']],
['Searchable document catalog', 'Normalize search terms, reject empty searches, and sort matches deterministically. A pure search function can drive either a command-line list or a UI.', `data class Document(val id: Int, val title: String, val body: String)
fun search(documents: List<Document>, query: String): List<Document> {
    val words = query.trim().lowercase().split(Regex("\\\\s+")).filter { it.isNotBlank() }
    if (words.isEmpty()) return emptyList()
    return documents.filter { document ->
        val text = "\${document.title} \${document.body}".lowercase()
        words.all { it in text }
    }.sortedBy { it.id }
}
fun main() {
    val documents = listOf(Document(2, "Collections", "Kotlin maps"), Document(1, "Kotlin data classes", "Immutable values"))
    println(search(documents, "kotlin").map { it.id })
}`, ['data class Document', 'if (words.isEmpty())', 'documents.filter', 'words.all { it in text }', '.sortedBy { it.id }']],
['File-backed notes', 'Write UTF-8 text through a temporary sibling file and move it into place. Always clean up temporary files and use a temporary directory in the demonstration.', `import java.nio.file.Files
import java.nio.file.Path
import java.nio.file.StandardCopyOption
fun save(target: Path, text: String) {
    val temporary = Files.createTempFile(target.parent, "draft-", ".tmp")
    try {
        Files.writeString(temporary, text)
        Files.move(temporary, target, StandardCopyOption.REPLACE_EXISTING)
    } finally {
        Files.deleteIfExists(temporary)
    }
}
fun main() {
    val directory = Files.createTempDirectory("notes-")
    val target = directory.resolve("note.txt")
    try {
        save(target, "Hello Kotlin")
        println(Files.readString(target))
    } finally {
        Files.deleteIfExists(target)
        Files.deleteIfExists(directory)
    }
}`, ['Files.createTempFile', 'Files.writeString', 'StandardCopyOption.REPLACE_EXISTING', 'Files.deleteIfExists(temporary)', 'Files.readString(target)']],
['Finite-state order workflow', 'Model order status with an enum and restrict transitions in one function. Reject shipping before payment and prevent a completed order from being reopened accidentally.', `enum class Status { DRAFT, PAID, SHIPPED }
data class Order(val id: Int, val status: Status = Status.DRAFT)
fun transition(order: Order, next: Status): Order {
    val allowed = when (order.status) {
        Status.DRAFT -> next == Status.PAID
        Status.PAID -> next == Status.SHIPPED
        Status.SHIPPED -> false
    }
    check(allowed) { "Invalid order transition" }
    return order.copy(status = next)
}
fun main() {
    val draft = Order(1)
    val paid = transition(draft, Status.PAID)
    val shipped = transition(paid, Status.SHIPPED)
    println(shipped)
    check(draft.status == Status.DRAFT)
}`, ['enum class Status', 'when (order.status)', 'Status.SHIPPED -> false', 'check(allowed)', 'order.copy(status = next)']],
['Application with an injected repository', 'Compose a notes service with a repository interface and verify the full workflow using Kotlin check. Keep validation out of the storage implementation and return copied collections.', `data class Note(val id: Int, val text: String)
interface Repository {
    fun save(text: String): Note
    fun all(): List<Note>
}
class MemoryRepository : Repository {
    private val notes = mutableListOf<Note>()
    override fun save(text: String): Note = Note(notes.size + 1, text).also { notes.add(it) }
    override fun all(): List<Note> = notes.toList()
}
class Notes(private val repository: Repository) {
    fun create(text: String): Note {
        require(text.isNotBlank()) { "Text required" }
        return repository.save(text.trim())
    }
}
fun main() {
    val repository = MemoryRepository()
    val service = Notes(repository)
    val note = service.create(" Learn composition ")
    check(note.text == "Learn composition")
    check(repository.all().size == 1)
    println("Application verified")
}`, ['interface Repository', 'class MemoryRepository : Repository', 'notes.toList()', 'class Notes(private val repository', 'check(repository.all().size == 1)']]
];
