import SwiftUI

struct HeaderView: View {
    @EnvironmentObject var appState: AppState
    @State private var isHovering = false
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 12) {
                    Image(systemName: "app.badge.checkmark")
                        .font(.system(size: 40, weight: .semibold))
                        .foregroundColor(.accentColor)
                    
                    Text("CleanSweep")
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.accentColor, .blue],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                }
                
                Text("Thoroughly uninstall macOS applications")
                    .font(.title3)
                    .foregroundColor(.secondary)
                    .fontWeight(.medium)
            }
            
            Spacer()
            
            HStack(spacing: 12) {
                // Statistics (if available)
                if let summary = appState.deletionSummary {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("\(summary.deletedFiles) files")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(summary.reclaimedSpace.formattedFileSize)
                            .font(.caption2)
                            .foregroundColor(.green)
                            .fontWeight(.semibold)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(.green.opacity(0.1))
                    .cornerRadius(6)
                }
                
                // Dark mode toggle
                Button {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        appState.colorScheme = appState.colorScheme == .light ? .dark : .light
                    }
                } label: {
                    Image(systemName: appState.colorScheme == .light ? "moon.fill" : "sun.max.fill")
                        .font(.title2)
                        .foregroundColor(.primary)
                        .frame(width: 44, height: 44)
                        .background(Color.secondary.opacity(isHovering ? 0.2 : 0.1))
                        .clipShape(Circle())
                        .scaleEffect(isHovering ? 1.05 : 1.0)
                        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: isHovering)
                }
                .buttonStyle(.plain)
                .help("Toggle Dark Mode")
                .onHover { hovering in
                    isHovering = hovering
                }
            }
        }
        .padding(.horizontal, 30)
        .padding(.vertical, 40)
        .background(
            LinearGradient(
                colors: [
                    Color(.controlBackgroundColor),
                    Color(.controlBackgroundColor).opacity(0.95)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .overlay(
            Rectangle()
                .frame(height: 1)
                .foregroundColor(Color(.separatorColor).opacity(0.8)),
            alignment: .bottom
        )
    }
}
