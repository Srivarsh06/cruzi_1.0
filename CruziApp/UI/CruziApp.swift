// MARK: - CruziApp.swift
// Onboarding → Auth → main tabs (mockup2-style shell, Cruzi data layer).

import SwiftUI

// MARK: - ROOT VIEW
struct RootView: View {
    @EnvironmentObject var authVM: AuthViewModel

    /// Always show onboarding on each fresh app launch.
    @State private var hasCompletedOnboardingThisLaunch = false

    private var shouldShowOnboarding: Bool {
        !hasCompletedOnboardingThisLaunch
    }

    /// Single driver for conditional transitions (onboarding → auth → main).
    private var rootPhase: Int {
        if shouldShowOnboarding { return 0 }
        if !authVM.isAuthenticated { return 1 }
        return 2
    }

    var body: some View {
        ZStack {
            CruziTheme.background.ignoresSafeArea()

            ZStack {
                if shouldShowOnboarding {
                    OnboardingView {
                        withAnimation(.easeInOut(duration: 0.45)) {
                            hasCompletedOnboardingThisLaunch = true
                        }
                    }
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .scale(scale: 0.98)),
                        removal: .opacity.combined(with: .move(edge: .leading))
                    ))
                } else if !authVM.isAuthenticated {
                    AuthFlowView(authVM: authVM)
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .opacity.combined(with: .move(edge: .leading))
                        ))
                } else {
                    MainTabView()
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .opacity
                        ))
                }
            }
            .animation(.easeInOut(duration: 0.45), value: rootPhase)
        }
    }
}

// MARK: - MAIN TAB VIEW
struct MainTabView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @StateObject private var sessionVM = AppSessionViewModel()
    @StateObject private var messagesVM = MessagesViewModel()
    @State private var selectedTab = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            CruziTheme.background.ignoresSafeArea()

            Group {
                if authVM.role == .driver {
                    if sessionVM.isDriverApproved {
                        DriverMainTabView()
                    } else if sessionVM.hasSubmittedDriverApplication {
                        DriverApplicationPendingView()
                    } else {
                        DriverApplicationView()
                    }
                } else {
                    switch selectedTab {
                    case 0:
                        BookingView(onProfile: { selectedTab = 3 })
                    case 1:
                        MessagesView()
                            .environmentObject(messagesVM)
                    case 2:
                        TripsView()
                    case 3:
                        ProfileView(authVM: authVM)
                    default:
                        BookingView(onProfile: { selectedTab = 3 })
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.bottom, authVM.role == .driver ? 0 : 76)

            if authVM.role == .rider {
                CruziTabBarView(
                    selectedTab: $selectedTab,
                    unreadMessages: messagesVM.totalUnread
                )
                .frame(height: 76)
            }
        }
        .ignoresSafeArea(edges: .bottom)
        .environmentObject(sessionVM)
        .onAppear {
            configureSessionForSignedInUser()
        }
        .onChange(of: authVM.role) { _, _ in
            configureSessionForSignedInUser()
        }
    }

    private func configureSessionForSignedInUser() {
        if authVM.role == .rider {
            sessionVM.isRiderProfileComplete = !authVM.didSignInAsNewAccount
        } else {
            if authVM.didSignInAsNewAccount {
                sessionVM.isDriverApproved = false
                sessionVM.hasSubmittedDriverApplication = false
            } else {
                sessionVM.isDriverApproved = true
                sessionVM.hasSubmittedDriverApplication = true
                if sessionVM.driverApplication.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    sessionVM.driverApplication.name = authVM.currentUser.name
                }
                if sessionVM.driverApplication.email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    sessionVM.driverApplication.email = authVM.currentUser.email
                }
                if sessionVM.driverApplication.phoneNumber.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    sessionVM.driverApplication.phoneNumber = authVM.currentUser.phoneNumber
                }
            }
        }
    }
}

// MARK: - TAB BAR (mockup2-style)
private struct CruziTabBarView: View {
    @Binding var selectedTab: Int
    var unreadMessages: Int

    private let labels = ["Booking", "Messages", "Trips", "Profile"]

    var body: some View {
        HStack(spacing: 0) {
            tabButton(index: 0, sfIcon: nil, label: labels[0])
            tabButton(index: 1, sfIcon: "bubble.left.fill", label: labels[1], badge: unreadMessages > 0 ? unreadMessages : nil)
            tabButton(index: 2, sfIcon: "calendar", label: labels[2])
            tabButton(index: 3, sfIcon: "person.circle.fill", label: labels[3])
        }
        .background(
            CruziTheme.cardBackground
                .overlay(
                    Rectangle()
                        .fill(CruziTheme.border)
                        .frame(height: 1),
                    alignment: .top
                )
                .overlay(
                    LinearGradient(
                        colors: [Color.white.opacity(0.08), .clear],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
        )
    }

    @ViewBuilder
    private func tabButton(index: Int, sfIcon: String?, label: String, badge: Int? = nil) -> some View {
        let active = selectedTab == index
        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
                selectedTab = index
            }
        } label: {
            ZStack(alignment: .topTrailing) {
                VStack(spacing: 4) {
                    if index == 0 {
                        CruziNeonSideCarView(
                            width: active ? 36 : 32,
                            height: active ? 24 : 21,
                            showGlow: false,
                            accent: active ? CruziTheme.neonGreen : CruziTheme.textSecondary
                        )
                        .scaleEffect(active ? 1.06 : 1.0)
                    } else if let sfIcon {
                        Image(systemName: sfIcon)
                            .font(.system(size: active ? 22 : 20))
                            .foregroundColor(active ? CruziTheme.neonGreen : CruziTheme.textSecondary)
                    }
                    Text(label)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(active ? CruziTheme.neonGreen : CruziTheme.textSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)

                if let b = badge, b > 0 {
                    Text("\(b)")
                        .font(.system(size: 9, weight: .black))
                        .foregroundColor(.white)
                        .frame(minWidth: 16, minHeight: 16)
                        .background(CruziTheme.danger)
                        .clipShape(Circle())
                        .offset(x: 10, y: -2)
                }
            }
        }
        .buttonStyle(.plain)
    }
}

#Preview("Root") {
    RootView()
        .environmentObject(AuthViewModel())
}

#Preview("Tabs") {
    MainTabView()
        .environmentObject(AuthViewModel())
}
