// MARK: - OnboardingView.swift
// First-launch slides (mockup2-style flow, Cruzi copy).

import SwiftUI

struct OnboardingView: View {
    let onDone: () -> Void

    var body: some View {
        CruziSplashAnimationView {
            OnboardingSlidesView(onDone: onDone)
        }
    }
}

private struct OnboardingSlidesView: View {
    let onDone: () -> Void
    @State private var step = 0

    private let slides: [(String, String, String)] = [
        ("graduation.cap.fill", "Campus rides\nreimagined", "Safe affordable rides for UIUC students"),
        ("lock.shield.fill", "Verified students\nonly", "Every rider and driver uses a university email"),
        ("dollarsign.circle.fill", "Save more\ntogether", "More riders means lower cost per seat"),
    ]

    var body: some View {
        ZStack {
            CruziTheme.background.ignoresSafeArea()
            RadialGradient(
                colors: [CruziTheme.neonGreen.opacity(0.12), .clear],
                center: .top,
                startRadius: 0,
                endRadius: 400
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                ZStack {
                    Circle()
                        .fill(CruziTheme.accentSoft)
                        .frame(width: 120, height: 120)
                    if step == 0 {
                        CruziNeonSideCarView(width: 86, height: 54, showGlow: false, accent: CruziTheme.neonGreen)
                    } else {
                        Image(systemName: slides[step].0)
                            .font(.system(size: 54))
                            .foregroundColor(CruziTheme.neonGreen)
                    }
                }
                .id(step)
                .transition(.scale.combined(with: .opacity))
                .padding(.bottom, 40)

                VStack(spacing: 14) {
                    Text(slides[step].1)
                        .font(.system(size: 34, weight: .semibold, design: .default))
                        .tracking(0.2)
                        .lineSpacing(3)
                        .foregroundColor(CruziTheme.textPrimary)
                        .multilineTextAlignment(.center)
                    Text(slides[step].2)
                        .font(.system(size: 17, weight: .regular, design: .default))
                        .tracking(0.15)
                        .lineSpacing(4)
                        .foregroundColor(CruziTheme.textSecondary)
                        .multilineTextAlignment(.center)
                }
                .id(step)
                .transition(.opacity.combined(with: .move(edge: .bottom)))
                .padding(.horizontal, 32)

                Spacer()

                HStack(spacing: 8) {
                    ForEach(0..<3, id: \.self) { i in
                        Capsule()
                            .fill(i == step ? CruziTheme.neonGreen : CruziTheme.border)
                            .frame(width: i == step ? 24 : 8, height: 8)
                            .animation(.spring(response: 0.3), value: step)
                    }
                }
                .padding(.bottom, 32)

                CRButton(title: step < 2 ? "Continue" : "Get Started") {
                    withAnimation(.spring(response: 0.4)) {
                        if step < 2 { step += 1 } else { onDone() }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 52)
            }
        }
    }
}

#Preview {
    OnboardingView(onDone: {})
}
