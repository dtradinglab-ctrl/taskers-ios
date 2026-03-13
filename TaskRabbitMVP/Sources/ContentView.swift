import SwiftUI

struct ContentView: View {
    @ObservedObject var viewModel: TasksViewModel
    @State private var selectedTab: Int = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            BrowseTasksView(viewModel: viewModel)
                .tabItem {
                    Label("Browse", systemImage: "magnifyingglass")
                }
                .tag(0)

            PostTaskView(viewModel: viewModel, selectedTab: $selectedTab)
                .tabItem {
                    Label("Post", systemImage: "plus.circle")
                }
                .tag(1)

            MyTasksView(viewModel: viewModel)
                .tabItem {
                    Label("My Tasks", systemImage: "list.bullet")
                }
                .tag(2)

            TaskerProfileView(viewModel: viewModel)
                .tabItem {
                    Label("Tasker", systemImage: "person.crop.circle")
                }
                .tag(3)
        }
        .tint(DesignSystem.Colors.action)
        .background(DesignSystem.Colors.canvas.ignoresSafeArea())
        .task {
            await viewModel.loadTasks()
        }
        .alert("Error", isPresented: Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "Unknown error")
        }
    }
}

private struct BrowseTasksView: View {
    @ObservedObject var viewModel: TasksViewModel

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView("Loading tasks...")
                        .tint(DesignSystem.Colors.action)
                } else if viewModel.openTasks.isEmpty {
                    ContentUnavailableView(
                        "No Open Tasks",
                        systemImage: "tray",
                        description: Text("Post a new task to get started.")
                    )
                } else {
                    List(viewModel.openTasks) { task in
                        TaskCard(
                            task: task,
                            primaryAction: {
                                Task {
                                    await viewModel.acceptTask(task)
                                }
                            },
                            secondaryAction: nil
                        )
                        .listRowInsets(EdgeInsets(top: DesignSystem.Spacing.xs, leading: DesignSystem.Spacing.lg, bottom: DesignSystem.Spacing.xs, trailing: DesignSystem.Spacing.lg))
                        .listRowSeparator(.hidden)
                        .listRowBackground(DesignSystem.Colors.canvas)
                    }
                    .listStyle(.plain)
                }
            }
            .background(DesignSystem.Colors.canvas)
            .navigationTitle("Open Tasks")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task { await viewModel.loadTasks() }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.regular)
                }
            }
        }
    }
}

private struct PostTaskView: View {
    @ObservedObject var viewModel: TasksViewModel
    @Binding var selectedTab: Int

    @State private var title = ""
    @State private var details = ""
    @State private var budget = ""
    @State private var category = "Handyman"
    @State private var location = "Miami"

    private let categories = [
        "Handyman",
        "Moving",
        "Furniture Assembly",
        "Cleaning",
        "Delivery"
    ]

    var body: some View {
        NavigationStack {
            Form {
                Section("Requester") {
                    TextField("Name", text: $viewModel.requesterName)
                        .textFieldStyle(.roundedBorder)
                }

                Section("Task") {
                    TextField("Title", text: $title)
                        .textFieldStyle(.roundedBorder)

                    TextField("Details", text: $details, axis: .vertical)
                        .lineLimit(3...6)
                        .textFieldStyle(.roundedBorder)

                    TextField("Budget", text: $budget)
                        .keyboardType(.decimalPad)
                        .textFieldStyle(.roundedBorder)

                    Picker("Category", selection: $category) {
                        ForEach(categories, id: \.self) { value in
                            Text(value)
                        }
                    }

                    TextField("Location", text: $location)
                        .textFieldStyle(.roundedBorder)
                }

                Section {
                    Button("Post Task") {
                        Task {
                            let didCreate = await viewModel.createTask(
                                title: title,
                                details: details,
                                budget: budget,
                                category: category,
                                location: location
                            )
                            if didCreate {
                                title = ""
                                details = ""
                                budget = ""
                                selectedTab = 0
                            }
                        }
                    }
                    .buttonStyle(PrimaryCTAButtonStyle())
                    .disabled(title.isEmpty || details.isEmpty || budget.isEmpty || location.isEmpty)
                    .frame(maxWidth: .infinity)
                    .listRowInsets(EdgeInsets(top: DesignSystem.Spacing.sm, leading: DesignSystem.Spacing.md, bottom: DesignSystem.Spacing.sm, trailing: DesignSystem.Spacing.md))
                }
            }
            .scrollContentBackground(.hidden)
            .background(DesignSystem.Colors.canvas)
            .navigationTitle("Post Task")
        }
    }
}

