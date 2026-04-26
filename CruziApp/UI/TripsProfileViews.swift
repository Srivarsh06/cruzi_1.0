// MARK: - TripsProfileViews.swift
// Upcoming trips page + Profile page for Cruzi

import SwiftUI

// MARK: - UPCOMING TRIPS VIEW
struct TripsView: View {
    @StateObject private var vm = TripsViewModel()
    @EnvironmentObject private var sessionVM: AppSessionViewModel

    var body: some View {
        NavigationStack {
            ZStack {
                CruziTheme.background.ignoresSafeArea()

                if sessionVM.userTrips.isEmpty {
                    EmptyTripsView()
                } else {
                    ScrollView {
                        VStack(spacing: 14) {
                            tripSection("Pending Trips", rides: rides(for: .pending))
                            tripSection("Upcoming Trips", rides: rides(for: .upcoming))
                            tripSection("Completed Trips", rides: rides(for: .completed))
                            tripSection("Canceled Trips", rides: rides(for: .cancelled) + rides(for: .declined))

                            Spacer(minLength: 100)
                        }
                        .padding(.top, 10)
                        .animation(.spring(response: 0.4, dampingFraction: 0.75), value: sessionVM.userTrips.count)
                    }
                }
            }
            .navigationTitle("My Trips")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.large)
            #endif
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }

    private func rides(for status: RideStatus) -> [Ride] {
        sessionVM.userTrips.filter { $0.status == status }
    }

    @ViewBuilder
    private func tripSection(_ title: String, rides: [Ride]) -> some View {
        if !rides.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                Text(title)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(CruziTheme.textSecondary)
                    .padding(.horizontal, 16)

                ForEach(rides) { ride in
                    TripCardWrapper(
                        ride: ride,
                        isExpanded: vm.expandedRideId == ride.id,
                        onTap: { vm.toggleExpand(ride.id) },
                        onCancel: {
                            withAnimation {
                                sessionVM.cancelRide(ride)
                            }
                        }
                    )
                    .crEntrance()
                    .padding(.horizontal, 16)
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
        }
    }
}

// MARK: - TRIP CARD WRAPPER (adds expand tap)
private struct TripCardWrapper: View {
    var ride: Ride
    var isExpanded: Bool
    var onTap: () -> Void
    var onCancel: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            DriverCardView(
                ride: ride,
                isExpanded: isExpanded,
                onTap: onTap,
                onCancel: onCancel,
                isUpcoming: true
            )

            // Expand hint
            HStack {
                Spacer()
                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(CruziTheme.textSecondary)
                    .padding(.trailing, 16)
                    .padding(.bottom, isExpanded ? 0 : 4)
            }
            .padding(.top, -8)
        }
    }
}

// MARK: - EMPTY TRIPS STATE
private struct EmptyTripsView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "calendar.badge.plus")
                .font(.system(size: 48))
                .foregroundColor(CruziTheme.neonGreen.opacity(0.5))
            Text("No upcoming trips")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(CruziTheme.textPrimary)
            Text("Search for a ride to get started.")
                .font(.system(size: 14))
                .foregroundColor(CruziTheme.textSecondary)
        }
    }
}

// MARK: - PROFILE VIEW (mockup2-style shell + Cruzi disputes)
struct ProfileView: View {
    @StateObject private var vm = ProfileViewModel()
    @ObservedObject var authVM: AuthViewModel
    @EnvironmentObject private var sessionVM: AppSessionViewModel

    @State private var notifs = true
    @State private var rideAlerts = true
    @State private var shareLocation = true
    @State private var showContactUs = false
    @State private var contactSubject = ""
    @State private var contactMessage = ""
    @State private var contactSent = false
    @State private var showEmergencyContact = false
    @State private var showPaymentMethods = false
    @State private var showEditProfile = false

    private var initials: String {
        let parts = displayName.split(separator: " ")
        let a = parts.first?.first.map(String.init) ?? "U"
        let b = parts.dropFirst().first?.first.map(String.init) ?? ""
        return (a + b).uppercased()
    }

    private var memberLabel: String {
        let years = Calendar.current.dateComponents([.year], from: vm.user.memberSince, to: Date()).year ?? 0
        return years < 1 ? "New" : "\(years)yr"
    }

    private var displayName: String {
        sessionVM.isRiderProfileComplete ? sessionVM.riderProfile.name : vm.user.name
    }

