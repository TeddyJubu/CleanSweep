import SwiftUI

struct BarStripesLoadingIndicator: View {
    let barCount: Int
    let barWidth: CGFloat
    let barHeight: CGFloat
    let spacing: CGFloat
    let animationDuration: Double
    let color: Color
    
    @State private var isAnimating = false
    
    init(
        barCount: Int = 5,
        barWidth: CGFloat = 4,
        barHeight: CGFloat = 40,
        spacing: CGFloat = 3,
        animationDuration: Double = 1.2,
        color: Color = .purple
    ) {
        self.barCount = barCount
        self.barWidth = barWidth
        self.barHeight = barHeight
        self.spacing = spacing
        self.animationDuration = animationDuration
        self.color = color
    }
    
    var body: some View {
        HStack(spacing: spacing) {
            ForEach(0..<barCount, id: \.self) { index in
                RoundedRectangle(cornerRadius: barWidth / 2)
                    .fill(color)
                    .frame(width: barWidth, height: barHeight)
                    .scaleEffect(y: isAnimating ? 1.0 : 0.3)
                    .opacity(isAnimating ? 1.0 : 0.6)
                    .animation(
                        .easeInOut(duration: animationDuration)
                            .repeatForever(autoreverses: true)
                            .delay(Double(index) * (animationDuration / Double(barCount))),
                        value: isAnimating
                    )
            }
        }
        .onAppear {
            isAnimating = true
        }
        .onDisappear {
            isAnimating = false
        }
    }
}

#Preview {
    VStack(spacing: 40) {
        BarStripesLoadingIndicator()
        
        BarStripesLoadingIndicator(
            barCount: 7,
            barWidth: 3,
            barHeight: 30,
            spacing: 2,
            animationDuration: 0.8,
            color: .blue
        )
        
        BarStripesLoadingIndicator(
            barCount: 3,
            barWidth: 6,
            barHeight: 50,
            spacing: 4,
            animationDuration: 1.5,
            color: .green
        )
    }
    .padding()
}
