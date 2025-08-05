import SwiftUI
#if canImport(AppKit)
import AppKit
#endif

// MARK: - Design System Colors
extension Color {
    // Background colors
    static let defaultBackground = Color(.windowBackgroundColor)
    static let neutralBackground = Color(.controlBackgroundColor) 
    static let neutralBorder = Color(.separatorColor)
    
    // Text colors
    static let defaultFont = Color(.labelColor)
    static let subtextColor = Color(.secondaryLabelColor)
    
    // Semantic colors
    static let warning600 = Color.orange
    static let destructivePrimary = Color.red
    static let neutralTertiary = Color(.tertiaryLabelColor)
}

// MARK: - Design System Typography
extension Font {
    static let heading2 = Font.system(size: 24, weight: .bold, design: .default)
    static let heading3 = Font.system(size: 20, weight: .semibold, design: .default)  
    static let bodyBold = Font.system(size: 16, weight: .semibold, design: .default)
    static let body = Font.system(size: 16, weight: .regular, design: .default)
    static let caption = Font.system(size: 12, weight: .regular, design: .default)
}

// MARK: - Design System Spacing
enum Spacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 24
    static let xxl: CGFloat = 32
}

// MARK: - Design System Corner Radius
enum CornerRadius {
    static let sm: CGFloat = 6
    static let md: CGFloat = 8
    static let lg: CGFloat = 12
}