private struct MyTasksView: View {
    @ObservedObject var viewModel: TasksViewModel

    var body: some View {
        NavigationStack {
            List {
                Section("Accepted Tasks") {
                    if viewModel.myAssignedTasks.isEmpty {
                        Text("No assigned tasks yet")
                            .foregroundStyle(DesignSystem.Colors.textSecondary)
                            .font(DesignSystem.Typography.body)
                    } else {
                        ForEach(viewModel.myAssignedTasks) { task in
                            TaskCard(
                                task: task,
                                primaryAction: {
                                    Task {
                                        await viewModel.completeTask(task)
                                    }
                                },
                                secondaryAction: nil
                            )
                            .listRowInsets(EdgeInsets(top: DesignSystem.Spacing.xs, leading: DesignSystem.Spacing.lg, bottom: DesignSystem.Spacing.xs, trailing: DesignSystem.Spacing.lg))
                            .listRowSeparator(.hidden)
                            .listRowBackground(DesignSystem.Colors.canvas)
                        }
                    }
                }

                Section("Posted by You") {
                    if viewModel.myPostedTasks.isEmpty {
                        Text("No posted tasks yet")
                            .foregroundStyle(DesignSystem.Colors.textSecondary)
                            .font(DesignSystem.Typography.body)
                    } else {
                        ForEach(viewModel.myPostedTasks) { task in
                            TaskCard(task: task, primaryAction: nil, secondaryAction: nil)
                                .listRowInsets(EdgeInsets(top: DesignSystem.Spacing.xs, leading: DesignSystem.Spacing.lg, bottom: DesignSystem.Spacing.xs, trailing: DesignSystem.Spacing.lg))
                                .listRowSeparator(.hidden)
                                .listRowBackground(DesignSystem.Colors.canvas)
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(DesignSystem.Colors.canvas)
            .navigationTitle("My Tasks")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task { await viewModel.loadTasks() }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
    }
}

private struct TaskerProfileView: View {
    @ObservedObject var viewModel: TasksViewModel

    var body: some View {
        NavigationStack {
            Form {
                Section("Profile") {
                    TextField("Tasker Name", text: $viewModel.taskerName)
                        .textFieldStyle(.roundedBorder)
                }

                Section("Stats") {
                    LabeledContent("Assigned") {
                        Text("\(viewModel.myAssignedTasks.count)")
                            .foregroundStyle(DesignSystem.Colors.textPrimary)
                    }
                    LabeledContent("Completed") {
                        Text("\(viewModel.myCompletedTasks.count)")
                            .foregroundStyle(DesignSystem.Colors.textPrimary)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(DesignSystem.Colors.canvas)
            .navigationTitle("Tasker Profile")
        }
    }
}

private struct TaskCard: View {
    let task: TaskItem
    let primaryAction: (() -> Void)?
    let secondaryAction: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.sm) {
            HStack(alignment: .top, spacing: DesignSystem.Spacing.sm) {
                Text(task.title)
                    .font(DesignSystem.Typography.headline)
                    .foregroundStyle(DesignSystem.Colors.textPrimary)
                    .lineLimit(2)

                Spacer()

                Text("$\(Int(task.budget))")
                    .font(DesignSystem.Typography.label)
                    .foregroundStyle(DesignSystem.Colors.action)
                    .accessibilityLabel("Budget \(Int(task.budget)) dollars")
            }

            Text(task.details)
                .font(DesignSystem.Typography.body)
                .foregroundStyle(DesignSystem.Colors.textSecondary)
                .lineLimit(3)

            HStack(spacing: DesignSystem.Spacing.md) {
                Label(task.category, systemImage: "tag")
                Label(task.location, systemImage: "mappin.and.ellipse")
            }
            .font(DesignSystem.Typography.caption)
            .foregroundStyle(DesignSystem.Colors.textSecondary)

            StatusPill(status: task.status)

            if primaryAction != nil || secondaryAction != nil {
                HStack(spacing: DesignSystem.Spacing.sm) {
                    if let primaryAction {
                        Button(task.status == "open" ? "Accept Task" : "Mark Complete", action: primaryAction)
                            .buttonStyle(PrimaryCTAButtonStyle())
                            .accessibilityHint(task.status == "open" ? "Assigns this task to you" : "Marks this task as completed")
                    }

                    if let secondaryAction {
                        Button("Secondary", action: secondaryAction)
                            .buttonStyle(SecondaryCTAButtonStyle())
                    }
                }
            }
        }
        .padding(DesignSystem.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .taskCardStyle()
        .accessibilityElement(children: .contain)
    }
}

private struct StatusPill: View {
    let status: String

    private var content: (text: String, icon: String, color: Color) {
        switch status {
        case "open":
            return ("Open", "circle", DesignSystem.Colors.statusOpen)
        case "assigned":
            return ("Assigned", "person.fill.checkmark", DesignSystem.Colors.statusAssigned)
        case "completed":
            return ("Completed", "checkmark.circle.fill", DesignSystem.Colors.statusCompleted)
        default:
            return (status.capitalized, "questionmark.circle", DesignSystem.Colors.textSecondary)
        }
    }

    var body: some View {
        Label(content.text, systemImage: content.icon)
            .font(DesignSystem.Typography.caption.weight(.semibold))
            .foregroundStyle(content.color)
            .padding(.horizontal, DesignSystem.Spacing.sm)
            .padding(.vertical, DesignSystem.Spacing.xxs)
            .background(content.color.opacity(0.13), in: Capsule(style: .continuous))
            .accessibilityLabel("Status \(content.text)")
    }
}

private enum DesignSystem {
    enum Colors {
        static let canvas = Color(hex: "F5F3F0")
        static let surface = Color.white
        static let textPrimary = Color(hex: "141414")
        static let textSecondary = Color(hex: "3B3B3B")
        static let action = Color(hex: "0B4F6C")
        static let highlight = Color(hex: "F2B134")

        static let statusOpen = Color(hex: "0C78B8")
        static let statusAssigned = Color(hex: "D35400")
        static let statusCompleted = Color(hex: "138000")

        static let border = Color(hex: "D3D9E2")
        static let shadow = Color.black.opacity(0.08)
    }

    enum Typography {
        static let title = Font.system(size: 24, weight: .semibold, design: .rounded)
        static let headline = Font.system(size: 18, weight: .semibold)
        static let body = Font.system(size: 16, weight: .regular)
        static let label = Font.system(size: 15, weight: .semibold)
        static let caption = Font.system(size: 13, weight: .medium)
    }

    enum Spacing {
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
    }

    enum Radius {
        static let sm: CGFloat = 6
        static let md: CGFloat = 12
        static let lg: CGFloat = 20
    }
}

private struct PrimaryCTAButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(DesignSystem.Typography.label)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 48)
            .padding(.horizontal, DesignSystem.Spacing.md)
            .background(DesignSystem.Colors.action, in: RoundedRectangle(cornerRadius: DesignSystem.Radius.md, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: DesignSystem.Radius.md, style: .continuous)
                    .stroke(DesignSystem.Colors.action.opacity(0.25), lineWidth: 1)
            }
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.18), value: configuration.isPressed)
            .contentShape(Rectangle())
    }
}

private struct SecondaryCTAButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(DesignSystem.Typography.label)
            .foregroundStyle(DesignSystem.Colors.action)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 48)
            .padding(.horizontal, DesignSystem.Spacing.md)
            .background(DesignSystem.Colors.surface, in: RoundedRectangle(cornerRadius: DesignSystem.Radius.md, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: DesignSystem.Radius.md, style: .continuous)
                    .stroke(DesignSystem.Colors.action, lineWidth: 1.5)
            }
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.18), value: configuration.isPressed)
            .contentShape(Rectangle())
    }
}

private struct TaskCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: DesignSystem.Radius.md, style: .continuous)
                    .fill(DesignSystem.Colors.surface)
            )
            .overlay {
                RoundedRectangle(cornerRadius: DesignSystem.Radius.md, style: .continuous)
                    .stroke(DesignSystem.Colors.border, lineWidth: 1)
            }
            .shadow(color: DesignSystem.Colors.shadow, radius: 8, x: 0, y: 3)
    }
}

private extension View {
    func taskCardStyle() -> some View {
        modifier(TaskCardModifier())
    }
}

private extension Color {
    init(hex: String) {
        let sanitized = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: sanitized).scanHexInt64(&int)

        let r, g, b: UInt64
        switch sanitized.count {
        case 6:
            (r, g, b) = (int >> 16, int >> 8 & 0xFF, int & 0xFF)
        default:
            (r, g, b) = (0, 0, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: 1
        )
    }
}