    private var displayEmail: String {
        sessionVM.isRiderProfileComplete ? sessionVM.riderProfile.email : vm.user.email
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    profileHero
                    statsRow
                    safetyCard
                    preferencesBlock
                    supportBlock
                    disputesBlock
                    appFooter
                    logoutButton
                }
                .padding(.bottom, 40)
            }
            .crScreenBackground()
            .navigationTitle("Profile")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.large)
            #endif
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .sheet(isPresented: $showEmergencyContact) {
            EmergencyContactEditorView()
                .environmentObject(sessionVM)
        }
        .sheet(isPresented: $showPaymentMethods) {
            PaymentMethodsView()
        }
        .sheet(isPresented: $showEditProfile) {
            RiderEditProfileView()
                .environmentObject(sessionVM)
        }
    }

    private var profileHero: some View {
        VStack(spacing: 12) {
            ZStack(alignment: .bottomTrailing) {
                CruziAvatarView(initials: initials, size: 90)
                    .overlay(
                        Circle()
                            .stroke(
                                LinearGradient(
                                    colors: [CruziTheme.neonGreen, CruziTheme.darkGreen],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 3
                            )
                    )
                Button { showEditProfile = true } label: {
                    Image(systemName: "pencil")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.black)
                        .frame(width: 28, height: 28)
                        .background(CruziTheme.neonGreen)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(CruziTheme.background, lineWidth: 2))
                }
                .buttonStyle(.plain)
            }

            VStack(spacing: 6) {
                Text(displayName)
                    .font(.system(size: 22, weight: .black))
                    .foregroundColor(CruziTheme.textPrimary)
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundColor(CruziTheme.neonGreen)
                        .font(.system(size: 12))
                    Text("Verified · Student account")
                        .font(.system(size: 13))
                        .foregroundColor(CruziTheme.textSecondary)
                }
                Text(displayEmail)
                    .font(.system(size: 12))
                    .foregroundColor(CruziTheme.textSecondary)
            }
        }
        .padding(.top, 56)
    }

    private var statsRow: some View {
        HStack(spacing: 10) {
            DarkStatPill(icon: "car.fill", value: "\(vm.user.tripsCompleted)", label: "Rides")
            DarkStatPill(icon: "star.fill", value: String(format: "%.1f", vm.user.rating), label: "Rating")
            DarkStatPill(icon: "calendar", value: memberLabel, label: "Member")
        }
        .padding(.horizontal, 16)
    }

    private var safetyCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Image(systemName: "shield.fill")
                    .foregroundColor(CruziTheme.danger)
                    .font(.system(size: 14))
                Text("SAFETY")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(CruziTheme.danger)
            }
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Emergency Contact")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(CruziTheme.textPrimary)
                    Text("On file for active rides")
                        .font(.system(size: 12))
                        .foregroundColor(CruziTheme.textSecondary)
                }
                Spacer()
                Button { showEmergencyContact = true } label: {
                    Image(systemName: "phone.fill")
                        .foregroundColor(CruziTheme.danger)
                        .frame(width: 40, height: 40)
                        .background(CruziTheme.danger.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(.plain)
            }
            Divider().background(CruziTheme.border)
            Toggle(isOn: $shareLocation) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Share Live Location")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(CruziTheme.textPrimary)
                    Text("Shared with emergency contact during rides")
                        .font(.system(size: 12))
                        .foregroundColor(CruziTheme.textSecondary)
                }
            }
            .tint(CruziTheme.neonGreen)
        }
        .padding(16)
        .background(CruziTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(CruziTheme.danger.opacity(0.2), lineWidth: 1)
        )
        .padding(.horizontal, 16)
    }

    private var preferencesBlock: some View {
        VStack(spacing: 0) {
            darkSectionHeader("PREFERENCES")
            VStack(spacing: 0) {
                PrefToggleRow(icon: "bell.fill", label: "Push Notifications", on: $notifs)
                Divider().background(CruziTheme.border).padding(.leading, 56)
                PrefToggleRow(icon: "car.fill", label: "Ride Alerts", on: $rideAlerts)
                Divider().background(CruziTheme.border).padding(.leading, 56)
                Button {
                    showPaymentMethods = true
                } label: {
                    ProfileRowLink(icon: "creditcard.fill", label: "Payment Methods", value: "**** 4242")
                }
                .buttonStyle(.plain)
            }
            .background(CruziTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(CruziTheme.border, lineWidth: 1)
            )
        }
        .padding(.horizontal, 16)
    }

    private var supportBlock: some View {
        VStack(spacing: 0) {
            darkSectionHeader("SUPPORT")
            VStack(spacing: 0) {
                Button {
                    withAnimation { showContactUs.toggle() }
                } label: {
                    HStack(spacing: 14) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 9)
                                .fill(CruziTheme.accentSoft)
                                .frame(width: 36, height: 36)
                            Image(systemName: "envelope.fill")
                                .foregroundColor(CruziTheme.neonGreen)
                                .font(.system(size: 13))
                        }
                        Text("Contact Us")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(CruziTheme.textPrimary)
                        Spacer()
                        Image(systemName: showContactUs ? "chevron.up" : "chevron.right")
                            .font(.system(size: 13))
                            .foregroundColor(CruziTheme.textSecondary)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                }
                .buttonStyle(.plain)

                if showContactUs {
                    VStack(spacing: 12) {
                        Divider().background(CruziTheme.border)
                        if contactSent {
                            HStack(spacing: 10) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(CruziTheme.neonGreen)
                                Text("Message sent! We'll respond within 24 hours.")
                                    .font(.system(size: 13))
                                    .foregroundColor(CruziTheme.neonGreen)
                            }
                            .padding(.horizontal, 16)
                            .padding(.bottom, 12)
                        } else {
                            VStack(spacing: 10) {
                                TextField("Subject", text: $contactSubject)
                                    .font(.system(size: 14))
                                    .foregroundColor(CruziTheme.textPrimary)
                                    .padding(12)
                                    .background(CruziTheme.surface)
                                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                            .stroke(CruziTheme.border, lineWidth: 1)
                                    )
                                TextField("How can we help?", text: $contactMessage, axis: .vertical)
                                    .font(.system(size: 14))
                                    .foregroundColor(CruziTheme.textPrimary)
                                    .lineLimit(4...6)
                                    .padding(12)
                                    .background(CruziTheme.surface)
                                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                            .stroke(CruziTheme.border, lineWidth: 1)
                                    )
                                Button {
                                    withAnimation { contactSent = true }
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                                        withAnimation {
                                            contactSent = false
                                            showContactUs = false
                                            contactSubject = ""
                                            contactMessage = ""
                                        }
                                    }
                                } label: {
                                    Text("Send Message")
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(.black)
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 44)
                                        .background(CruziTheme.neonGreen)
                                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                }
                                .buttonStyle(GreenButtonStyle())
                            }
                            .padding(.horizontal, 16)
                            .padding(.bottom, 12)
                        }
                    }
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }

                Divider().background(CruziTheme.border).padding(.leading, 56)
                ProfileRowLink(icon: "questionmark.circle.fill", label: "FAQ & Help Center", value: "")
                Divider().background(CruziTheme.border).padding(.leading, 56)
                ProfileRowLink(icon: "doc.text.fill", label: "Terms & Privacy", value: "")
            }
            .background(CruziTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(CruziTheme.border, lineWidth: 1)
            )
        }
        .padding(.horizontal, 16)
    }

    private var disputesBlock: some View {
        Group {
            if !vm.disputes.isEmpty {
                VStack(spacing: 0) {
                    darkSectionHeader("DISPUTES")
                    VStack(spacing: 0) {
                        ForEach(vm.disputes) { dispute in
                            DisputeRowView(dispute: dispute)
                            if dispute.id != vm.disputes.last?.id {
                                Divider().background(CruziTheme.border).padding(.leading, 56)
                            }
                        }
                    }
                    .background(CruziTheme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .stroke(CruziTheme.border, lineWidth: 1)
                    )
                }
                .padding(.horizontal, 16)
            }
        }
    }

    private var appFooter: some View {
        VStack(spacing: 6) {
            Text("Cruzi")
                .font(.system(size: 14, weight: .black))
                .foregroundColor(CruziTheme.textPrimary)
            Text("Version 1.0 · Campus rides")
                .font(.system(size: 12))
                .foregroundColor(CruziTheme.textSecondary)
        }
        .padding(.vertical, 8)
    }

    private var logoutButton: some View {
        Button(action: { authVM.signOut() }) {
            HStack(spacing: 8) {
                Image(systemName: "rectangle.portrait.and.arrow.right")
                Text("Log Out")
            }
            .font(.system(size: 15, weight: .bold))
            .foregroundColor(CruziTheme.danger)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(CruziTheme.danger.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(CruziTheme.danger.opacity(0.25), lineWidth: 1)
            )
        }
        .padding(.horizontal, 16)
    }

    private func darkSectionHeader(_ title: String) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(CruziTheme.textSecondary)
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 10)
    }
}

