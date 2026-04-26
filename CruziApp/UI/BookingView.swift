// MARK: - BookingView.swift
// Map-first home (mockup2-style) + Cruzi search modal (calendar, passengers, luggage, driver cards).

import MapKit
import SwiftUI

struct BookingView: View {
    var onProfile: () -> Void = {}

    @EnvironmentObject private var sessionVM: AppSessionViewModel
    @StateObject private var vm = BookingViewModel()
    @State private var mapRegion = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 40.1106, longitude: -88.2272),
        span: MKCoordinateSpan(latitudeDelta: 0.07, longitudeDelta: 0.07)
    )
    private let popularDestinations: [(title: String, rides: Int)] = [
        ("Naperville Downtown", 2),
        ("Schaumburg Woodfield Mall", 1)
    ]

    var body: some View {
        if !sessionVM.isRiderProfileComplete {
            NavigationStack {
                RiderProfileSetupView(sessionVM: sessionVM)
                    .crScreenBackground()
            }
        } else {
            ZStack {
                CruziTheme.background.ignoresSafeArea()
                if vm.hasSearched {
                    VStack(spacing: 0) {
                        SheetHandle()
                        searchResultsContent
                    }
                    .crTopSheetBackground(cornerRadius: 28)
                    .shadow(color: .black.opacity(0.45), radius: 28, y: -8)
                    .ignoresSafeArea(edges: .bottom)
                } else {
                    homeSheetContent
                }
            }
            .sheet(isPresented: $vm.showSearchModal) {
                SearchModalView(vm: vm)
            }
            .sheet(isPresented: $vm.showPaymentCheckout) {
                if let ride = vm.selectedRide {
                    PaymentCheckoutView(ride: ride) {
                        vm.completePaymentPlaceholder()
                    }
                }
            }
        }
    }

    private var bookingMap: some View {
        #if os(iOS)
        Map(coordinateRegion: $mapRegion, showsUserLocation: true)
            .mapStyle(.standard(elevation: .realistic))
        #else
        Map(coordinateRegion: $mapRegion)
            .mapStyle(.standard(elevation: .realistic))
        #endif
    }

    private var homeSheetContent: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Welcome to Cruzi")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(CruziTheme.textSecondary)
                        Text(displayRiderName)
                            .font(.system(size: 30, weight: .black))
                            .foregroundColor(CruziTheme.textPrimary)
                    }
                    Spacer()
                    Button(action: onProfile) {
                        Text(profileInitials)
                            .font(.system(size: 14, weight: .black))
                            .foregroundColor(.black)
                            .frame(width: 42, height: 42)
                            .background(CruziTheme.neonGreen)
                            .clipShape(Circle())
                            .overlay(
                                Circle()
                                    .stroke(CruziTheme.neonGreen.opacity(0.6), lineWidth: 2)
                            )
                            .shadow(color: CruziTheme.neonGreen.opacity(0.35), radius: 8, y: 0)
                    }
                    .buttonStyle(.plain)
                }

                ZStack(alignment: .bottomLeading) {
                    bookingMap
                        .frame(height: 376)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                    HStack(spacing: 6) {
                        Image(systemName: "mappin.circle.fill")
                            .font(.system(size: 13))
                            .foregroundColor(CruziTheme.neonGreen)
                        Text("You are here")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(CruziTheme.textPrimary)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(CruziTheme.cardBackground.opacity(0.9))
                    .clipShape(Capsule())
                    .padding(12)
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(CruziTheme.border, lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.3), radius: 10, y: 6)

            Button {
                vm.showSearchModal = true
            } label: {
                HStack(spacing: 14) {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(CruziTheme.neonGreen)
                        .font(.system(size: 16, weight: .semibold))
                    Text("Where are you going?")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(CruziTheme.textSecondary)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .foregroundColor(CruziTheme.textSecondary)
                        .font(.system(size: 13))
                }
                .padding(.horizontal, 16)
                .frame(height: 56)
                .background(CruziTheme.surface)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(CruziTheme.border, lineWidth: 1)
                )
                .shadow(color: Color(red: 0.2, green: 0.85, blue: 0.3).opacity(0.28), radius: 12, y: 0)
            }
            .buttonStyle(.plain)

                VStack(alignment: .leading, spacing: 10) {
                    Text("Popular destinations")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(CruziTheme.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)

                    ForEach(popularDestinations, id: \.title) { destination in
                    Button {
                            vm.searchResult.dropoffLocation = destination.title
                            vm.searchQuery = destination.title
                        vm.performSearch()
                    } label: {
                            HStack(spacing: 10) {
                                Image(systemName: "mappin.circle.fill")
                                    .font(.system(size: 16))
                                    .foregroundColor(CruziTheme.neonGreen)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(destination.title)
                                        .font(.system(size: 14, weight: .bold))
                                .foregroundColor(CruziTheme.textPrimary)
                                    Text("\(destination.rides) ride\(destination.rides == 1 ? "" : "s") currently going there")
                                .font(.system(size: 12))
                                .foregroundColor(CruziTheme.textSecondary)
                                }
                                Spacer()
                        }
                        .padding(12)
                        .background(CruziTheme.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .stroke(CruziTheme.border, lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .crEntrance()
        .padding(.horizontal, 16)
        .padding(.bottom, 28)
        .padding(.top, 10)
        }
    }

    private var displayRiderName: String {
        let name = sessionVM.riderProfile.name.trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty ? "Rider" : name
    }

    private var profileInitials: String {
        let parts = displayRiderName.split(separator: " ").map(String.init)
        let first = parts.first?.first.map(String.init) ?? "R"
        let last = parts.dropFirst().first?.first.map(String.init) ?? ""
        return (first + last).uppercased()
    }

    private var searchResultsContent: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Button {
                        withAnimation(.spring(response: 0.4)) {
                            vm.resetBookingSession()
                        }
                    } label: {
                        Label("New ride", systemImage: "arrow.left")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(CruziTheme.neonGreen)
                    }
                    Spacer()
                }

                HStack {
                    Text("\(vm.availableRides.count) rides found")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(CruziTheme.textPrimary)
                    Spacer()
                    if !vm.searchResult.dropoffLocation.isEmpty {
                        Text("→ \(vm.searchResult.dropoffLocation)")
                            .font(.system(size: 13))
                            .foregroundColor(CruziTheme.textSecondary)
                    }
                }

                if vm.isSearching {
                    SearchingView()
                        .padding(.vertical, 24)
                } else {
                    ForEach(vm.availableRides) { ride in
                        DriverCardView(
                            ride: ride,
                            onBook: {
                                sessionVM.addBookedRide(ride)
                                vm.bookRide(ride)
                            },
                            showActions: true,
                            showStatusBadge: false
                        )
                        .crEntrance()
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 28)
        }
        .animation(.easeOut(duration: 0.3), value: vm.availableRides.count)
    }
}

