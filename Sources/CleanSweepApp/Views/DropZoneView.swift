import SwiftUI
import UniformTypeIdentifiers
import AppKit

struct DropZoneView: View {
    let onAppDrop: (String) async -> Void
    
    @State private var isDragging = false
    @State private var isHovering = false
    
    var body: some View {
        ZStack {
            // Figma-like overlay + dashed border card
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.gray.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(style: StrokeStyle(lineWidth: 2, dash: [6, 6]))
                        .foregroundColor(Color(red: 0.77, green: 0.80, blue: 0.85).opacity(0.87))
                )
                
            VStack(spacing: 32) {
                // App icon with badge
                ZStack(alignment: .topTrailing) {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.gray.opacity(0.1))
                        .frame(width: 80, height: 80)
                    Image(systemName: "app")
                        .font(.system(size: 32, weight: .semibold))
                        .foregroundColor(.secondary)
                        .offset(y: 8)
                    Circle()
                        .fill(Color(red: 0.94, green: 0.26, blue: 0.26)) // #EF4343
                        .frame(width: 24, height: 24)
                        .overlay(
                            Image(systemName: "xmark")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.white)
                        )
                        .offset(x: 6, y: -6)
                }
                
                // Main text
                VStack(spacing: 12) {
                    Text("Drag Apps Here")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundColor(Color(red: 0.16, green: 0.18, blue: 0.22)) // #292F38
                    Text("Drag and drop any application to safely and completely\nuninstall it")
                        .font(.system(size: 16.9))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                }
                
                // Buttons
                VStack(spacing: 16) {
                    // Browse Applications button (light pill with border)
                    Button(action: selectApp) {
                        HStack(spacing: 8) {
                            Image(systemName: "folder")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Color(red: 0.16, green: 0.18, blue: 0.22))
                            Text("Browse Applications")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(Color(red: 0.16, green: 0.18, blue: 0.22))
                        }
                        .frame(height: 44)
                        .padding(.horizontal, 28)
                        .background(Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color(red: 0.89, green: 0.91, blue: 0.92), lineWidth: 1)
                                .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 1)
                        )
                        .cornerRadius(16)
                    }
                    .buttonStyle(.plain)
                    
                    // Secondary helper text (no second button in figma hero)
                    Text("Or browse and select applications manually")
                        .font(.system(size: 13.7))
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: 672)
            }
            .padding(.vertical, 86)
        }
        .frame(maxWidth: 672, maxHeight: 384)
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
    
    private func testPermissions() { }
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
