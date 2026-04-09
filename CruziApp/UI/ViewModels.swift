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

    func signInWithGoogle() {
        simulateLogin()
    }
    func signInWithApple() {
        simulateLogin()
    }
    func signInWithEmail(email: String, password: String) {
        simulateLogin()
    }
    func signOut() {
        withAnimation(.easeInOut(duration: 0.4)) {
            isAuthenticated = false
        }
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
    @Published var upcomingRides: [Ride] = MockData.upcomingRides
    @Published var expandedRideId: UUID? = nil

    func cancelRide(_ ride: Ride) {
        upcomingRides.removeAll { $0.id == ride.id }
    }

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