private struct RiderEditProfileView: View {
    @EnvironmentObject private var sessionVM: AppSessionViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var email = ""
    @State private var phone = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                CRInputField(icon: "person.fill", placeholder: "Name", text: $name)
                CRInputField(icon: "envelope.fill", placeholder: ".edu email", text: $email)
                CRInputField(icon: "phone.fill", placeholder: "Phone number", text: $phone)
                CRButton(title: "Save") {
                    sessionVM.riderProfile.name = name
                    sessionVM.riderProfile.email = email
                    sessionVM.riderProfile.phoneNumber = phone
                    dismiss()
                }
            }
            .padding(16)
            .crScreenBackground()
            .navigationTitle("Edit Profile")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
            .onAppear {
                name = sessionVM.riderProfile.name
                email = sessionVM.riderProfile.email
                phone = sessionVM.riderProfile.phoneNumber
            }
        }
    }
}

private struct PaymentMethodsView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 14) {
                Text("Payment Methods")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(CruziTheme.textPrimary)
                Text("Visa •••• 4242")
                    .font(.system(size: 14))
                    .foregroundColor(CruziTheme.textSecondary)
                CRButton(title: "Add Payment Method") {}
            }
            .padding(20)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .crScreenBackground()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }
}

private struct EmergencyContactEditorView: View {
    @EnvironmentObject private var sessionVM: AppSessionViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var phone = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                CRInputField(icon: "person.fill", placeholder: "Emergency contact name", text: $name)
                CRInputField(icon: "phone.fill", placeholder: "Emergency contact phone", text: $phone)
                CRButton(title: "Save Contact") {
                    sessionVM.emergencyContactName = name
                    sessionVM.emergencyContactPhone = phone
                    dismiss()
                }
            }
            .padding(16)
            .crScreenBackground()
            .navigationTitle("Emergency Contact")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
            .onAppear {
                name = sessionVM.emergencyContactName
                phone = sessionVM.emergencyContactPhone
            }
        }
    }
}

