import SwiftUI

struct IconWithBackground: View {
    enum Variant {
        case warning
        case neutral
        case destructive
        
        var backgroundColor: Color {
            switch self {
            case .warning:
                return Color.orange.opacity(0.1)
            case .neutral:
                return Color.gray.opacity(0.1)
            case .destructive:
                return Color.red.opacity(0.1)
            }
        }
        
        var iconColor: Color {
            switch self {
            case .warning:
                return Color.orange
            case .neutral:
                return Color.gray
            case .destructive:
                return Color.red
            }
        }
    }
    
    enum Size {
        case small
        case medium
        case large
        
        var dimension: CGFloat {
            switch self {
            case .small: return 32
            case .medium: return 40
            case .large: return 48
            }
        }
        
        var iconSize: CGFloat {
            switch self {
            case .small: return 16
            case .medium: return 20  
            case .large: return 24
            }
        }
    }
    
    let variant: Variant
    let size: Size
    let icon: String
    let square: Bool
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: square ? CornerRadius.sm : size.dimension / 2)
                .fill(variant.backgroundColor)
                .frame(width: size.dimension, height: size.dimension)
            
            Image(systemName: icon)
                .font(.system(size: size.iconSize, weight: .medium))
                .foregroundColor(variant.iconColor)
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        IconWithBackground(
            variant: .warning,
            size: .large,
            icon: "app.badge",
            square: true
        )
        
        IconWithBackground(
            variant: .neutral,
            size: .medium,
            icon: "folder",
            square: false
        )
        
        IconWithBackground(
            variant: .destructive,
            size: .small,
            icon: "trash",
            square: true
        )
    }
    .padding()
}
