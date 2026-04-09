// MARK: - OnboardingView.swift
// First-launch slides (mockup2-style flow, Cruzi copy).

import SwiftUI

struct OnboardingView: View {
    let onDone: () -> Void
    @State private var step = 0

    private let slides: [(String, String, String)] = [
        ("graduation.cap.fill", "Campus rides,\nreinvented.", "Safe, affordable rides exclusively for UIUC students."),
        ("lock.shield.fill", "Verified students\nonly.", "Every driver and rider is verified with a .edu email."),
        ("dollarsign.circle.fill", "Save more\ntogether.", "More passengers = cheaper rides for everyone."),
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
                    Image(systemName: slides[step].0)
                        .font(.system(size: 54))
                        .foregroundColor(CruziTheme.neonGreen)
                }
                .id(step)
                .transition(.scale.combined(with: .opacity))
                .padding(.bottom, 40)

                VStack(spacing: 14) {
                    Text(slides[step].1)
                        .font(.system(size: 34, weight: .black, design: .rounded))
                        .foregroundColor(CruziTheme.textPrimary)
                        .multilineTextAlignment(.center)
                    Text(slides[step].2)
                        .font(.system(size: 16, weight: .medium))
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
