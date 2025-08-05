import SwiftUI

struct ScanResultsView: View {
    let appName: String
    let files: [FileItem]
    @Binding var selectedFiles: [FileItem]
    let onDelete: () async -> Void
    let onCancel: () -> Void
    
    @State private var isDeleting = false

    var body: some View {
        VStack(spacing: 0) {
            // Results header
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(appName)
                    .font(.system(size: 42, weight: .semibold, design: .default))
                    .foregroundColor(.defaultFont)

                HStack(spacing: Spacing.xxl) {
                    statView(label: "Files Found", value: files.count)
                    statView(label: "Selected", value: selectedFiles.count)
                    statView(label: "To Reclaim", value: selectedFiles.totalSize.formattedFileSize)
                }
            }
            .padding(Spacing.lg)
            .padding(.leading, Spacing.sm)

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
                DSButton(title: "Cancel", variant: .neutralTertiary, size: .medium) {
                    onCancel()
                }

                Spacer()

                DSButton(
                    title: isDeleting ? "Deleting..." : "Delete Selected", 
                    variant: .destructivePrimary, 
                    size: .medium,
                    isLoading: isDeleting,
                    isDisabled: selectedFiles.isEmpty || isDeleting
                ) {
                    Task {
                        isDeleting = true
                        await onDelete()
                        isDeleting = false
                    }
                }
            }
            .padding(.horizontal)
            .padding(.top, Spacing.lg)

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
                .font(.heading3)
                .foregroundColor(.defaultFont)
            Text(label)
                .font(.caption)
                .foregroundColor(.subtextColor)
        }
    }
}

struct FileRowView: View {
    let file: FileItem
    let isSelected: Bool
    let onToggle: () -> Void
    
    var body: some View {
        HStack(spacing: Spacing.sm) {
            Button(action: onToggle) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(isSelected ? .accentColor : .subtextColor)
            }
            .buttonStyle(.plain)
            
            VStack(alignment: .leading, spacing: Spacing.xs / 2) {
                Text(URL(fileURLWithPath: file.path).lastPathComponent)
                    .font(.body)
                    .foregroundColor(.defaultFont)
                    .lineLimit(1)
                Text(file.path)
                    .font(.caption)
                    .foregroundColor(.subtextColor)
                    .lineLimit(1)
            }
            
            Spacer()
            
            Text(file.size.formattedFileSize)
                .font(.caption)
                .foregroundColor(.subtextColor)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            onToggle()
        }
    }
}

