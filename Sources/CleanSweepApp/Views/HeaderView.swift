import SwiftUI

struct HeaderView: View {
    @EnvironmentObject var appState: AppState
    @State private var isHovering = false
    
    var body: some View {
        HStack {
            // Brand
            HStack(spacing: Spacing.md) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.secondary.opacity(0.12))
                        .frame(width: 32, height: 32)
                    Image(systemName: "app.badge")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.accentColor)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text("CleanSweep")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(Color(red: 0.16, green: 0.17, blue: 0.20)) // #282C34
                    Text("Effortless app uninstaller")
                        .font(.system(size: 13.7))
                        .foregroundColor(Color.gray)
                }
            }

            Spacer()

            // Theme toggle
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
