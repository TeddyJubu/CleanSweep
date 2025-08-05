import SwiftUI
import UniformTypeIdentifiers
import AppKit

struct DropZoneView: View {
    let onAppDrop: (String) async -> Void
    
    @State private var isDragging = false
    @State private var isHovering = false
    @State private var pulseAnimation = false
    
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
                Circle()
                    .fill(LinearGradient(
                        gradient: Gradient(colors: [Color.blue.opacity(0.3), Color.purple.opacity(0.5)]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(width: 80, height: 80)
                    .opacity(isDragging ? 1.0 : 0.0)
                    .scaleEffect(pulseAnimation ? 1.1 : 1.0)
                    .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: pulseAnimation)
                    .onAppear { pulseAnimation = true }
                Image(systemName: isDragging ? "tray.and.arrow.down.fill" : "plus.rectangle.on.folder.fill")
                    .font(.system(size: 80))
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
                        .background(isDragging ? Color.accentColor : Color.secondary.opacity(0.3))
                        .foregroundColor(.white)
                        .cornerRadius(8)
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 24)
                .padding(.top, 16)
            }
        }
        .frame(maxWidth: 400, maxHeight: 400)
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
