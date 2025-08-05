import SwiftUI

struct Badge: View {
    enum Variant {
        case warning
        case neutral
        case destructive
        case success
        
        var backgroundColor: Color {
            switch self {
            case .warning:
                return Color.orange.opacity(0.1)
            case .neutral:
                return Color.gray.opacity(0.1)
            case .destructive:
                return Color.red.opacity(0.1)
            case .success:
                return Color.green.opacity(0.1)
            }
        }
        
        var textColor: Color {
            switch self {
            case .warning:
                return Color.orange
            case .neutral:
                return Color.gray
            case .destructive:
                return Color.red
            case .success:
                return Color.green
            }
        }
    }
    
    let variant: Variant
    let text: String
    let icon: String?
    
    init(variant: Variant, text: String, icon: String? = nil) {
        self.variant = variant
        self.text = text
        self.icon = icon
    }
    
    var body: some View {
        HStack(spacing: Spacing.xs) {
            if let icon = icon {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(variant.textColor)
            }
            
            Text(text)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(variant.textColor)
        }
        .padding(.horizontal, Spacing.sm)
        .padding(.vertical, Spacing.xs)
        .background(
            RoundedRectangle(cornerRadius: CornerRadius.sm)
                .fill(variant.backgroundColor)
        )
    }
}

#Preview {
    VStack(spacing: 16) {
        Badge(variant: .warning, text: "System Files", icon: "folder.fill")
        Badge(variant: .neutral, text: "Cache Files", icon: "doc.fill")
        Badge(variant: .destructive, text: "Delete Required", icon: "trash.fill")
        Badge(variant: .success, text: "Safe to Remove", icon: "checkmark.circle.fill")
    }
    .padding()
}
