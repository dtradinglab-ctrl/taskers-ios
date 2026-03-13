import Foundation

@MainActor
final class TasksViewModel: ObservableObject {
    @Published var allTasks: [TaskItem] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    @Published var requesterName = "Sophia"
    @Published var taskerName = "Alex"

    private let api = APIClient()

    func loadTasks() async {
        isLoading = true
        defer { isLoading = false }

        do {
            allTasks = try await api.fetchTasks()
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func createTask(
        title: String,
        details: String,
        budget: String,
        category: String,
        location: String
    ) async -> Bool {
        guard let budgetValue = Double(budget), budgetValue > 0 else {
            errorMessage = "Enter a valid budget amount."
            return false
        }

        do {
            _ = try await api.createTask(
                CreateTaskRequest(
                    title: title,
                    details: details,
                    budget: budgetValue,
                    category: category,
                    location: location,
                    requesterName: requesterName
                )
            )
            await loadTasks()
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func acceptTask(_ task: TaskItem) async {
        do {
            _ = try await api.assignTask(taskId: task.id, taskerName: taskerName)
            await loadTasks()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func completeTask(_ task: TaskItem) async {
        do {
            _ = try await api.completeTask(taskId: task.id)
            await loadTasks()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    var openTasks: [TaskItem] {
        allTasks.filter { $0.status == "open" }
    }

    var myAssignedTasks: [TaskItem] {
        allTasks.filter { $0.taskerName == taskerName && $0.status == "assigned" }
    }

    var myCompletedTasks: [TaskItem] {
        allTasks.filter { $0.taskerName == taskerName && $0.status == "completed" }
    }

    var myPostedTasks: [TaskItem] {
        allTasks.filter { $0.requesterName == requesterName }
    }
}
