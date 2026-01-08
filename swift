import Foundation


// Abstraction (Protocol)

protocol Printable {
    func printInfo()
}


// MARK: - Enums for Task fields

enum Priority: String, CaseIterable { //фиксировано
    case low = "Low"
    case medium = "Medium"
    case high = "High"
}

enum Status: String, CaseIterable {
    case todo = "ToDo"
    case inProgress = "InProgress"
    case done = "Done"
}


// MARK: - Main Entity (OOP): Task (class)

final class Task: Printable { //реализация протокола
    let id: Int 
    var title: String
    var details: String
    var priority: Priority
    var status: Status

    init(id: Int, title: String, details: String, priority: Priority, status: Status) {
        self.id = id
        self.title = title
        self.details = details //присваиваем данные
        self.priority = priority
        self.status = status
    }

    func printInfo() {
        print("ID: \(id) | \(title) | \(priority.rawValue) | \(status.rawValue)")
        print("   Desc: \(details)")
    }
}


// MARK: - Task Manager (Encapsulation + CRUD)

final class TaskManager {
    private var tasks: [Task] = []  //никто менять не может
    private var nextId: Int = 1

    //  Input helpers
    private func ask(_ prompt: String) -> String {
        print(prompt, terminator: " ")
        return readLine()?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    }

    private func askNonEmpty(_ prompt: String) -> String { // вводиить обязательно 
        var s = ""
        repeat {
            s = ask(prompt)
            if s.isEmpty { print(" Cannot be empty. Try again.") }
        } while s.isEmpty
        return s
    }

    private func askInt(_ prompt: String) -> Int? {
        let s = ask(prompt)
        return Int(s)
    }

    //  Validation / parsing 
    private func pickPriority() -> Priority? {
        print("Choose priority:")
        for (i, p) in Priority.allCases.enumerated() {
            print("\(i + 1)) \(p.rawValue)")
        }
        guard let n = askInt("Enter number:"), (1...Priority.allCases.count).contains(n) else {
            print(" Invalid priority.")
            return nil
        }
        return Priority.allCases[n - 1]
    }

    private func pickStatus() -> Status? {
        print("Choose status:")
        for (i, s) in Status.allCases.enumerated() {
            print("\(i + 1)) \(s.rawValue)")
        }
        guard let n = askInt("Enter number:"), (1...Status.allCases.count).contains(n) else {
            print(" Invalid status.")
            return nil
        }
        return Status.allCases[n - 1]
    }

    //  Search 
    private func findIndex(byId id: Int) -> Int? {
        return tasks.firstIndex(where: { $0.id == id }) //  closure (search)
    }

    
    // MARK: - CRUD
    

    //   Create
    func createTask() {
        let title = askNonEmpty("Enter title:")
        let desc = askNonEmpty("Enter description:")

        guard let pr = pickPriority() else { print(); return }
        guard let st = pickStatus() else { print(); return }

        let t = Task(id: nextId, title: title, details: desc, priority: pr, status: st)
        tasks.append(t)
        nextId += 1

        print(" Task created.\n")
    }

    //  Read
    func listTasks(_ list: [Task]? = nil) {
        let source = list ?? tasks
        guard !source.isEmpty else {
            print("No tasks yet.\n")
            return
        }

        print("---- Tasks ----")
        source.forEach { $0.printInfo() }  //  closure (forEach)
        print()
    }

    //  Update
    func updateTask() {
        guard !tasks.isEmpty else { print("No tasks to update.\n"); return }
        guard let id = askInt("Enter task ID to update:") else { print(" Invalid ID.\n"); return }
        guard let idx = findIndex(byId: id) else { print(" Task not found.\n"); return }

        let task = tasks[idx]
        print("Current task:")
        task.printInfo()

        let newTitle = ask("New title (Enter to keep '\(task.title)'):")
        if !newTitle.isEmpty { task.title = newTitle }

        let newDesc = ask("New description (Enter to keep current):")
        if !newDesc.isEmpty { task.details = newDesc }

        let changePr = ask("Change priority? (y/n):").lowercased()
        if changePr == "y", let pr = pickPriority() {
            task.priority = pr
        }

        let changeSt = ask("Change status? (y/n):").lowercased()
        if changeSt == "y", let st = pickStatus() {
            task.status = st
        }

        print("Task updated.\n")
    }

    //   Delete
    func deleteTask() {
        guard !tasks.isEmpty else { print("No tasks to delete.\n"); return }
        guard let id = askInt("Enter task ID to delete:") else { print(" Invalid ID.\n"); return }
        guard let idx = findIndex(byId: id) else { print(" Task not found.\n"); return }

        let removed = tasks.remove(at: idx)
        print(" Deleted task: \(removed.title)\n")
    }

    
    // MARK: - Filtering / Sorting (Closures as lambdas)
    

    //  closure as function parameter (important for midterm!)
    private func showWhere(_ predicate: (Task) -> Bool) {
        let filtered = tasks.filter(predicate) //  higher-order + closure
        listTasks(filtered)
    }

    func filterMenu() {
        guard !tasks.isEmpty else { print("No tasks to filter.\n"); return }

        print("""
        Filter by:
        1) Status
        2) Priority
        """)
        let choice = ask("Choose:")

        if choice == "1" {
            guard let st = pickStatus() else { print(); return }
            showWhere { $0.status == st }  //  closure passed as parameter
        } else if choice == "2" {
            guard let pr = pickPriority() else { print(); return }
            showWhere { $0.priority == pr } //  closure passed as parameter
        } else {
            print(" Invalid choice.\n")
        }
    }

    func sortMenu() {
        guard !tasks.isEmpty else { print("No tasks to sort.\n"); return }

        print("""
        Sort by:
        1) Priority (High -> Low)
        2) Status (ToDo -> InProgress -> Done)
        """)
        let choice = ask("Choose:")

        if choice == "1" {
            //  closure sorting
            tasks.sort { a, b in
                priorityRank(a.priority) > priorityRank(b.priority)
            }
            print(" Sorted by priority.\n")
            listTasks()
        } else if choice == "2" {
            //  closure sorting
            tasks.sort { a, b in
                statusRank(a.status) < statusRank(b.status)
            }
            print(" Sorted by status.\n")
            listTasks()
        } else {
            print(" Invalid choice.\n")
        }
    }

    private func priorityRank(_ p: Priority) -> Int {
        switch p {
        case .low: return 1
        case .medium: return 2
        case .high: return 3
        }
    }

    private func statusRank(_ s: Status) -> Int {
        switch s {
        case .todo: return 1
        case .inProgress: return 2
        case .done: return 3
        }
    }

    
    // MARK: - Run Menu
    
    func run() {
        while true {
            print("""
            ===== Personal Task Tracker (Swift) =====
            1) Create task
            2) List tasks
            3) Update task
            4) Delete task
            5) Filter tasks
            6) Sort tasks
            0) Exit
            """)

            let choice = ask("Select option:")
            print()

            switch choice {
            case "1": createTask()
            case "2": listTasks()
            case "3": updateTask()
            case "4": deleteTask()
            case "5": filterMenu()
            case "6": sortMenu()
            case "0":
                print("gg")
                return
            default:
                print(" Invalid option.\n")
            }
        }
    }
}


// MARK: - Start Program

let app = TaskManager()
app.run()
