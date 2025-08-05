import Foundation

extension Int {
    /// Formats file size in human readable format
    var formattedFileSize: String {
        if self == 0 { return "0 Bytes" }
        
        let k = 1024
        let sizes = ["Bytes", "KB", "MB", "GB", "TB"]
        let i = Int(log(Double(self)) / log(Double(k)))
        let size = Double(self) / pow(Double(k), Double(i))
        
        return String(format: "%.2f %@", size, sizes[i])
    }
}

extension Array where Element == FileItem {
    /// Groups files by their type for better organization
    var groupedByType: [FileType: [FileItem]] {
        Dictionary(grouping: self) { $0.type }
    }
    
    /// Calculates total size of all files in the array
    var totalSize: Int {
        reduce(0) { $0 + $1.size }
    }
}
