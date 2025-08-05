import SwiftUI

struct HeaderView: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 8) {
                Text("CleanSweep")
                    .font(.system(size: 56, weight: .semibold, design: .default))
                    .foregroundColor(.primary)
                
                Text("Thoroughly uninstall macOS applications")
                    .font(.title3)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Dark mode toggle
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    appState.colorScheme = appState.colorScheme == .light ? .dark : .light
                }
            } label: {
                Image(systemName: appState.colorScheme == .light ? "moon.fill" : "sun.max.fill")
                    .font(.title2)
                    .foregroundColor(.primary)
                    .frame(width: 44, height: 44)
                    .background(Color.secondary.opacity(0.1))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            .help("Toggle Dark Mode")
        }
        .padding(.horizontal, 30)
        .padding(.vertical, 40)
        .background(Color(.controlBackgroundColor))
        .overlay(
            Rectangle()
                .frame(height: 1)
                .foregroundColor(Color(.separatorColor)),
            alignment: .bottom
        )
    }
}
