import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var scanner = FileScanner()
    @StateObject private var deletor = FileDeletor()
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HeaderView()
            
            // Main Content Area
            ZStack {
                switch appState.currentStep {
                case .drop:
                    VStack { // Center hero
                        DropZoneView { appPath in
                            await handleAppDrop(appPath)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                    .padding(.horizontal, 32)
                    .padding(.top, 94)
                    .padding(.bottom, 158)
                    .transition(.opacity.combined(with: .move(edge: .trailing)))
                    
                case .scanning, .deleting:
                    ProgressView(
                        progress: appState.progress,
                        message: appState.currentStep == .scanning 
                            ? "Scanning \(appState.appName)..."
                            : "Deleting files..."
                    )
                    .transition(.opacity.combined(with: .move(edge: .leading)))
                    
                case .results:
                    if let scanResults = appState.scanResults {
                        ScanResultsView(
                            appName: appState.appName,
                            files: scanResults,
                            selectedFiles: $appState.selectedFiles,
                            onDelete: {
                                await handleDeleteFiles()
                            },
                            onCancel: {
                                resetApp()
                            }
                        )
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                    }
                    
                case .complete:
                    if let summary = appState.deletionSummary {
                        CompletionSummaryView(
                            appName: appState.appName,
                            summary: summary,
                            onReset: {
                                resetApp()
                            }
                        )
                        .transition(.opacity.combined(with: .move(edge: .top)))
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .animation(.easeInOut(duration: 0.3), value: appState.currentStep)
        }
    .background(Color(red: 0.99, green: 0.98, blue: 0.99)) // #FCFCFC
    }
    
    @MainActor
    private func handleAppDrop(_ appPath: String) async {
        let appName = URL(fileURLWithPath: appPath).deletingPathExtension().lastPathComponent
        appState.appName = appName
        appState.currentStep = .scanning
        appState.progress = 0.0
        
        // Simulate progress during scanning
        let progressTask = Task {
            while appState.progress < 90 && appState.currentStep == .scanning {
                try? await Task.sleep(nanoseconds: 200_000_000) // 0.2 seconds
                appState.progress = min(appState.progress + 10, 90)
            }
        }
        
        do {
            let files = try await scanner.scanForAppFiles(appPath: appPath)
            progressTask.cancel()
            appState.progress = 100
            
            appState.scanResults = files
            appState.selectedFiles = files // Select all by default
            
            // Wait a moment before transitioning
            try await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
            appState.currentStep = .results
        } catch {
            progressTask.cancel()
            print("Error scanning app: \(error)")
            resetApp()
        }
    }
    
    @MainActor
    private func handleDeleteFiles() async {
        appState.currentStep = .deleting
        appState.progress = 0.0
        
        // Simulate progress during deletion
        let progressTask = Task {
            while appState.progress < 90 && appState.currentStep == .deleting {
                try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
                appState.progress = min(appState.progress + 15, 90)
            }
        }
        
        do {
            let results = try await deletor.deleteFiles(appState.selectedFiles)
            progressTask.cancel()
            appState.progress = 100
            
            // Check if user cancelled
            let cancelledByUser = results.contains { !$0.success && $0.error == "Operation cancelled by user" }
            
            if cancelledByUser {
                appState.currentStep = .results
                return
            }
            
            // Count successful deletions and calculate total reclaimed space
            let successfulDeletions = results.filter { $0.success }
            let successfulPaths = Set(successfulDeletions.map { $0.path })
            let reclaimedSpace = appState.selectedFiles
                .filter { successfulPaths.contains($0.path) }
                .totalSize
            
            appState.deletionSummary = DeletionSummary(
                deletedFiles: successfulDeletions.count,
                reclaimedSpace: reclaimedSpace
            )
            
            // Wait a moment before transitioning
            try await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
            appState.currentStep = .complete
        } catch {
            progressTask.cancel()
            print("Error deleting files: \(error)")
            appState.currentStep = .results
        }
    }
    
    private func resetApp() {
        appState.currentStep = .drop
        appState.scanResults = nil
        appState.selectedFiles = []
        appState.progress = 0.0
        appState.appName = ""
        appState.deletionSummary = nil
    }
}