// MARK: - DISPUTE ROW
private struct DisputeRowView: View {
    var dispute: Dispute

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.orange.opacity(0.15))
                    .frame(width: 34, height: 34)
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 14))
                    .foregroundColor(.orange)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(dispute.title)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(CruziTheme.textPrimary)
                    .lineLimit(1)
                Text(dispute.description)
                    .font(.system(size: 12))
                    .foregroundColor(CruziTheme.textSecondary)
                    .lineLimit(1)
            }
            Spacer()
            Text(dispute.status.rawValue)
                .font(.system(size: 11, weight: .semibold))
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(statusColor.opacity(0.15))
                .foregroundColor(statusColor)
                .clipShape(Capsule())
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private var statusColor: Color {
        switch dispute.status {
        case .open:     return CruziTheme.danger
        case .resolved: return CruziTheme.neonGreen
        case .pending:  return CruziTheme.warningYellow
        }
    }
}

// MARK: - CONTACT US SHEET
struct ContactUsView: View {
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                // Icon
                ZStack {
                    Circle()
                        .fill(CruziTheme.neonGreen.opacity(0.12))
                        .frame(width: 80, height: 80)
                    Image(systemName: "headphones")
                        .font(.system(size: 36))
                        .foregroundColor(CruziTheme.neonGreen)
                }
                .padding(.top, 20)

                Text("We're here to help")
                    .font(.system(size: 22, weight: .black))
                Text("Reach out to Cruzi support through\nany of the channels below.")
                    .font(.system(size: 14))
                    .foregroundColor(CruziTheme.textSecondary)
                    .multilineTextAlignment(.center)

                VStack(spacing: 12) {
                    ContactOptionButton(icon: "envelope.fill", label: "Email Support", subtitle: "support@cruzi.app", color: .blue)
                    ContactOptionButton(icon: "phone.fill", label: "Call Us", subtitle: "1-800-CRUZI-01", color: CruziTheme.neonGreen)
                    ContactOptionButton(icon: "bubble.left.and.bubble.right.fill", label: "Live Chat", subtitle: "Available 8am–10pm", color: .purple)
                }
                .padding(.horizontal, 20)

                Spacer()
            }
            .navigationTitle("Contact Us")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                        .foregroundColor(CruziTheme.neonGreen)
                }
            }
        }
    }
}

private struct ContactOptionButton: View {
    var icon: String
    var label: String
    var subtitle: String
    var color: Color

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle().fill(color.opacity(0.15)).frame(width: 44, height: 44)
                Image(systemName: icon).font(.system(size: 18)).foregroundColor(color)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(label).font(.system(size: 15, weight: .semibold))
                Text(subtitle).font(.system(size: 12)).foregroundColor(CruziTheme.textSecondary)
            }
            Spacer()
            Image(systemName: "chevron.right").font(.system(size: 13)).foregroundColor(CruziTheme.textSecondary)
        }
        .padding(14)
        .background(CruziTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

// MARK: - Previews
#Preview("Trips") {
    TripsView()
        .environmentObject(AppSessionViewModel())
}

#Preview("Profile") {
    ProfileView(authVM: AuthViewModel())
        .environmentObject(AppSessionViewModel())
}
