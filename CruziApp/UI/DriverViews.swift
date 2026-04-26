import SwiftUI

struct DriverApplicationView: View {
    @EnvironmentObject private var sessionVM: AppSessionViewModel
    @EnvironmentObject private var authVM: AuthViewModel
    @State private var step = 0
    @State private var isSubmitted = false
    @State private var isAnimatingStep = false
    @State private var slideOffset: CGFloat = 0

    // Step 0 — Personal
    @State private var name = ""
    @State private var email = ""
    @State private var phone = ""
    @State private var city = ""
    @State private var profilePhotoUploaded = false

    // Step 1 — Vehicle
    @State private var make = ""
    @State private var model = ""
    @State private var year = ""
    @State private var color = ""
    @State private var plate = ""
    @State private var hasValidLicense: Bool? = nil
    @State private var hasVehicleAccess: Bool? = nil

    // Step 2 — Documents
    @State private var licenseUploaded = false
    @State private var insuranceUploaded = false

    // Step 3 — Consent
    @State private var bgCheck = false
    @State private var termsAccepted = false
    @State private var payoutAccepted = false

    @State private var validationMessage: String? = nil

    var body: some View {
        if isSubmitted {
            submittedView
        } else {
            applicationFlow
        }
    }

    private var applicationFlow: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    header
                    stepIndicator

                    ZStack {
                        currentStepCard
                            .offset(x: slideOffset)
                            .opacity(isAnimatingStep ? 0.75 : 1)
                    }

