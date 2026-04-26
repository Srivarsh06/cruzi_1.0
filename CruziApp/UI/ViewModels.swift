// MARK: - ViewModels.swift
// MVVM ViewModels for Cruzi app — one per major screen

import Foundation
import SwiftUI
import Combine

// MARK: - Auth ViewModel
class AuthViewModel: ObservableObject {
    @Published var isAuthenticated: Bool = false
    @Published var isLoading: Bool = false
    @Published var currentUser: User = MockData.currentUser
    @Published var role: UserRole = .rider
    @Published var didSignInAsNewAccount: Bool = false

    func signInWithGoogle() {
        simulateLogin()
    }
    func signInWithApple() {
        simulateLogin()
    }
    func signInWithEmail(email: String, password: String) {
        didSignInAsNewAccount = false
        simulateLogin()
    }
    func signOut() {
        withAnimation(.easeInOut(duration: 0.4)) {
            isAuthenticated = false
        }
    }
    func continueAsNew(role: UserRole) {
        self.role = role
        didSignInAsNewAccount = true
        simulateLogin()
    }

    private func simulateLogin() {
        isLoading = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            withAnimation(.easeInOut(duration: 0.45)) {
                self.isLoading = false
                self.isAuthenticated = true
            }
        }
    }
}

// MARK: - App Session ViewModel
class AppSessionViewModel: ObservableObject {
    @Published var riderProfile: RiderProfile
    @Published var isRiderProfileComplete: Bool = false
    @Published var userTrips: [Ride] = MockData.upcomingRides
    @Published var emergencyContactName: String = ""
    @Published var emergencyContactPhone: String = ""

    @Published var driverApplication: DriverApplication = DriverApplication()
    @Published var hasSubmittedDriverApplication: Bool = false
    @Published var isDriverApproved: Bool = false

    @Published var driverPostedTrips: [DriverPostedTrip] = []
    @Published var driverPastTrips: [DriverPastTrip] = MockData.driverPastTrips
    @Published var matchedRiders: [RiderMatch] = MockData.sampleMatches
    @Published var zelleContact: String = ""
    @Published var driverPayoutHistory: [DriverPayoutHistory] = MockData.driverPayoutHistory

    init() {
        riderProfile = RiderProfile(
            name: MockData.currentUser.name,
            email: MockData.currentUser.email,
            phoneNumber: MockData.currentUser.phoneNumber,
            idVerificationUploaded: false
        )
    }

    func completeRiderProfile() {
        isRiderProfileComplete = true
    }

    func addBookedRide(_ ride: Ride) {
        var pendingRide = ride
        pendingRide.status = .pending
        userTrips.insert(pendingRide, at: 0)
    }

    func cancelRide(_ ride: Ride) {
        guard let idx = userTrips.firstIndex(where: { $0.id == ride.id }) else { return }
        userTrips[idx].status = .cancelled
    }

    func updateRideStatus(_ ride: Ride, status: RideStatus) {
        guard let idx = userTrips.firstIndex(where: { $0.id == ride.id }) else { return }
        userTrips[idx].status = status
    }

    func submitDriverApplication() {
        hasSubmittedDriverApplication = true
        isDriverApproved = false
        if zelleContact.isEmpty {
            zelleContact = driverApplication.email.isEmpty ? driverApplication.phoneNumber : driverApplication.email
        }
    }

    func createDriverTrip(start: String, end: String, departureDate: Date, seats: Int) {
        driverPostedTrips.insert(
            DriverPostedTrip(
                id: UUID(),
                startLocation: start,
                endLocation: end,
                departureDate: departureDate,
                riderCapacity: seats
            ),
            at: 0
        )
    }

    func respondToMatch(_ match: RiderMatch, status: DriverMatchStatus) {
        guard let idx = matchedRiders.firstIndex(where: { $0.id == match.id }) else { return }
        matchedRiders[idx].status = status
    }
}

// MARK: - Booking ViewModel
class BookingViewModel: ObservableObject {
    @Published var searchQuery: String = ""
    @Published var searchResult: BookingSearch = BookingSearch()
    @Published var availableRides: [Ride] = []
    @Published var isSearching: Bool = false
    @Published var showSearchModal: Bool = false
    @Published var selectedRide: Ride? = nil
    @Published var hasSearched: Bool = false
    @Published var showPaymentCheckout: Bool = false

    func performSearch() {
        isSearching = true
        showSearchModal = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            self.availableRides = MockData.availableRides
            self.isSearching = false
            self.hasSearched = true
        }
    }

    func bookRide(_ ride: Ride) {
        selectedRide = ride
        showPaymentCheckout = true
    }

    func completePaymentPlaceholder() {
        showPaymentCheckout = false
    }

    func resetBookingSession() {
        hasSearched = false
        availableRides = []
        isSearching = false
        searchQuery = ""
        searchResult = BookingSearch()
        selectedRide = nil
        showPaymentCheckout = false
    }
}

// MARK: - Messages ViewModel
class MessagesViewModel: ObservableObject {
    @Published var conversations: [Conversation] = MockData.conversations
    @Published var selectedConversation: Conversation? = nil
    @Published var newMessageText: String = ""

    var totalUnread: Int {
        conversations.reduce(0) { $0 + $1.unreadCount }
    }

    func sendMessage(to conversationId: UUID) {
        guard !newMessageText.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        let msg = Message(
            id: UUID(),
            text: newMessageText,
            timestamp: Date(),
            isFromCurrentUser: true,
            isRead: true
        )
        if let idx = conversations.firstIndex(where: { $0.id == conversationId }) {
            conversations[idx].messages.append(msg)
            conversations[idx].lastUpdated = Date()
            // Update selectedConversation if open
            if selectedConversation?.id == conversationId {
                selectedConversation = conversations[idx]
            }
        }
        newMessageText = ""
    }

    func markAsRead(conversationId: UUID) {
        if let idx = conversations.firstIndex(where: { $0.id == conversationId }) {
            for msgIdx in conversations[idx].messages.indices {
                conversations[idx].messages[msgIdx].isRead = true
            }
        }
    }
}

// MARK: - Trips ViewModel
class TripsViewModel: ObservableObject {
    @Published var expandedRideId: UUID? = nil

    func toggleExpand(_ rideId: UUID) {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
            if expandedRideId == rideId {
                expandedRideId = nil
            } else {
                expandedRideId = rideId
            }
        }
    }
}

// MARK: - Profile ViewModel
class ProfileViewModel: ObservableObject {
    @Published var user: User = MockData.currentUser
    @Published var disputes: [Dispute] = MockData.disputes
}
