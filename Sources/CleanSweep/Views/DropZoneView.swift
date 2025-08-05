import SwiftUI
import UniformTypeIdentifiers
import AppKit

struct DropZoneView: View {
    let onAppDrop: (String) async -> Void
    
    @State private var isDragging = false
    @State private var isHovering = false
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(style: StrokeStyle(
                    lineWidth: 2, 
                    dash: [10], 
                    dashPhase: isDragging ? 10 : 0)
                )
                .foregroundColor(isDragging ? .accentColor : .secondary)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(isDragging ? Color.accentColor.opacity(0.2) : Color.clear)
                )
                .animation(.easeInOut(duration: 0.3), value: isDragging)
                .aspectRatio(1, contentMode: .fit)
                
            VStack(spacing: 8) {
                Image(systemName: isDragging ? "tray.and.arrow.down.fill" : "plus.rectangle.on.folder.fill")
                    .font(.system(size: 48))
                    .foregroundColor(isDragging ? .primary : .secondary)
                
                Text(isDragging ? "Drop to scan" : "Select apps or drag to uninstall")
                    .font(.title2)
                    .fontWeight(.medium)
                    .foregroundColor(isDragging ? .primary : .secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                Button(action: selectApp) {
                    Text("Browse Applications")
                        .fontWeight(.medium)
                        .padding()
                        .frame(maxWidth: .infinity)
                    .background(isDragging ? Color.purple : (isHovering ? Color.purple.opacity(0.9) : Color.purple.opacity(0.7)))
                        .foregroundColor(.white)
                        .cornerRadius(8)
                }
                .buttonStyle(.plain)
                .onHover { hovering in
                    isHovering = hovering
                }
                .padding(.horizontal, 24)
                .padding(.top, 16)
            }
        }
        .frame(maxWidth: 300, maxHeight: 300)
        .contentShape(Rectangle())
        .onDrop(of: [.fileURL], isTargeted: $isDragging) { providers in
            Task {
                if let provider = providers.first {
                    _ = provider.loadObject(ofClass: URL.self) { object, error in
                        if let url = object, url.pathExtension == "app" {
                            Task { @MainActor in
                                await onAppDrop(url.path)
                            }
                        }
                    }
                }
            }
            return true
        }
    }
    
    private func handleDrop(providers: [NSItemProvider]) -> Bool {
        // This function is no longer used since we handle drop directly in the onDrop closure
        return true
    }
    
    private func selectApp() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.applicationBundle]
        panel.allowsMultipleSelection = false
        
        if panel.runModal() == .OK, let url = panel.url {
            Task { await onAppDrop(url.path) }
        }
    }
}

// Extension removed as it's no longer needed
