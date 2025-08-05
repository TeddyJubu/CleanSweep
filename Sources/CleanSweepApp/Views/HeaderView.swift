import SwiftUI

struct HeaderView: View {
    @EnvironmentObject var appState: AppState
    @State private var isHovering = false
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                HStack(spacing: Spacing.md) {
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
                    .font(.heading3)
                    .foregroundColor(.subtextColor)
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
                
                // Dark mode toggle using design system
                IconButton(
                    icon: appState.colorScheme == .light ? "moon.fill" : "sun.max.fill",
                    variant: .neutral,
                    size: .medium
                ) {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        appState.colorScheme = appState.colorScheme == .light ? .dark : .light
                    }
                }
                .help("Toggle Dark Mode")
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