                    if let validationMessage {
                        Text(validationMessage)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(CruziTheme.warningYellow)
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(CruziTheme.warningYellow.opacity(0.12))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    actionButton
                }
                .padding(20)
            }
            .crScreenBackground()
            .navigationTitle("Driver")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
        }
    }

    private var submittedView: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 56))
                .foregroundColor(CruziTheme.neonGreen)
            Text("Application Submitted!")
                .font(.system(size: 30, weight: .black))
                .foregroundColor(CruziTheme.textPrimary)
            Text("Your application has been submitted. You’ll receive an email from us with a decision soon.")
                .font(.system(size: 14))
                .foregroundColor(CruziTheme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .crScreenBackground()
        .onAppear {
            sessionVM.submitDriverApplication()
        }
    }

    private var header: some View {
        HStack {
            Button {
                if step == 0 {
                    authVM.signOut()
                } else {
                    goBack()
                }
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(CruziTheme.textPrimary)
                    .frame(width: 32, height: 32)
                    .background(CruziTheme.surface)
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            Spacer()
            Text("Driver")
                .font(.system(size: 24, weight: .black))
                .foregroundColor(CruziTheme.textPrimary)
            Spacer()
            Color.clear.frame(width: 32, height: 32)
        }
    }

    private var stepIndicator: some View {
        VStack(spacing: 8) {
            DriverStepIndicator(current: step, total: stepTitles.count)
            Text(stepTitles[step])
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(CruziTheme.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .center)
    }

    @ViewBuilder
    private var currentStepCard: some View {
        switch step {
        case 0:
            driverCard {
                Text("Your Info")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(CruziTheme.textPrimary)

                uploadSlot(label: "Profile Photo", hint: "Clear face photo required", uploaded: profilePhotoUploaded) {
                    profilePhotoUploaded = true
                }

                CRInputField(icon: "person.fill", placeholder: "Name", text: $name)
                CRInputField(icon: "envelope.fill", placeholder: "Email", text: $email)
                CRInputField(icon: "phone.fill", placeholder: "Phone Number", text: $phone)
                CRInputField(icon: "building.2.fill", placeholder: "City / Campus", text: $city)
            }
        case 1:
            driverCard {
                Text("Vehicle Details")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(CruziTheme.textPrimary)

                requiredCheckRow(
                    title: "I have a valid driver's license",
                    isOn: Binding(
                        get: { hasValidLicense == true },
                        set: { hasValidLicense = $0 }
                    )
                )
                requiredCheckRow(
                    title: "I have access to a vehicle",
                    isOn: Binding(
                        get: { hasVehicleAccess == true },
                        set: { hasVehicleAccess = $0 }
                    )
                )
                CRInputField(icon: "car.fill", placeholder: "Make", text: $make)
                CRInputField(icon: "car.side.fill", placeholder: "Model", text: $model)
                CRInputField(icon: "calendar", placeholder: "Year (2005 or newer)", text: $year)
                CRInputField(icon: "paintpalette.fill", placeholder: "Color", text: $color)
                CRInputField(icon: "number", placeholder: "License Plate", text: $plate)
            }
        case 2:
            driverCard {
                Text("Upload Documents")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(CruziTheme.textPrimary)

                Text("All documents are encrypted and stored securely. They're only used for driver verification.")
                    .font(.system(size: 13))
                    .foregroundColor(CruziTheme.textSecondary)

                uploadSlot(label: "Driver's License", hint: "Front and back · JPG or PDF", uploaded: licenseUploaded) {
                    licenseUploaded = true
                }
                uploadSlot(label: "Proof of Insurance", hint: "Current policy · JPG or PDF", uploaded: insuranceUploaded) {
                    insuranceUploaded = true
                }
            }
        default:
            driverCard {
                Text("Agreements")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(CruziTheme.textPrimary)

                consentCheckbox(
                    text: "I consent to a background check being run on my name and SSN.",
                    isOn: $bgCheck
                )
                consentCheckbox(
                    text: "I agree to Cruzi's Driver Terms of Service and Community Guidelines.",
                    isOn: $termsAccepted
                )
                consentCheckbox(
                    text: "I understand that payouts are made via Zelle or ACH bank transfer within 7 business days of trip completion.",
                    isOn: $payoutAccepted
                )

            }
        }
    }

    private var actionButton: some View {
        CRButton(
            title: step < stepTitles.count - 1 ? "Continue → \(stepTitles[step + 1])" : "Submit Application"
        ) {
            validationMessage = nil
            guard validateStep() else { return }
            if step < stepTitles.count - 1 {
                goNext()
            } else {
                sessionVM.driverApplication = DriverApplication(
                    name: name,
                    email: email,
                    phoneNumber: phone,
                    hasValidLicense: hasValidLicense,
                    hasVehicleAccess: hasVehicleAccess,
                    vehicleModel: "\(make) \(model)".trimmingCharacters(in: .whitespaces),
                    vehicleColor: color,
                    motivation: "City/Campus: \(city)\nVehicle Year: \(year)\nPlate: \(plate)"
                )
                isSubmitted = true
            }
        }
    }

    private let stepTitles = ["Personal", "Vehicle", "Documents", "Consent"]

    private func goNext() {
        animateStepChange(to: step + 1, direction: 1)
    }

    private func goBack() {
        animateStepChange(to: step - 1, direction: -1)
    }

    private func animateStepChange(to newStep: Int, direction: Int) {
        guard !isAnimatingStep else { return }
        isAnimatingStep = true
        withAnimation(.easeInOut(duration: 0.18)) {
            slideOffset = CGFloat(-direction) * 220
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
            step = newStep
            slideOffset = CGFloat(direction) * 220
            withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                slideOffset = 0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) {
                isAnimatingStep = false
            }
        }
    }

    private func validateStep() -> Bool {
        switch step {
        case 0:
            guard !name.isEmpty, !email.isEmpty, !phone.isEmpty, !city.isEmpty else {
                validationMessage = "Missing info: please fill in name, email, phone, and city/campus."
                return false
            }
            guard email.lowercased().hasSuffix(".edu") else {
                validationMessage = "Please use a valid .edu email."
                return false
            }
            guard isValidPhone(phone) else {
                validationMessage = "Please enter a valid phone number."
                return false
            }
        case 1:
            guard !make.isEmpty, !model.isEmpty, !year.isEmpty, !color.isEmpty, !plate.isEmpty else {
                validationMessage = "Missing info: please fill in all vehicle details."
                return false
            }
            guard hasValidLicense == true, hasVehicleAccess == true else {
                validationMessage = "Please confirm license and vehicle access to continue."
                return false
            }
            guard let vehicleYear = Int(year), vehicleYear >= 2005 else {
                validationMessage = "Vehicle year must be 2005 or newer."
                return false
            }
        case 2:
            guard licenseUploaded, insuranceUploaded else {
                validationMessage = "Documents needed: upload both your license and insurance."
                return false
            }
        default:
            guard bgCheck, termsAccepted, payoutAccepted else {
                validationMessage = "Consent required: agree to all terms to proceed."
                return false
            }
        }
        return true
    }

    private func driverCard<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            content()
        }
        .padding(16)
        .background(CruziTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(CruziTheme.border, lineWidth: 1)
        )
    }

    private func yesNoQuestion(title: String, selection: Binding<Bool?>) -> some View {
        EmptyView()
    }

    private func requiredCheckRow(title: String, isOn: Binding<Bool>) -> some View {
        Button {
            withAnimation(.spring(response: 0.24, dampingFraction: 0.7)) {
                isOn.wrappedValue.toggle()
            }
        } label: {
            HStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(isOn.wrappedValue ? CruziTheme.neonGreen : CruziTheme.textSecondary, lineWidth: 2)
                        .frame(width: 22, height: 22)
                    if isOn.wrappedValue {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(CruziTheme.neonGreen)
                            .frame(width: 22, height: 22)
                        Image(systemName: "checkmark")
                            .font(.system(size: 11, weight: .black))
                            .foregroundColor(.black)
                    }
                }
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(CruziTheme.textPrimary)
                Spacer()
            }
        }
        .buttonStyle(.plain)
    }

    private func uploadSlot(label: String, hint: String, uploaded: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: uploaded ? "checkmark.circle.fill" : "paperclip")
                    .font(.system(size: 22))
                    .foregroundColor(uploaded ? CruziTheme.neonGreen : CruziTheme.textSecondary)
                VStack(alignment: .leading, spacing: 2) {
                    Text(label)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(uploaded ? CruziTheme.neonGreen : CruziTheme.textPrimary)
                    Text(uploaded ? "File uploaded" : hint)
                        .font(.system(size: 12))
                        .foregroundColor(CruziTheme.textSecondary)
                }
                Spacer()
                if !uploaded {
                    Text("+")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(CruziTheme.neonGreen)
                }
            }
            .padding(12)
            .background(CruziTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(uploaded ? CruziTheme.neonGreen : CruziTheme.border, style: StrokeStyle(lineWidth: 1.5, dash: uploaded ? [] : [5, 4]))
            )
        }
        .buttonStyle(.plain)
    }

    private func consentCheckbox(text: String, isOn: Binding<Bool>) -> some View {
        Button {
            withAnimation(.spring(response: 0.24, dampingFraction: 0.7)) {
                isOn.wrappedValue.toggle()
            }
        } label: {
            HStack(alignment: .top, spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(isOn.wrappedValue ? CruziTheme.neonGreen : CruziTheme.textSecondary, lineWidth: 2)
                        .frame(width: 22, height: 22)
                    if isOn.wrappedValue {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(CruziTheme.neonGreen)
                            .frame(width: 22, height: 22)
                        Text("✓")
                            .font(.system(size: 12, weight: .black))
                            .foregroundColor(.black)
                    }
                }
                Text(text)
                    .font(.system(size: 13))
                    .foregroundColor(CruziTheme.textPrimary)
                    .multilineTextAlignment(.leading)
                Spacer()
            }
        }
        .buttonStyle(.plain)
    }

    private func isValidPhone(_ text: String) -> Bool {
        let digits = text.filter(\.isNumber)
        return digits.count >= 10 && digits.count <= 15
    }
}

