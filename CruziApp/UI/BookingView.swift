// MARK: - BookingView.swift
// Map-first home (mockup2-style) + Cruzi search modal (calendar, passengers, luggage, driver cards).

import MapKit
import SwiftUI

struct BookingView: View {
    var onProfile: () -> Void = {}

    @EnvironmentObject private var authVM: AuthViewModel
    @StateObject private var vm = BookingViewModel()
    @State private var mapRegion = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 40.1106, longitude: -88.2272),
        span: MKCoordinateSpan(latitudeDelta: 0.07, longitudeDelta: 0.07)
    )

    var body: some View {
        ZStack(alignment: .bottom) {
            bookingMap
                .ignoresSafeArea()

            VStack(spacing: 0) {
                if !vm.hasSearched {
                    BookingHomeHeader(userName: authVM.currentUser.name, onProfile: onProfile)
                }
                Spacer(minLength: 0)

                VStack(spacing: 0) {
                    SheetHandle()

                    if vm.hasSearched {
                        searchResultsContent
                    } else {
                        homeSheetContent
                    }
                }
                .crTopSheetBackground(cornerRadius: 28)
                .shadow(color: .black.opacity(0.45), radius: 28, y: -8)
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
        VStack(spacing: 16) {
            Button {
                vm.showSearchModal = true
            } label: {
                HStack(spacing: 14) {
                    Circle()
                        .fill(CruziTheme.neonGreen)
                        .frame(width: 10, height: 10)
                    Text("Where to?")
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
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 28)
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
                            onBook: { vm.bookRide(ride) },
                            showActions: true
                        )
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
}
