import SwiftUI

struct DSButton: View {
    enum Variant {
        case neutralTertiary
        case destructivePrimary
        case accent
        
        var backgroundColor: Color {
            switch self {
            case .neutralTertiary:
                return Color.clear
            case .destructivePrimary:
                return Color.destructivePrimary
            case .accent:
                return Color.accentColor
            }
        }
        
        var foregroundColor: Color {
            switch self {
            case .neutralTertiary:
                return Color.primary
            case .destructivePrimary:
                return Color.white
            case .accent:
                return Color.white
            }
        }
        
        var borderColor: Color? {
            switch self {
            case .neutralTertiary:
                return Color.neutralBorder
            case .destructivePrimary, .accent:
                return nil
            }
        }
    }
    
    enum Size {
        case small
        case medium
        case large
        
        var padding: (horizontal: CGFloat, vertical: CGFloat) {
            switch self {
            case .small:
                return (Spacing.md, Spacing.xs)
            case .medium:
                return (Spacing.lg, Spacing.sm)
            case .large:
                return (Spacing.xl, Spacing.md)
            }
        }
        
        var font: Font {
            switch self {
            case .small:
                return .caption
            case .medium:
                return .body
            case .large:
                return .bodyBold
            }
        }
    }
    
    let title: String
    let variant: Variant
    let size: Size
    let isLoading: Bool
    let isDisabled: Bool
    let action: () -> Void
    
    init(
        title: String,
        variant: Variant = .accent,
        size: Size = .medium,
        isLoading: Bool = false,
        isDisabled: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.variant = variant
        self.size = size
        self.isLoading = isLoading
        self.isDisabled = isDisabled
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.sm) {
                if isLoading {
                    BarStripesLoadingIndicator(
                        barCount: 3,
                        barWidth: 2,
                        barHeight: 12,
                        spacing: 2,
                        animationDuration: 0.8,
                        color: variant.foregroundColor
                    )
                }
                
                Text(title)
                    .font(size.font)
                    .foregroundColor(variant.foregroundColor)
            }
            .padding(.horizontal, size.padding.horizontal)
            .padding(.vertical, size.padding.vertical)
            .background(
                RoundedRectangle(cornerRadius: CornerRadius.md)
                    .fill(variant.backgroundColor)
                    .overlay(
                        RoundedRectangle(cornerRadius: CornerRadius.md)
                            .stroke(variant.borderColor ?? Color.clear, lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
        .disabled(isDisabled || isLoading)
        .opacity(isDisabled ? 0.5 : 1.0)
    }
}

#Preview {
    VStack(spacing: 16) {
        DSButton(title: "Cancel", variant: .neutralTertiary) { }
        DSButton(title: "Delete Selected", variant: .destructivePrimary) { }
        DSButton(title: "Deleting...", variant: .destructivePrimary, isLoading: true) { }
        DSButton(title: "Continue", variant: .accent) { }
    }
    .padding()
}
