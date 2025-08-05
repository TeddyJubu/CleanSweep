import SwiftUI

struct IconButton: View {
    enum Variant {
        case neutral
        case destructive
        case accent
        
        var backgroundColor: Color {
            switch self {
            case .neutral:
                return Color.secondary.opacity(0.1)
            case .destructive:
                return Color.destructivePrimary
            case .accent:
                return Color.accentColor
            }
        }
        
        var foregroundColor: Color {
            switch self {
            case .neutral:
                return Color.primary
            case .destructive:
                return Color.white
            case .accent:
                return Color.white
            }
        }
    }
    
    enum Size {
        case small
        case medium
        case large
        
        var buttonSize: CGFloat {
            switch self {
            case .small:
                return 32
            case .medium:
                return 44
            case .large:
                return 56
            }
        }
        
        var iconSize: CGFloat {
            switch self {
            case .small:
                return 14
            case .medium:
                return 18
            case .large:
                return 22
            }
        }
    }
    
    let icon: String
    let variant: Variant
    let size: Size
    let action: () -> Void
    
    init(icon: String, variant: Variant = .neutral, size: Size = .medium, action: @escaping () -> Void) {
        self.icon = icon
        self.variant = variant
        self.size = size
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: size.iconSize, weight: .medium))
                .foregroundColor(variant.foregroundColor)
                .frame(width: size.buttonSize, height: size.buttonSize)
                .background(
                    Circle()
                        .fill(variant.backgroundColor)
                )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    HStack(spacing: 16) {
        IconButton(icon: "moon.fill", variant: .neutral, size: .small) { }
        IconButton(icon: "sun.max.fill", variant: .accent, size: .medium) { }
        IconButton(icon: "trash.fill", variant: .destructive, size: .large) { }
    }
    .padding()
}
