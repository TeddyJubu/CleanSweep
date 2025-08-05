import SwiftUI
import UniformTypeIdentifiers
import AppKit

struct DropZoneView: View {
    let onAppDrop: (String) async -> Void
    
    @State private var isDragging = false
    @State private var isHovering = false
    
    var body: some View {
        ZStack {
            // Dashed border rectangle
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(
                    style: StrokeStyle(
                        lineWidth: 2,
                        dash: [8, 8]
                    )
                )
                .foregroundColor(Color.gray.opacity(0.4))
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.clear)
                )
                
            VStack(spacing: 32) {
                // Plus icon
                Image(systemName: "plus")
                    .font(.system(size: 80, weight: .light))
                    .foregroundColor(.primary)
                
                // Main text
                Text("Select apps or drag to uninstall")
                    .font(.title2)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
                
                // Buttons
                VStack(spacing: 16) {
                    // Browse Applications button
                    Button(action: selectApp) {
                        Text("Browse Applications")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 44)
                            .background(Color.black)
                            .cornerRadius(8)
                    }
                    .buttonStyle(.plain)
                    
                    // Test Permissions button
                    Button(action: testPermissions) {
                        Text("Test Permissions")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 44)
                            .background(Color.red)
                            .cornerRadius(8)
                    }
                    .buttonStyle(.plain)
                }
                .frame(maxWidth: 280)
            }
            .padding(60)
        }
        .frame(maxWidth: 500, maxHeight: 400)
        .contentShape(Rectangle())
        .onDrop(of: [.fileURL], isTargeted: $isDragging) { providers in
            handleDrop(providers: providers)
        }
    }
    
    private func handleDrop(providers: [NSItemProvider]) -> Bool {
        for provider in providers {
            if provider.hasItemConformingToTypeIdentifier("public.file-url") {
                _ = provider.loadObject(ofClass: URL.self) { object, error in
                    if let url = object, url.pathExtension == "app" {
                        Task { @MainActor in
                            await onAppDrop(url.path)
                        }
                    }
                }
                return true
            }
        }
        return false
    }
    
    private func selectApp() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.applicationBundle]
        panel.allowsMultipleSelection = false
        
        if panel.runModal() == .OK, let url = panel.url {
            Task { await onAppDrop(url.path) }
        }
    }
    
    private func testPermissions() {
        // Test permissions functionality
        let alert = NSAlert()
        alert.messageText = "Testing Permissions"
        alert.informativeText = "This will test if CleanSweep has the necessary permissions to uninstall applications."
        alert.alertStyle = .informational
        alert.addButton(withTitle: "OK")
        alert.runModal()
    }
}

extension Array where Element == NSItemProvider {
    func loadFirstObject<T>(ofType type: T.Type, completion: @escaping (T) -> Void) where T: NSItemProviderReading {
        if let provider = first(where: { $0.canLoadObject(ofClass: type) }) {
            _ = provider.loadObject(ofClass: type) { object, error in
                DispatchQueue.main.async {
                    if let object = object as? T {
                        completion(object)
                    }
                }
            }
        }
    }
}
