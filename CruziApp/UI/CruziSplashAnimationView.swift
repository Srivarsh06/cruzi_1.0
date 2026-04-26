import SwiftUI

private struct LogoWidthPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

private struct CarImageView: View {
    var tint: Color

    var body: some View {
        Image("CruziCarIcon")
            .resizable()
            .renderingMode(.template)
            .scaledToFit()
            .foregroundStyle(tint)
    }
}

struct CruziSplashAnimationView<Next: View>: View {
    @ViewBuilder var next: () -> Next

    @State private var logoOpacity: Double = 0
    @State private var carOffset: CGFloat = -260
    @State private var showRadialFill: Bool = false
    @State private var radialScale: CGFloat = 0.01
    @State private var showNextView: Bool = false
    @State private var logoWidth: CGFloat = 0
    @State private var splashOpacity: Double = 1
    @State private var nextOpacity: Double = 0
    @State private var nextScale: CGFloat = 0.99
    @State private var greenCoverOpacity: Double = 0
    @State private var brandElementsOpacity: Double = 1

    private let brandGreen = Color(red: 0.2, green: 0.85, blue: 0.3)

    var body: some View {
        GeometryReader { geo in
            ZStack {
                CruziTheme.background.ignoresSafeArea()

                next()
                    .opacity(nextOpacity)
                    .scaleEffect(nextScale)
                    .allowsHitTesting(showNextView)

                ZStack {
                    Text("CRUZI")
                        .font(.system(size: min(geo.size.width * 0.16, 68), weight: .black, design: .monospaced))
                        .tracking(1.2)
                        .foregroundColor(CruziTheme.textPrimary)
                        .opacity(logoOpacity * brandElementsOpacity)
                        .background(
                            GeometryReader { proxy in
                                Color.clear.preference(key: LogoWidthPreferenceKey.self, value: proxy.size.width)
                            }
                        )

                    CarImageView(tint: brandGreen)
                        .frame(width: min(geo.size.width * 0.24, 120))
                        .offset(x: carOffset, y: -44)
                        .opacity(brandElementsOpacity)

                    if showRadialFill {
                        Circle()
                            .fill(brandGreen)
                            .frame(width: 24, height: 24)
                            .scaleEffect(radialScale)
                            .position(
                                x: geo.size.width / 2 + carOffset,
                                y: geo.size.height / 2 - 44
                            )
                            .allowsHitTesting(false)
                    }

                }
                .opacity(splashOpacity)
                .onPreferenceChange(LogoWidthPreferenceKey.self) { width in
                    logoWidth = width
                }

                Rectangle()
                    .fill(brandGreen)
                    .ignoresSafeArea()
                    .opacity(greenCoverOpacity)
                    .allowsHitTesting(false)
            }
            .onAppear {
                runAnimationSequence(screenWidth: geo.size.width, screenHeight: geo.size.height)
            }
        }
    }

    private func getCarFinalOffset() -> CGFloat {
        guard logoWidth > 0 else { return 70 }
        return logoWidth * 0.14
    }

    private func runAnimationSequence(screenWidth: CGFloat, screenHeight: CGFloat) {
        let carWidth = min(screenWidth * 0.24, 120)
        let sourceX = screenWidth / 2 + getCarFinalOffset()
        let sourceY = screenHeight / 2 - 44
        let cornerDistances = [
            hypot(sourceX, sourceY),
            hypot(screenWidth - sourceX, sourceY),
            hypot(sourceX, screenHeight - sourceY),
            hypot(screenWidth - sourceX, screenHeight - sourceY),
        ]
        let maxDistance = cornerDistances.max() ?? hypot(screenWidth, screenHeight)
        let radialTargetScale = (maxDistance / 12) + 2

        carOffset = -(screenWidth * 0.5 + carWidth)
        radialScale = 0.01
        showRadialFill = false
        showNextView = false
        splashOpacity = 1
        nextOpacity = 0
        nextScale = 0.99
        greenCoverOpacity = 0
        brandElementsOpacity = 1

        withAnimation(.easeOut(duration: 0.35)) {
            logoOpacity = 1
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
            let finalOffset = getCarFinalOffset()
            withAnimation(.easeInOut(duration: 0.6)) {
                carOffset = finalOffset
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.62) {
                withAnimation(.spring(response: 0.15, dampingFraction: 0.8)) {
                    carOffset = finalOffset
                }
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.45) {
            showRadialFill = true
            withAnimation(.easeOut(duration: 0.62)) {
                radialScale = radialTargetScale
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.78) {
            withAnimation(.easeOut(duration: 0.12)) {
                logoOpacity = 0
                brandElementsOpacity = 0
                greenCoverOpacity = 1
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.98) {
            showNextView = true
            withAnimation(.easeInOut(duration: 0.36)) {
                nextOpacity = 1
                nextScale = 1
            }
            withAnimation(.easeInOut(duration: 0.34)) {
                greenCoverOpacity = 0
            }
            withAnimation(.easeInOut(duration: 0.36)) {
                splashOpacity = 0
            }
        }
    }
}
