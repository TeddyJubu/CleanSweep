import Foundation
import AppKit

class FileDeletor: ObservableObject {
    private let fileManager = FileManager.default
    
    struct DeletionResult {
        let path: String
        let success: Bool
        let error: String?
    }
    
    /// Deletes the specified files with user confirmation
    /// - Parameter files: Array of FileItem objects to delete
    /// - Returns: Array of DeletionResult objects indicating success/failure
    @MainActor
    func deleteFiles(_ files: [FileItem]) async throws -> [DeletionResult] {
        // Request permission before proceeding
        let hasPermission = await requestDeletionPermission(for: files)
        
        guard hasPermission else {
            return files.map { file in
                DeletionResult(path: file.path, success: false, error: "Operation cancelled by user")
            }
        }
        
        var results: [DeletionResult] = []
        
        for file in files {
            do {
                let result = try await deleteItem(at: file.path, type: file.type)
                results.append(result)
            } catch {
                results.append(DeletionResult(
                    path: file.path,
                    success: false,
                    error: error.localizedDescription
                ))
            }
        }
        
        return results
    }
    
    /// Requests permission to delete files from the user
    @MainActor
    private func requestDeletionPermission(for files: [FileItem]) async -> Bool {
        let fileCount = files.count
        let appBundles = files.filter { $0.type == .applicationBundle }.count
        
        var message = "Are you sure you want to permanently delete \(fileCount) item\(fileCount > 1 ? "s" : "")?"
        if appBundles > 0 {
            message += "\n\nThis includes \(appBundles) application\(appBundles > 1 ? "s" : "") that will be completely removed from your system."
        }
        
        message += "\n\nThis action cannot be undone."
        
        let alert = NSAlert()
        alert.messageText = "Permanent Deletion Warning"
        alert.informativeText = message
        alert.alertStyle = .critical
        alert.addButton(withTitle: "Delete")
        alert.addButton(withTitle: "Cancel")
        
        let response = alert.runModal()
        return response == .alertFirstButtonReturn
    }
    
    /// Deletes a single item (file or directory)
    @MainActor
    private func deleteItem(at path: String, type: FileType) async throws -> DeletionResult {
        let url = URL(fileURLWithPath: path)
        
        // Check if the item exists
        guard fileManager.fileExists(atPath: path) else {
            return DeletionResult(path: path, success: false, error: "File does not exist")
        }
        
        // For .app bundles, check if it's running and quit it first
        if type == .applicationBundle {
            let isRunning = try await isAppRunning(at: path)
            if isRunning {
                let quitSuccess = try await quitApp(at: path)
                if !quitSuccess {
                    throw NSError(domain: "CleanSweepError", code: 1, userInfo: [
                        NSLocalizedDescriptionKey: "Cannot delete app: Failed to quit the running application. Please quit the app manually and try again."
                    ])
                }
            }
        }
        
        // Try different deletion strategies
        var lastError: Error?
        
        // Strategy 1: Move to trash (safest)
        do {
            try fileManager.trashItem(at: url, resultingItemURL: nil)
            return DeletionResult(path: path, success: true, error: nil)
        } catch {
            lastError = error
            print("Failed to move to trash: \(error)")
        }
        
        // Strategy 2: Direct deletion (for stubborn files)
        do {
            try fileManager.removeItem(at: url)
            return DeletionResult(path: path, success: true, error: nil)
        } catch {
            lastError = error
            print("Failed to delete directly: \(error)")
        }
        
        // If both strategies failed
        return DeletionResult(path: path, success: false, error: lastError?.localizedDescription)
    }
    
    /// Checks if an application is currently running
    @MainActor
    private func isAppRunning(at path: String) async throws -> Bool {
        let appName = URL(fileURLWithPath: path).deletingPathExtension().lastPathComponent
        let runningApps = NSWorkspace.shared.runningApplications
        
        return runningApps.contains { app in
            app.localizedName == appName || app.bundleURL?.path == path
        }
    }
    
    /// Attempts to quit a running application
    @MainActor
    private func quitApp(at path: String) async throws -> Bool {
        let appName = URL(fileURLWithPath: path).deletingPathExtension().lastPathComponent
        let runningApps = NSWorkspace.shared.runningApplications
        
        guard let app = runningApps.first(where: { runningApp in
            runningApp.localizedName == appName || runningApp.bundleURL?.path == path
        }) else {
            return true // App is not running
        }
        
        // Try to terminate gracefully
        let success = app.terminate()
        if success {
            // Wait a moment for the app to quit
            try await Task.sleep(nanoseconds: 2_000_000_000) // 2 seconds
            
            // Check if it's still running
            let stillRunning = try await isAppRunning(at: path)
            if !stillRunning {
                return true
            }
        }
        
        // If graceful termination failed, try force quit
        let forceSuccess = app.forceTerminate()
        if forceSuccess {
            try await Task.sleep(nanoseconds: 1_000_000_000) // 1 second
            let stillRunning = try await isAppRunning(at: path)
            return !stillRunning
        }
        
        return false
    }
}