struct DriverApplicationPendingView: View {
    var body: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "clock.badge.checkmark.fill")
                .font(.system(size: 56))
                .foregroundColor(CruziTheme.neonGreen)
            Text("Application Under Review")
                .font(.system(size: 30, weight: .black))
                .foregroundColor(CruziTheme.textPrimary)
            Text("Thanks for applying. Your driver account is pending approval and we'll email you once it is reviewed.")
                .font(.system(size: 14))
                .foregroundColor(CruziTheme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .crScreenBackground()
    }
}

private struct DriverStepIndicator: View {
    let current: Int
    let total: Int

    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<total, id: \.self) { index in
                let done = index < current
                let active = index == current
                let color = (done || active) ? CruziTheme.neonGreen : CruziTheme.border

                HStack(spacing: 0) {
                    ZStack {
                        Circle()
                            .fill(color)
                            .frame(width: 24, height: 24)
                        if done {
                            Text("✓")
                                .font(.system(size: 11, weight: .black))
                                .foregroundColor(.black)
                        } else if active {
                            Circle()
                                .fill(CruziTheme.background)
                                .frame(width: 8, height: 8)
                        }
                    }
                    if index < total - 1 {
                        Rectangle()
                            .fill(color)
                            .frame(width: 32, height: 2)
                    }
                }
                .animation(.easeInOut(duration: 0.2), value: current)
            }
        }
    }
}

struct DriverMainTabView: View {
    @State private var selectedTab = 0
    @StateObject private var messagesVM = MessagesViewModel()

