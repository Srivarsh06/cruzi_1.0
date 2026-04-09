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
                .foregroundColor(color == CruziTheme.neonGreen ? .black : CruziTheme.textPrimary)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(color)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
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
        .background(CruziTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(focused ? CruziTheme.neonGreen.opacity(0.5) : CruziTheme.border, lineWidth: 1)
                .animation(.easeOut(duration: 0.2), value: focused)
        )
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
            .background(CruziTheme.cardBackground)
            .clipShape(
                UnevenRoundedRectangle(
                    topLeadingRadius: cornerRadius,
                    bottomLeadingRadius: 0,
                    bottomTrailingRadius: 0,
                    topTrailingRadius: cornerRadius,
                    style: .continuous
                )
            )
    }
}
