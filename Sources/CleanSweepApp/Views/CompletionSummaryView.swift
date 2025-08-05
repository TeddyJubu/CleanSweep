import SwiftUI

struct CompletionSummaryView: View {
    let appName: String
    let summary: DeletionSummary
    let onReset: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            VStack(alignment: .leading) {
                Text("Uninstall Complete")
                    .font(.system(size: 40, weight: .semibold))
                    .foregroundColor(.primary)
                    .padding(.bottom, 8)

                Text("\(summary.deletedFiles) files were successfully deleted.")
                    .font(.title2)
                    .foregroundColor(.secondary)

                Text("Reclaimed Space: \(summary.reclaimedSpace.formattedFileSize)")
                    .font(.title2)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal)

            Button(action: onReset) {
                Text("Start Over")
                    .font(.title3)
                    .fontWeight(.medium)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(8)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 32)

            Spacer()
        }
        .padding(.vertical, 40)
    }
}