    var body: some View {
        VStack(spacing: 0) {
            Group {
                if selectedTab == 0 {
                    DriverCreateTripPage()
                } else if selectedTab == 1 {
                    DriverMatchesPage()
                } else if selectedTab == 2 {
                    DriverMessagesPage()
                        .environmentObject(messagesVM)
                } else {
                    DriverProfileView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            HStack {
                tabButton("New Trip", index: 0, icon: "plus.circle.fill")
                tabButton("Matches", index: 1, icon: "person.3.fill")
                tabButton("Messages", index: 2, icon: "bubble.left.and.bubble.right.fill")
                tabButton("Profile", index: 3, icon: "person.circle.fill")
            }
            .padding(.vertical, 10)
            .background(CruziTheme.cardBackground)
        }
        .crScreenBackground()
    }

    private func tabButton(_ title: String, index: Int, icon: String) -> some View {
        let active = selectedTab == index
        return Button {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) {
                selectedTab = index
            }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                Text(title)
                    .font(.system(size: 11, weight: .semibold))
            }
            .foregroundColor(active ? CruziTheme.neonGreen : CruziTheme.textSecondary)
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Driver Profile (mirrors rider ProfileView; includes past trips)
struct DriverProfileView: View {
    @EnvironmentObject private var sessionVM: AppSessionViewModel
    @EnvironmentObject private var authVM: AuthViewModel

    @State private var notifs = true
    @State private var rideAlerts = true
    @State private var shareLocation = true
    @State private var showContactUs = false
    @State private var contactSubject = ""
    @State private var contactMessage = ""
    @State private var contactSent = false
    @State private var showDriverEditProfile = false
    @State private var showDriverPaymentMethods = false

    private var displayName: String {
        let n = sessionVM.driverApplication.name.trimmingCharacters(in: .whitespaces)
        return n.isEmpty ? "Driver" : n
    }

    private var displayEmail: String {
        let e = sessionVM.driverApplication.email.trimmingCharacters(in: .whitespaces)
        return e.isEmpty ? "Add email in application" : e
    }

    private var initials: String {
        let parts = displayName.split(separator: " ")
        let a = parts.first?.first.map(String.init) ?? "D"
        let b = parts.dropFirst().first?.first.map(String.init) ?? ""
        return (a + b).uppercased()
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    profileHero
                    statsRow
                    pastTripsSection
                    safetyCard
                    preferencesBlock
                    supportBlock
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
        .sheet(isPresented: $showDriverEditProfile) {
            DriverEditProfileView()
                .environmentObject(sessionVM)
        }
        .sheet(isPresented: $showDriverPaymentMethods) {
            DriverPaymentMethodsView()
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
                Button { showDriverEditProfile = true } label: {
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
                    Text(sessionVM.isDriverApproved ? "Verified · Driver account" : "Driver account")
                        .font(.system(size: 13))
                        .foregroundColor(CruziTheme.textSecondary)
                }
                Text(displayEmail)
                    .font(.system(size: 12))
                    .foregroundColor(CruziTheme.textSecondary)
                if !sessionVM.driverApplication.phoneNumber.trimmingCharacters(in: .whitespaces).isEmpty {
                    Text(sessionVM.driverApplication.phoneNumber)
                        .font(.system(size: 12))
                        .foregroundColor(CruziTheme.textSecondary)
                }
            }
        }
        .padding(.top, 56)
    }

    private var statsRow: some View {
        HStack(spacing: 10) {
            DarkStatPill(icon: "clock.arrow.circlepath", value: "\(sessionVM.driverPastTrips.count)", label: "Past trips")
            DarkStatPill(icon: "star.fill", value: "4.9", label: "Rating")
            DarkStatPill(icon: "car.fill", value: "Driver", label: "Role")
        }
        .padding(.horizontal, 16)
    }

    private var pastTripsSection: some View {
        VStack(spacing: 0) {
            driverProfileSectionHeader("PAST TRIPS")
            if sessionVM.driverPastTrips.isEmpty {
                Text("No completed trips yet.")
                    .font(.system(size: 14))
                    .foregroundColor(CruziTheme.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .background(CruziTheme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .stroke(CruziTheme.border, lineWidth: 1)
                    )
            } else {
                VStack(spacing: 0) {
                    ForEach(sessionVM.driverPastTrips) { trip in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(trip.riderName)
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(CruziTheme.textPrimary)
                            Text("\(trip.startLocation) → \(trip.endLocation)")
                                .font(.system(size: 13))
                                .foregroundColor(CruziTheme.textSecondary)
                            Text(trip.departureDate.rideTimeString)
                                .font(.system(size: 12))
                                .foregroundColor(CruziTheme.textSecondary)
                            HStack {
                                Text("Passengers: \(trip.passengerCount)")
                                Spacer()
                                CRBadge(text: trip.payoutStatus, style: trip.payoutStatus == "Paid" ? .green : .yellow)
                            }
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(CruziTheme.textPrimary)
                        }
                        .padding(14)
                        if trip.id != sessionVM.driverPastTrips.last?.id {
                            Divider().background(CruziTheme.border).padding(.leading, 14)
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
                Button {} label: {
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
            driverProfileSectionHeader("PREFERENCES")
            VStack(spacing: 0) {
                PrefToggleRow(icon: "bell.fill", label: "Push Notifications", on: $notifs)
                Divider().background(CruziTheme.border).padding(.leading, 56)
                PrefToggleRow(icon: "car.fill", label: "Ride & match alerts", on: $rideAlerts)
                Divider().background(CruziTheme.border).padding(.leading, 56)
                Button {
                    showDriverPaymentMethods = true
                } label: {
                    ProfileRowLink(icon: "dollarsign.circle.fill", label: "Payout method (Zelle)", value: sessionVM.zelleContact.isEmpty ? "Set in Matches" : "Saved")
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
            driverProfileSectionHeader("SUPPORT")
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

    private var appFooter: some View {
        VStack(spacing: 6) {
            Text("Cruzi")
                .font(.system(size: 14, weight: .black))
                .foregroundColor(CruziTheme.textPrimary)
            Text("Version 1.0 · Driver")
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

    private func driverProfileSectionHeader(_ title: String) -> some View {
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

private struct DriverEditProfileView: View {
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
                    sessionVM.driverApplication.name = name
                    sessionVM.driverApplication.email = email
                    sessionVM.driverApplication.phoneNumber = phone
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
                name = sessionVM.driverApplication.name
                email = sessionVM.driverApplication.email
                phone = sessionVM.driverApplication.phoneNumber
            }
        }
    }
}

private struct DriverPaymentMethodsView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 14) {
                Text("Payout Methods")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(CruziTheme.textPrimary)
                Text("Zelle is currently active for driver payouts.")
                    .font(.system(size: 14))
                    .foregroundColor(CruziTheme.textSecondary)
                CRButton(title: "Update Payout Contact") {}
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

private struct DriverMessagesPage: View {
    @EnvironmentObject private var messagesVM: MessagesViewModel

    var body: some View {
        MessagesView()
            .environmentObject(messagesVM)
    }
}

private struct DriverCreateTripPage: View {
    @EnvironmentObject private var sessionVM: AppSessionViewModel
    @State private var startLocation = ""
    @State private var endLocation = ""
    @State private var departureDate = Date().addingTimeInterval(3600)
    @State private var seats = 2

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    CRInputField(icon: "location.circle.fill", placeholder: "Start location", text: $startLocation)
                    CRInputField(icon: "mappin.circle.fill", placeholder: "End location", text: $endLocation)
                    DatePicker("Date and time", selection: $departureDate, in: Date()..., displayedComponents: [.date, .hourAndMinute])
                        .tint(CruziTheme.neonGreen)
                        .padding(12)
                        .background(CruziTheme.cardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 12))

                    Stepper("Rider capacity: \(seats)", value: $seats, in: 1...7)
                        .foregroundColor(CruziTheme.textPrimary)
                        .padding(12)
                        .background(CruziTheme.cardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 12))

                    CRButton(title: "Post Trip") {
                        sessionVM.createDriverTrip(
                            start: startLocation,
                            end: endLocation,
                            departureDate: departureDate,
                            seats: seats
                        )
                        startLocation = ""
                        endLocation = ""
                        departureDate = Date().addingTimeInterval(3600)
                        seats = 2
                    }
                    .opacity(canSubmit ? 1 : 0.45)
                    .disabled(!canSubmit)
                }
                .padding(16)

                if !sessionVM.driverPostedTrips.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Posted Trips")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(CruziTheme.textSecondary)
                            .padding(.horizontal, 16)
                        ForEach(sessionVM.driverPostedTrips) { postedTrip in
                            VStack(alignment: .leading, spacing: 6) {
                                Text("\(postedTrip.startLocation) -> \(postedTrip.endLocation)")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(CruziTheme.textPrimary)
                                Text(postedTrip.departureDate.rideTimeString)
                                    .font(.system(size: 12))
                                    .foregroundColor(CruziTheme.textSecondary)
                                Text("Seats offered: \(postedTrip.riderCapacity)")
                                    .font(.system(size: 12))
                                    .foregroundColor(CruziTheme.textSecondary)
                            }
                            .padding(12)
                            .crCardStyle(corner: 12)
                            .padding(.horizontal, 16)
                        }
                    }
                    .padding(.bottom, 18)
                }
            }
            .crScreenBackground()
            .navigationTitle("Make New Trip")
        }
    }

    private var canSubmit: Bool {
        !startLocation.trimmingCharacters(in: .whitespaces).isEmpty &&
        !endLocation.trimmingCharacters(in: .whitespaces).isEmpty
    }
}

private struct DriverMatchesPage: View {
    @EnvironmentObject private var sessionVM: AppSessionViewModel
    @State private var showReportForm = false
    @State private var reportedUser = ""
    @State private var tripReference = ""
    @State private var selectedReason: ReportReason = .noShow
    @State private var reportDetails = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    if sessionVM.hasSubmittedDriverApplication {
                        Text("Your application has been submitted. You’ll receive an email from us with a decision soon.")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(CruziTheme.neonGreen)
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(CruziTheme.accentSoft)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    ForEach(sessionVM.matchedRiders) { match in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(match.riderName)
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(CruziTheme.textPrimary)
                            Text(match.riderEmail)
                                .font(.system(size: 13))
                                .foregroundColor(CruziTheme.textSecondary)
                            Text("Trip ref: \(match.tripReference)")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(CruziTheme.textSecondary)

                            HStack {
                                CRBadge(
                                    text: match.status.rawValue,
                                    style: match.status == .accepted ? .green : (match.status == .denied ? .red : .yellow)
                                )
                                Spacer()
                                Button("Accept") { sessionVM.respondToMatch(match, status: .accepted) }
                                    .buttonStyle(.borderedProminent)
                                    .tint(CruziTheme.neonGreen)
                                Button("Deny") { sessionVM.respondToMatch(match, status: .denied) }
                                    .buttonStyle(.borderedProminent)
                                    .tint(CruziTheme.danger)
                            }
                        }
                        .padding(14)
                        .crCardStyle(corner: 16)
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Driver Payouts (Zelle)")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(CruziTheme.textSecondary)
                        CRInputField(icon: "dollarsign.circle.fill", placeholder: "Zelle email or phone number", text: $sessionVM.zelleContact)
                        ForEach(sessionVM.driverPayoutHistory) { payout in
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(payout.tripReference)
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundColor(CruziTheme.textPrimary)
                                    Text(payout.date.rideTimeString)
                                        .font(.system(size: 11))
                                        .foregroundColor(CruziTheme.textSecondary)
                                }
                                Spacer()
                                Text("$\(String(format: "%.2f", payout.amount))")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(CruziTheme.textPrimary)
                                CRBadge(text: payout.payoutStatus, style: payout.payoutStatus == "Paid" ? .green : .yellow)
                            }
                        }
                    }
                    .padding(14)
                    .crCardStyle(corner: 16)

                    Button("Report User") {
                        showReportForm = true
                    }
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(CruziTheme.danger)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(CruziTheme.danger.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .padding(16)
            }
            .crScreenBackground()
            .navigationTitle("Matches")
        }
        .sheet(isPresented: $showReportForm) {
            NavigationStack {
                ScrollView {
                    VStack(spacing: 12) {
                        CRInputField(icon: "person.fill", placeholder: "Reported user", text: $reportedUser)
                        CRInputField(icon: "number", placeholder: "Trip reference", text: $tripReference)
                        Picker("Reason for report", selection: $selectedReason) {
                            ForEach(ReportReason.allCases) { reason in
                                Text(reason.rawValue).tag(reason)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(CruziTheme.neonGreen)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        CRInputField(icon: "square.and.pencil", placeholder: "Additional details", text: $reportDetails)
                        CRButton(title: "Submit Report") {
                            showReportForm = false
                            reportedUser = ""
                            tripReference = ""
                            selectedReason = .noShow
                            reportDetails = ""
                        }
                    }
                    .padding(20)
                }
                .crScreenBackground()
                .navigationTitle("Report User")
            }
        }
    }
}
