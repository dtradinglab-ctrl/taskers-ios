import SwiftUI

@main
struct TaskRabbitMVPApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView(viewModel: TasksViewModel())
        }
    }
}