struct RiderProfileSetupView: View {
    @ObservedObject var sessionVM: AppSessionViewModel
    @EnvironmentObject private var authVM: AuthViewModel
    @State private var step = 0
    @State private var slideOffset: CGFloat = 0
    @State private var isAnimating = false
    @State private var validationMessage: String? = nil

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                HStack(alignment: .center) {
                    Button {
                        if step == 0 {
                            authVM.signOut()
                        } else {
                            animateStep(to: step - 1, direction: -1)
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

                    Text("Rider")
                        .font(.system(size: 24, weight: .black))
                        .foregroundColor(CruziTheme.textPrimary)

                    Spacer()
                    Color.clear.frame(width: 32, height: 32)
                }

                VStack(spacing: 8) {
                    RiderStepIndicator(current: step, total: steps.count)
                    Text(steps[step])
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(CruziTheme.textSecondary)
                }
                .frame(maxWidth: .infinity)

                ZStack {
                    stepContent
                        .offset(x: slideOffset)
                        .opacity(isAnimating ? 0.78 : 1)
                }
                .frame(maxWidth: .infinity, minHeight: 126, alignment: .top)

                if let validationMessage {
                    Text(validationMessage)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(CruziTheme.warningYellow)
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(CruziTheme.warningYellow.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                CRButton(title: step < steps.count - 1 ? "Continue → \(steps[step + 1])" : "Create Profile") {
                    validationMessage = nil
                    guard validateStep() else { return }
                    if step < steps.count - 1 {
                        animateStep(to: step + 1, direction: 1)
                    } else {
                        sessionVM.completeRiderProfile()
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 18)
            .padding(.bottom, 28)
        }
        .navigationTitle("Rider")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }

    private let steps = ["Personal", "Contact", "ID Verification"]

    @ViewBuilder
    private var stepContent: some View {
        switch step {
        case 0:
            riderCard(title: "Your Info", subtitle: "Add your full name for driver confirmation.") {
                CRInputField(icon: "person.fill", placeholder: "Name", text: $sessionVM.riderProfile.name)
            }
        case 1:
            riderCard(title: "Contact", subtitle: "Use your university email and best phone number.") {
                CRInputField(icon: "envelope.fill", placeholder: ".edu email", text: $sessionVM.riderProfile.email)
                CRInputField(icon: "phone.fill", placeholder: "Phone number", text: $sessionVM.riderProfile.phoneNumber)
            }
        default:
            riderCard(title: "ID Verification", subtitle: "Upload a valid student or government ID.") {
                riderIDUpload
            }
        }
    }

    private func validateStep() -> Bool {
        switch step {
        case 0:
            guard !sessionVM.riderProfile.name.trimmingCharacters(in: .whitespaces).isEmpty else {
                validationMessage = "Please add your name."
                return false
            }
        case 1:
            guard !sessionVM.riderProfile.email.trimmingCharacters(in: .whitespaces).isEmpty,
                  !sessionVM.riderProfile.phoneNumber.trimmingCharacters(in: .whitespaces).isEmpty else {
                validationMessage = "Please add both email and phone number."
                return false
            }
            guard sessionVM.riderProfile.email.lowercased().hasSuffix(".edu") else {
                validationMessage = "Please use a valid .edu email."
                return false
            }
            guard isValidPhone(sessionVM.riderProfile.phoneNumber) else {
                validationMessage = "Please enter a valid phone number."
                return false
            }
        default:
            guard sessionVM.riderProfile.idVerificationUploaded else {
                validationMessage = "Please upload ID verification."
                return false
            }
        }
        return true
    }

    private func animateStep(to newStep: Int, direction: Int) {
        guard !isAnimating else { return }
        isAnimating = true
        withAnimation(.easeInOut(duration: 0.16)) {
            slideOffset = CGFloat(-direction) * 180
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
            step = newStep
            slideOffset = CGFloat(direction) * 180
            withAnimation(.spring(response: 0.3, dampingFraction: 0.82)) {
                slideOffset = 0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                isAnimating = false
            }
        }
    }

    private var riderIDUpload: some View {
        Button {
            sessionVM.riderProfile.idVerificationUploaded = true
        } label: {
            HStack(spacing: 10) {
                Image(systemName: sessionVM.riderProfile.idVerificationUploaded ? "checkmark.circle.fill" : "person.text.rectangle.fill")
                    .font(.system(size: 21))
                    .foregroundColor(sessionVM.riderProfile.idVerificationUploaded ? CruziTheme.neonGreen : CruziTheme.textSecondary)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Upload ID verification")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(CruziTheme.textPrimary)
                    Text(sessionVM.riderProfile.idVerificationUploaded ? "ID uploaded" : "Student/government ID image")
                        .font(.system(size: 12))
                        .foregroundColor(CruziTheme.textSecondary)
                }
                Spacer()
            }
            .padding(12)
            .background(CruziTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        sessionVM.riderProfile.idVerificationUploaded ? CruziTheme.neonGreen : CruziTheme.border,
                        style: StrokeStyle(lineWidth: 1.5, dash: sessionVM.riderProfile.idVerificationUploaded ? [] : [5, 4])
                    )
            )
        }
        .buttonStyle(.plain)
    }

    private func isValidPhone(_ text: String) -> Bool {
        let digits = text.filter(\.isNumber)
        return digits.count >= 10 && digits.count <= 15
    }

    private func riderCard<Content: View>(title: String, subtitle: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(CruziTheme.textPrimary)
            Text(subtitle)
                .font(.system(size: 13))
                .foregroundColor(CruziTheme.textSecondary)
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
}

private struct RiderStepIndicator: View {
    let current: Int
    let total: Int

    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<total, id: \.self) { idx in
                let done = idx < current
                let active = idx == current
                let color = (done || active) ? CruziTheme.neonGreen : CruziTheme.border

                HStack(spacing: 0) {
                    ZStack {
                        Circle()
                            .fill(color)
                            .frame(width: 24, height: 24)
                        if done {
                            Image(systemName: "checkmark")
                                .font(.system(size: 11, weight: .black))
                                .foregroundColor(.black)
                        } else if active {
                            Circle()
                                .fill(CruziTheme.background)
                                .frame(width: 8, height: 8)
                        }
                    }
                    if idx < total - 1 {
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

// MARK: - Header row above sheet (greeting + profile)
struct BookingHomeHeader: View {
    let userName: String
    var onProfile: () -> Void

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12:  return "Good morning"
        case 12..<17: return "Good afternoon"
        case 17..<21: return "Good evening"
        default:      return "Hey there"
        }
    }

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(greeting)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(CruziTheme.textSecondary)
                Text(userName)
                    .font(.system(size: 20, weight: .black))
                    .foregroundColor(CruziTheme.textPrimary)
            }
            Spacer()
            Button(action: onProfile) {
                CruziAvatarView(initials: String(userName.prefix(2)).uppercased(), size: 44)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
        .padding(.top, 56)
        .padding(.bottom, 12)
    }
}

// MARK: - SEARCHING VIEW
private struct SearchingView: View {
    @State private var dotScale: [CGFloat] = [1, 1, 1]

    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 8) {
                ForEach(0..<3, id: \.self) { i in
                    Circle()
                        .fill(CruziTheme.neonGreen)
                        .frame(width: 10, height: 10)
                        .scaleEffect(dotScale[i])
                        .animation(
                            .easeInOut(duration: 0.5)
                                .repeatForever()
                                .delay(Double(i) * 0.18),
                            value: dotScale[i]
                        )
                }
            }
            Text("Finding rides for you...")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(CruziTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .onAppear {
            for i in 0..<3 { dotScale[i] = 1.5 }
        }
    }
}

// MARK: - SEARCH MODAL
struct SearchModalView: View {
    @ObservedObject var vm: BookingViewModel
    @StateObject private var addressCompleter = AddressSearchCompleter()
    @Environment(\.dismiss) private var dismiss
    @FocusState private var dropoffFocused: Bool
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    VStack(alignment: .leading, spacing: 6) {
                        fieldTitle("DROP-OFF LOCATION")
                        VStack(alignment: .leading, spacing: 0) {
                            HStack(alignment: .center) {
                                Image(systemName: "mappin.circle.fill")
                                    .foregroundColor(CruziTheme.neonGreen)
                                TextField("Search for an address", text: $vm.searchResult.dropoffLocation)
                                    .focused($dropoffFocused)
                                    .foregroundColor(CruziTheme.textPrimary)
                                    .tint(CruziTheme.neonGreen)
                                    #if os(iOS)
                                    .textInputAutocapitalization(.never)
                                    .autocorrectionDisabled()
                                    #endif
                            }
                            .padding(14)

                            if dropoffFocused, !addressCompleter.completions.isEmpty {
                                Divider()
                                    .background(CruziTheme.border)
                                ForEach(Array(addressCompleter.completions.enumerated()), id: \.offset) { _, completion in
                                    Button {
                                        vm.searchResult.dropoffLocation = AddressSearchCompleter.formattedAddress(completion)
                                        addressCompleter.clearCompletions()
                                        dropoffFocused = false
                                    } label: {
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(completion.title)
                                                .font(.system(size: 15, weight: .semibold))
                                                .foregroundColor(CruziTheme.textPrimary)
                                            if !completion.subtitle.isEmpty {
                                                Text(completion.subtitle)
                                                    .font(.system(size: 12))
                                                    .foregroundColor(CruziTheme.textSecondary)
                                                    .lineLimit(2)
                                            }
                                        }
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 10)
                                    }
                                    .buttonStyle(.plain)
                                    Divider()
                                        .background(CruziTheme.border.opacity(0.6))
                                }
                            }
                        }
                        .background(CruziTheme.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(CruziTheme.border, lineWidth: 1)
                        )
                    }
                    .onChange(of: vm.searchResult.dropoffLocation) { _, new in
                        addressCompleter.updateQuery(new)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        fieldTitle("DEPARTURE DATE")
                        DatePicker(
                            "Select date",
                            selection: $vm.searchResult.departureDate,
                            in: Date()...,
                            displayedComponents: [.date, .hourAndMinute]
                        )
                        .datePickerStyle(.graphical)
                        .tint(CruziTheme.neonGreen)
                        .padding(8)
                        .background(CruziTheme.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(CruziTheme.border, lineWidth: 1)
                        )
                        .colorScheme(.dark)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        fieldTitle("PASSENGERS")
                        HStack {
                            Image(systemName: "person.2.fill")
                                .foregroundColor(CruziTheme.neonGreen)
                            Text("\(vm.searchResult.passengers) passenger\(vm.searchResult.passengers > 1 ? "s" : "")")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(CruziTheme.textPrimary)
                            Spacer()
                            Stepper("", value: $vm.searchResult.passengers, in: 1...6)
                                .labelsHidden()
                                .tint(CruziTheme.neonGreen)
                        }
                        .padding(14)
                        .background(CruziTheme.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(CruziTheme.border, lineWidth: 1)
                        )
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        fieldTitle("LUGGAGE BAGS")
                        HStack {
                            Image(systemName: "bag.fill")
                                .foregroundColor(CruziTheme.neonGreen)
                            Text("\(vm.searchResult.luggage) bag\(vm.searchResult.luggage == 1 ? "" : "s")")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(CruziTheme.textPrimary)
                            Spacer()
                            Stepper("", value: $vm.searchResult.luggage, in: 0...6)
                                .labelsHidden()
                                .tint(CruziTheme.neonGreen)
                        }
                        .padding(14)
                        .background(CruziTheme.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(CruziTheme.border, lineWidth: 1)
                        )
                    }

                    Button {
                        vm.searchQuery = vm.searchResult.dropoffLocation
                        vm.performSearch()
                        dismiss()
                    } label: {
                        HStack {
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 16, weight: .semibold))
                            Text("Search Rides")
                                .font(.system(size: 16, weight: .bold))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(vm.searchResult.dropoffLocation.isEmpty ? CruziTheme.border : CruziTheme.neonGreen)
                        .foregroundColor(vm.searchResult.dropoffLocation.isEmpty ? CruziTheme.textSecondary : .black)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .disabled(vm.searchResult.dropoffLocation.isEmpty)
                    .buttonStyle(GreenButtonStyle())
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 32)
            }
            .background(CruziTheme.background)
            .navigationTitle("Plan Your Ride")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(CruziTheme.textSecondary)
                }
            }
        }
        .preferredColorScheme(.dark)
        .onAppear { dropoffFocused = true }
    }

    private func fieldTitle(_ s: String) -> some View {
        Text(s)
            .font(.system(size: 11, weight: .bold))
            .foregroundColor(CruziTheme.textSecondary)
            .tracking(1)
    }
}

#Preview {
    BookingView()
        .environmentObject(AuthViewModel())
        .environmentObject(AppSessionViewModel())
}
