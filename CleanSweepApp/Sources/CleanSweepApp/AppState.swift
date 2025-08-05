import SwiftUI

class AppState: ObservableObject {
    @Published var currentStep: AppStep = .drop
    @Published var scanResults: [FileItem]?
    @Published var selectedFiles: [FileItem] = []
    @Published var progress: Double = 0.0
    @Published var appName: String = ""
    @Published var deletionSummary: DeletionSummary?
    
    // Add theme management
    @Published var colorScheme: ColorScheme = .light
}

struct FileItem: Identifiable, Equatable {
    var id: UUID = UUID()
    var path: String
    var size: Int
    var type: FileType
}

enum AppStep {
    case drop, scanning, results, deleting, complete
}

enum FileType: CaseIterable {
    case applicationBundle, preferences, cache, logs, applicationSupport, launchAgents, savedState, cookies, webkitData, other
}

struct DeletionSummary {
    var deletedFiles: Int
    var reclaimedSpace: Int
}
