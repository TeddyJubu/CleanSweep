import SwiftUI

struct ScanResultsView: View {
    let appName: String
    let files: [FileItem]
    @Binding var selectedFiles: [FileItem]
    let onDelete: () async -> Void
    let onCancel: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            // Results header
            VStack(alignment: .leading, spacing: 4) {
                Text(appName)
                    .font(.system(size: 48, weight: .semibold, design: .default))

                HStack(spacing: 32) {
                    statView(label: "Files Found", value: files.count)
                    statView(label: "Selected", value: selectedFiles.count)
                    statView(label: "To Reclaim", value: selectedFiles.totalSize.formattedFileSize)
                }
            }
            .foregroundColor(.primary)
            .padding(16)
            .padding(.leading, 8)

            // File list
            List {
                ForEach(Array(files.groupedByType.keys).sorted { $0.displayName < $1.displayName }, id: \.self) { fileType in
                    Section(header: Text(fileType.displayName).font(.title3).padding(.top, 16)) {
                        ForEach(files.groupedByType[fileType] ?? []) { file in
                            FileRowView(file: file, isSelected: selectedFiles.contains(file)) {
                                toggleSelection(of: file)
                            }
                        }
                    }
                }
            }
            .listStyle(.sidebar)

            // Action buttons
            HStack {
                Button("Cancel", action: onCancel)
                    .buttonStyle(BorderedButtonStyle())

                Spacer()

                Button("Delete Selected") {
                    Task { await onDelete() }
                }
                .buttonStyle(BorderedButtonStyle())
                .disabled(selectedFiles.isEmpty)
            }
            .padding(.horizontal)
            .padding(.top, 16)

        }
        .padding(.bottom)
    }

    private func toggleSelection(of file: FileItem) {
        if let index = selectedFiles.firstIndex(of: file) {
            selectedFiles.remove(at: index)
        } else {
            selectedFiles.append(file)
        }
    }

    private func statView(label: String, value: Any) -> some View {
        VStack {
            Text("\(value)")
                .font(.system(size: 20, weight: .semibold))
            Text(label)
                .font(.system(size: 14))
                .foregroundColor(.secondary)
        }
    }
}

struct FileRowView: View {
    let file: FileItem
    let isSelected: Bool
    let onToggle: () -> Void
    
    var body: some View {
        HStack {
            Button(action: onToggle) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(isSelected ? .accentColor : .secondary)
            }
            .buttonStyle(.plain)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(URL(fileURLWithPath: file.path).lastPathComponent)
                    .font(.body)
                    .lineLimit(1)
                Text(file.path)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            
            Spacer()
            
            Text(file.size.formattedFileSize)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            onToggle()
        }
    }
}

