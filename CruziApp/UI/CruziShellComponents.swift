// MARK: - CruziShellComponents.swift
// Shared controls for onboarding, auth, and mockup2-style profile shell.

import SwiftUI

// MARK: - Primary button
struct CRButton: View {
    let title: String
    var color: Color = CruziTheme.neonGreen
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.black)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(
                    LinearGradient(
                        colors: [CruziTheme.neonGreen, CruziTheme.darkGreen],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.white.opacity(0.16), lineWidth: 1)
                )
                .shadow(color: CruziTheme.neonGreen.opacity(0.22), radius: 10, x: 0, y: 6)
        }
        .buttonStyle(GreenButtonStyle())
    }
}

// MARK: - Input field
struct CRInputField: View {
    let icon: String
    let placeholder: String
    @Binding var text: String
    var isSecure: Bool = false
    @FocusState private var focused: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(focused ? CruziTheme.neonGreen : CruziTheme.textSecondary)
                .font(.system(size: 16))
                .frame(width: 20)
                .animation(.easeOut(duration: 0.2), value: focused)
            if isSecure {
                SecureField(placeholder, text: $text)
                    .focused($focused)
                    .foregroundColor(CruziTheme.textPrimary)
                    .tint(CruziTheme.neonGreen)
            } else {
                TextField(placeholder, text: $text)
                    .focused($focused)
                    .foregroundColor(CruziTheme.textPrimary)
                    .tint(CruziTheme.neonGreen)
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 52)
        .background(CruziTheme.surface.opacity(0.78))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(focused ? CruziTheme.neonGreen.opacity(0.5) : CruziTheme.border, lineWidth: 1)
                .animation(.easeOut(duration: 0.2), value: focused)
        )
        .shadow(color: focused ? CruziTheme.neonGreen.opacity(0.12) : .clear, radius: 8, y: 4)
    }
}

// MARK: - Rider / Driver toggle
struct RoleToggleView: View {
    @Binding var selected: UserRole

    var body: some View {
        HStack(spacing: 0) {
            ForEach(UserRole.allCases) { role in
                Button {
                    withAnimation(.spring(response: 0.3)) { selected = role }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: role == .rider ? "person.fill" : "car.fill")
                            .font(.system(size: 13))
                        Text(role.rawValue)
                            .font(.system(size: 14, weight: .bold))
                    }
                    .foregroundColor(selected == role ? .black : CruziTheme.textSecondary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 42)
                    .background(selected == role ? CruziTheme.neonGreen : Color.clear)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
            }
        }
        .padding(4)
        .background(CruziTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(CruziTheme.border, lineWidth: 1)
        )
    }
}

// MARK: - Sheet handle
struct SheetHandle: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 3)
            .fill(CruziTheme.border)
            .frame(width: 40, height: 4)
            .padding(.top, 12)
            .padding(.bottom, 18)
    }
}

// MARK: - Avatar (initials)
struct CruziAvatarView: View {
    let initials: String
    let size: CGFloat

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [CruziTheme.neonGreen, CruziTheme.darkGreen],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            Text(initials)
                .font(.system(size: size * 0.32, weight: .black))
                .foregroundColor(.black)
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Stat pill (profile)
struct DarkStatPill: View {
    let icon: String
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .foregroundColor(CruziTheme.neonGreen)
                .font(.system(size: 16))
            Text(value)
                .font(.system(size: 15, weight: .black))
                .foregroundColor(CruziTheme.textPrimary)
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(CruziTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(CruziTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(CruziTheme.border, lineWidth: 1)
        )
    }
}

// MARK: - Badge
struct CRBadge: View {
    let text: String
    enum BadgeStyle { case green, yellow, red, gray }
    let style: BadgeStyle

    private var fg: Color {
        switch style {
        case .green:  return CruziTheme.neonGreen
        case .yellow: return CruziTheme.warningYellow
        case .red:    return CruziTheme.danger
        case .gray:   return CruziTheme.textSecondary
        }
    }
    private var bg: Color {
        switch style {
        case .green:  return CruziTheme.accentSoft
        case .yellow: return CruziTheme.warningYellow.opacity(0.15)
        case .red:    return CruziTheme.danger.opacity(0.15)
        case .gray:   return CruziTheme.border
        }
    }

    var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .bold))
            .foregroundColor(fg)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(bg)
            .clipShape(Capsule())
    }
}

// MARK: - Preference row + toggle
struct PrefToggleRow: View {
    let icon: String
    let label: String
    @Binding var on: Bool

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 9)
                    .fill(CruziTheme.accentSoft)
                    .frame(width: 36, height: 36)
                Image(systemName: icon)
                    .foregroundColor(CruziTheme.neonGreen)
                    .font(.system(size: 14))
            }
            Text(label)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(CruziTheme.textPrimary)
            Spacer()
            Toggle("", isOn: $on.animation())
                .labelsHidden()
                .tint(CruziTheme.neonGreen)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}

struct ProfileRowLink: View {
    let icon: String
    let label: String
    let value: String

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 9)
                    .fill(CruziTheme.accentSoft)
                    .frame(width: 36, height: 36)
                Image(systemName: icon)
                    .foregroundColor(CruziTheme.neonGreen)
                    .font(.system(size: 13))
            }
            Text(label)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(CruziTheme.textPrimary)
            Spacer()
            if !value.isEmpty {
                Text(value)
                    .font(.system(size: 13))
                    .foregroundColor(CruziTheme.textSecondary)
            }
            Image(systemName: "chevron.right")
                .font(.system(size: 12))
                .foregroundColor(CruziTheme.border)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}

// MARK: - Top-rounded sheet background
extension View {
    func crTopSheetBackground(cornerRadius: CGFloat = 28) -> some View {
        self
            .background(CruziTheme.cardBackground.opacity(0.92))
            .clipShape(
                UnevenRoundedRectangle(
                    topLeadingRadius: cornerRadius,
                    bottomLeadingRadius: 0,
                    bottomTrailingRadius: 0,
                    topTrailingRadius: cornerRadius,
                    style: .continuous
                )
            )
            .overlay(
                UnevenRoundedRectangle(
                    topLeadingRadius: cornerRadius,
                    bottomLeadingRadius: 0,
                    bottomTrailingRadius: 0,
                    topTrailingRadius: cornerRadius,
                    style: .continuous
                )
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
            )
    }

    func crScreenBackground() -> some View {
        self.background(
            ZStack {
                CruziTheme.background.ignoresSafeArea()
                LinearGradient(
                    colors: [CruziTheme.neonGreen.opacity(0.08), .clear, CruziTheme.infoBlue.opacity(0.06)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
            }
        )
    }

    func crCardStyle(corner: CGFloat = 18) -> some View {
        self
            .background(CruziTheme.cardBackground.opacity(0.86))
            .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [Color.white.opacity(0.14), CruziTheme.border.opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(color: CruziTheme.shadow.opacity(0.55), radius: 14, x: 0, y: 8)
    }

    func crEntrance(delay: Double = 0) -> some View {
        modifier(CruziEntranceModifier(delay: delay))
    }
}

private struct CruziEntranceModifier: ViewModifier {
    let delay: Double
    @State private var visible = false

    func body(content: Content) -> some View {
        content
            .opacity(visible ? 1 : 0)
            .offset(y: visible ? 0 : 12)
            .scaleEffect(visible ? 1 : 0.985)
            .onAppear {
                withAnimation(.spring(response: 0.45, dampingFraction: 0.86).delay(delay)) {
                    visible = true
                }
            }
    }
}
