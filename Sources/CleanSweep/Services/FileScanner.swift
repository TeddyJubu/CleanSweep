import Foundation

class FileScanner: ObservableObject {
    private let fileManager = FileManager.default
    
    /// Scans for application-related files in common macOS locations
    /// - Parameter appPath: Full path to the .app bundle
    /// - Returns: Array of found files and their sizes
    @MainActor
    func scanForAppFiles(appPath: String) async throws -> [FileItem] {
        let appName = URL(fileURLWithPath: appPath).deletingPathExtension().lastPathComponent
        let homeDir = fileManager.homeDirectoryForCurrentUser.path
        
        let searchDirectories = [
            "\(homeDir)/Library/Preferences",
            "\(homeDir)/Library/Application Support",
            "\(homeDir)/Library/Caches",
            "\(homeDir)/Library/Logs",
            "\(homeDir)/Library/Saved Application State",
            "\(homeDir)/Library/LaunchAgents",
            "/Library/LaunchDaemons",
            "/Library/Application Support",
            "/Library/Preferences",
            "\(homeDir)/Library/Cookies",
            "\(homeDir)/Library/WebKit"
        ]
        
        var foundFiles: [FileItem] = []
        
        // First, add the main .app bundle itself
        do {
            let appSize = try getDirectorySize(at: appPath)
            foundFiles.append(FileItem(
                path: appPath,
                size: appSize,
                type: .applicationBundle
            ))
        } catch {
            print("Error getting app bundle stats: \(error)")
        }
        
        // Then scan for associated files and directories
        for searchDir in searchDirectories {
            guard fileManager.fileExists(atPath: searchDir) else { continue }
            
            do {
                let items = try findFiles(in: searchDir, matching: appName)
                for item in items {
                    let size = try getItemSize(at: item)
                    foundFiles.append(FileItem(
                        path: item,
                        size: size,
                        type: getFileType(from: item)
                    ))
                }
            } catch {
                print("Search directory failed: \(searchDir) - \(error)")
            }
        }
        
        return foundFiles
    }
    
    /// Finds files and directories matching the app name in a given directory
    private func findFiles(in directory: String, matching appName: String) throws -> [String] {
        var foundItems: [String] = []
        let directoryURL = URL(fileURLWithPath: directory)
        
        guard let enumerator = fileManager.enumerator(
            at: directoryURL,
            includingPropertiesForKeys: [.isDirectoryKey, .nameKey],
            options: [.skipsHiddenFiles],
            errorHandler: { url, error in
                print("Directory enumerator error at \(url): \(error)")
                return true
            }
        ) else {
            return foundItems
        }
        
        for case let url as URL in enumerator {
            let fileName = url.lastPathComponent
            if fileName.localizedCaseInsensitiveContains(appName) {
                foundItems.append(url.path)
            }
        }
        
        return foundItems
    }
    
    /// Gets the size of a file or directory
    private func getItemSize(at path: String) throws -> Int {
        let attributes = try fileManager.attributesOfItem(atPath: path)
        
        if let fileType = attributes[.type] as? FileAttributeType,
           fileType == .typeDirectory {
            return try getDirectorySize(at: path)
        } else {
            return (attributes[.size] as? Int) ?? 0
        }
    }
    
    /// Calculates the total size of a directory recursively
    private func getDirectorySize(at path: String) throws -> Int {
        let url = URL(fileURLWithPath: path)
        var totalSize = 0
        
        guard let enumerator = fileManager.enumerator(
            at: url,
            includingPropertiesForKeys: [.fileSizeKey, .isDirectoryKey],
            options: [.skipsHiddenFiles]
        ) else {
            return 0
        }
        
        for case let fileURL as URL in enumerator {
            do {
                let resourceValues = try fileURL.resourceValues(forKeys: [.fileSizeKey, .isDirectoryKey])
                if let isDirectory = resourceValues.isDirectory, !isDirectory {
                    totalSize += resourceValues.fileSize ?? 0
                }
            } catch {
                print("Error getting file size for \(fileURL): \(error)")
            }
        }
        
        return totalSize
    }
    
    /// Determines the type of file based on its path
    private func getFileType(from path: String) -> FileType {
        if path.hasSuffix(".app") { return .applicationBundle }
        if path.contains("/Preferences/") { return .preferences }
        if path.contains("/Caches/") { return .cache }
        if path.contains("/Logs/") { return .logs }
        if path.contains("/Application Support/") { return .applicationSupport }
        if path.contains("/LaunchAgents/") || path.contains("/LaunchDaemons/") { return .launchAgents }
        if path.contains("/Saved Application State/") { return .savedState }
        if path.contains("/Cookies/") { return .cookies }
        if path.contains("/WebKit/") { return .webkitData }
        return .other
    }
}

extension FileType {
    var displayName: String {
        switch self {
        case .applicationBundle: return "Application Bundle"
        case .preferences: return "Preferences"
        case .cache: return "Cache"
        case .logs: return "Logs"
        case .applicationSupport: return "Application Support"
        case .launchAgents: return "Launch Agents"
        case .savedState: return "Saved State"
        case .cookies: return "Cookies"
        case .webkitData: return "WebKit Data"
        case .other: return "Other"
        }
    }
}
