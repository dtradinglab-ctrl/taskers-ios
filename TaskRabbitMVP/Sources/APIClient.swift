import Foundation

enum APIError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case serverError(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid server URL."
        case .invalidResponse:
            return "Invalid server response."
        case .serverError(let message):
            return message
        }
    }
}

final class APIClient {
    // For iOS Simulator on Mac, localhost works for a server running on host machine.
    private let baseURL = "http://127.0.0.1:8080"

    func fetchTasks(status: String? = nil) async throws -> [TaskItem] {
        var urlString = "\(baseURL)/api/tasks"
        if let status {
            urlString += "?status=\(status)"
        }
        guard let url = URL(string: urlString) else { throw APIError.invalidURL }
        let (data, response) = try await URLSession.shared.data(from: url)
        guard let http = response as? HTTPURLResponse else { throw APIError.invalidResponse }
        guard (200...299).contains(http.statusCode) else {
            throw APIError.serverError("Failed to fetch tasks")
        }
        return try JSONDecoder().decode(TaskListResponse.self, from: data).tasks
    }

    func createTask(_ request: CreateTaskRequest) async throws -> TaskItem {
        guard let url = URL(string: "\(baseURL)/api/tasks") else { throw APIError.invalidURL }
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.httpBody = try JSONEncoder().encode(request)

        let (data, response) = try await URLSession.shared.data(for: urlRequest)
        guard let http = response as? HTTPURLResponse else { throw APIError.invalidResponse }
        guard (200...299).contains(http.statusCode) else {
            let message = String(data: data, encoding: .utf8) ?? "Failed to create task"
            throw APIError.serverError(message)
        }
        return try JSONDecoder().decode(SingleTaskResponse.self, from: data).task
    }

    func assignTask(taskId: Int, taskerName: String) async throws -> TaskItem {
        guard let url = URL(string: "\(baseURL)/api/tasks/\(taskId)/assign") else { throw APIError.invalidURL }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(AssignTaskRequest(taskerName: taskerName))

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw APIError.invalidResponse }
        guard (200...299).contains(http.statusCode) else {
            let message = String(data: data, encoding: .utf8) ?? "Failed to assign task"
            throw APIError.serverError(message)
        }
        return try JSONDecoder().decode(SingleTaskResponse.self, from: data).task
    }

    func completeTask(taskId: Int) async throws -> TaskItem {
        guard let url = URL(string: "\(baseURL)/api/tasks/\(taskId)/complete") else { throw APIError.invalidURL }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw APIError.invalidResponse }
        guard (200...299).contains(http.statusCode) else {
            let message = String(data: data, encoding: .utf8) ?? "Failed to complete task"
            throw APIError.serverError(message)
        }
        return try JSONDecoder().decode(SingleTaskResponse.self, from: data).task
    }
}
