import Foundation

struct TaskItem: Codable, Identifiable, Equatable {
    let id: Int
    let title: String
    let details: String
    let budget: Double
    let category: String
    let location: String
    let requesterName: String
    let taskerName: String?
    let status: String
    let createdAt: String
}

struct TaskListResponse: Codable {
    let tasks: [TaskItem]
}

struct SingleTaskResponse: Codable {
    let task: TaskItem
}

struct CreateTaskRequest: Codable {
    let title: String
    let details: String
    let budget: Double
    let category: String
    let location: String
    let requesterName: String
}

struct AssignTaskRequest: Codable {
    let taskerName: String
}
