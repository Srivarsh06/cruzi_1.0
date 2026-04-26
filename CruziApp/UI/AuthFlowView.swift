// MARK: - AuthFlowView.swift
// Sign-in shell (mockup2 layout, Cruzi branding).

import SwiftUI

struct AuthFlowView: View {
    @ObservedObject var authVM: AuthViewModel
    @State private var showEmailForm = false
    @State private var email = ""
    @State private var password = ""
    @State private var errorMsg: String?
    @State private var appear = false

    var body: some View {
        ZStack {
            CruziTheme.background.ignoresSafeArea()
            RadialGradient(
                colors: [CruziTheme.neonGreen.opacity(0.15), .clear],
                center: .top,
                startRadius: 0,
                endRadius: 400
            )
            .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    VStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .fill(CruziTheme.neonGreen)
                                .frame(width: 72, height: 72)
                            CruziNeonSideCarView(width: 58, height: 39, showGlow: false, accent: .black)
                        }
                        Text("CRUZI")
                            .font(.system(size: 34, weight: .black, design: .monospaced))
                            .foregroundColor(CruziTheme.textPrimary)
                            .tracking(1.3)
                            .shadow(color: CruziTheme.neonGreen.opacity(0.28), radius: 7, x: 0, y: 0)
                            .shadow(color: CruziTheme.neonGreen.opacity(0.14), radius: 14, x: 0, y: 0)
                        Text("Share rides. Save money.")
                            .font(.system(size: 15))
                            .foregroundColor(CruziTheme.textSecondary)
                    }
                    .padding(.top, 80)
                    .padding(.bottom, 40)
                    .opacity(appear ? 1 : 0)
                    .offset(y: appear ? 0 : 20)
                    .animation(.easeOut(duration: 0.5), value: appear)

                    VStack(spacing: 14) {
                        if !showEmailForm {
                            Text("Sign in")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(CruziTheme.textSecondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            RoleToggleView(selected: $authVM.role)
                            Button {
                                withAnimation(.spring(response: 0.4)) { showEmailForm = true }
                            } label: {
                                Text("Sign in with University Email")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(CruziTheme.textPrimary)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 56)
                                    .background(CruziTheme.cardBackground)
                                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                                            .stroke(CruziTheme.border, lineWidth: 1)
                                    )
                            }

                            HStack {
                                Rectangle().fill(CruziTheme.border).frame(height: 1)
                                Text("new to Cruzi?")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(CruziTheme.textSecondary)
                                    .fixedSize()
                                Rectangle().fill(CruziTheme.border).frame(height: 1)
                            }
                            .padding(.top, 6)

                            HStack(spacing: 10) {
                                Button {
                                    authVM.continueAsNew(role: .driver)
                                } label: {
                                    Text("New Driver")
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(CruziTheme.textPrimary)
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 46)
                                        .background(CruziTheme.surface)
                                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                .stroke(CruziTheme.border, lineWidth: 1)
                                        )
                                }
                                .buttonStyle(GreenButtonStyle())

                                Button {
                                    authVM.continueAsNew(role: .rider)
                                } label: {
                                    Text("New Rider")
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(CruziTheme.textPrimary)
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 46)
                                        .background(CruziTheme.surface)
                                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                .stroke(CruziTheme.border, lineWidth: 1)
                                        )
                                }
                                .buttonStyle(GreenButtonStyle())
                            }
                        } else {
                            VStack(spacing: 12) {
                                CRInputField(icon: "envelope", placeholder: "School Email (.edu)", text: $email)
                                CRInputField(icon: "lock", placeholder: "Password", text: $password, isSecure: true)
                                if let msg = errorMsg {
                                    HStack(spacing: 8) {
                                        Image(systemName: "exclamationmark.circle.fill")
                                            .foregroundColor(CruziTheme.danger)
                                            .font(.system(size: 13))
                                        Text(msg)
                                            .font(.system(size: 13, weight: .semibold))
                                            .foregroundColor(CruziTheme.danger)
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                }
                                CRButton(title: "Sign in with University Email") {
                                    if !email.lowercased().hasSuffix(".edu") {
                                        errorMsg = "Must use a .edu email"
                                    } else if password.count < 6 {
                                        errorMsg = "Password too short"
                                    } else {
                                        errorMsg = nil
                                        authVM.signInWithEmail(email: email, password: password)
                                    }
                                }
                                Button("Back to sign-in options") {
                                    withAnimation { showEmailForm = false }
                                }
                                .font(.system(size: 14))
                                .foregroundColor(CruziTheme.textSecondary)
                            }
                        }
                    }
                    .padding(24)
                    .background(CruziTheme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(CruziTheme.border, lineWidth: 1)
                    )
                    .padding(.horizontal, 20)
                    .opacity(appear ? 1 : 0)
                    .offset(y: appear ? 0 : 30)
                    .animation(.easeOut(duration: 0.5).delay(0.1), value: appear)

                    Text("Only .edu emails · Verified campus network · Student safety first")
                        .font(.system(size: 12))
                        .foregroundColor(CruziTheme.textSecondary.opacity(0.5))
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, 28)
                        .padding(.top, 24)
                        .padding(.bottom, 40)
                        .opacity(appear ? 1 : 0)
                        .animation(.easeOut(duration: 0.5).delay(0.35), value: appear)
                }
            }

            if authVM.isLoading {
                Color.black.opacity(0.45).ignoresSafeArea()
                VStack(spacing: 12) {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: CruziTheme.neonGreen))
                        .scaleEffect(1.3)
                    Text("Signing in...")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(CruziTheme.textSecondary)
                }
                .padding(28)
                .background(CruziTheme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
        }
        .onAppear { withAnimation { appear = true } }
    }
}

private struct SocialAuthButton: View {
    let icon: String
    let label: String
    var isGoogle: Bool = false
    let action: () -> Void

    private let markSize: CGFloat = 22

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Spacer(minLength: 0)
                Group {
                    if isGoogle {
                        Text("G")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(CruziTheme.textPrimary)
                    } else {
                        Image(systemName: icon)
                            .font(.system(size: 19, weight: .medium))
                            .foregroundColor(CruziTheme.textPrimary)
                    }
                }
                .frame(width: markSize, height: markSize)
                .multilineTextAlignment(.center)

                Text(label)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(CruziTheme.textPrimary)

                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(CruziTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(CruziTheme.border, lineWidth: 1)
            )
        }
        .buttonStyle(GreenButtonStyle())
    }
}

#Preview {
    AuthFlowView(authVM: AuthViewModel())
}
