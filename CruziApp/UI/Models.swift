// MARK: - Models.swift
// All data models for the Cruzi ride-sharing app

import Foundation
import SwiftUI
import MapKit

// MARK: - User Model
struct User: Identifiable {
    let id: UUID
    var name: String
    var email: String
    var profileImageName: String
    var rating: Double
    var tripsCompleted: Int
    var memberSince: Date
}

// MARK: - Driver Model
struct Driver: Identifiable {
    let id: UUID
    var name: String
    var profileImageName: String
    var rating: Double
    var passengerCapacity: Int
    var luggageCapacity: Int
    var vehicleModel: String
    var licensePlate: String
}

// MARK: - Ride Model
struct Ride: Identifiable {
    let id: UUID
    var driver: Driver
    var pickupLocation: String
    var dropoffLocation: String
    var departureDate: Date
    var price: Double
    var totalSeats: Int
    var bookedSeats: Int
    var status: RideStatus
    var routeCoordinates: [CLLocationCoordinate2D]

    var availableSeats: Int { totalSeats - bookedSeats }
    var pricePerSeat: Double { price / Double(max(bookedSeats, 1)) }
}

enum RideStatus: String, CaseIterable {
    case pending    = "Pending"
    case accepted   = "Accepted"
    case inProgress = "In Progress"
    case completed  = "Completed"
    case cancelled  = "Cancelled"

    var color: Color {
        switch self {
        case .pending:    return .orange
        case .accepted:   return CruziTheme.neonGreen
        case .inProgress: return .blue
        case .completed:  return CruziTheme.textSecondary
        case .cancelled:  return .red
        }
    }
}

// MARK: - Message Models
struct Conversation: Identifiable, Hashable {
    let id: UUID
    var participant: Driver
    var messages: [Message]
    var lastUpdated: Date

    var lastMessage: Message? { messages.last }
    var unreadCount: Int { messages.filter { !$0.isRead && !$0.isFromCurrentUser }.count }

    func hash(into hasher: inout Hasher) { hasher.combine(id) }
    static func == (lhs: Conversation, rhs: Conversation) -> Bool { lhs.id == rhs.id }
}

struct Message: Identifiable, Hashable {
    let id: UUID
    var text: String
    var timestamp: Date
    var isFromCurrentUser: Bool
    var isRead: Bool

    func hash(into hasher: inout Hasher) { hasher.combine(id) }
    static func == (lhs: Message, rhs: Message) -> Bool { lhs.id == rhs.id }
}

// MARK: - Booking Search
struct BookingSearch {
    var dropoffLocation: String = ""
    var departureDate: Date = Date()
    var passengers: Int = 1
    var luggage: Int = 0
}

// MARK: - Auth role (mockup2-style toggle)
enum UserRole: String, CaseIterable, Identifiable {
    case rider = "Rider"
    case driver = "Driver"
    var id: String { rawValue }
}

// MARK: - Dispute Model
struct Dispute: Identifiable {
    let id: UUID
    var title: String
    var description: String
    var status: DisputeStatus
    var date: Date
}

enum DisputeStatus: String {
    case open     = "Open"
    case resolved = "Resolved"
    case pending  = "Under Review"
}

// MARK: - Mock Data
struct MockData {

    static let currentUser = User(
        id: UUID(),
        name: "Alex Johnson",
        email: "alex.j@illinois.edu",
        profileImageName: "person.circle.fill",
        rating: 4.8,
        tripsCompleted: 23,
        memberSince: Calendar.current.date(byAdding: .year, value: -1, to: Date()) ?? Date()
    )

    static let drivers: [Driver] = [
        Driver(id: UUID(), name: "Marcus Rivera", profileImageName: "person.fill",
               rating: 4.9, passengerCapacity: 4, luggageCapacity: 3,
               vehicleModel: "Tesla Model 3", licensePlate: "ECO-4821"),
        Driver(id: UUID(), name: "Sarah Chen", profileImageName: "person.fill",
               rating: 4.7, passengerCapacity: 6, luggageCapacity: 4,
               vehicleModel: "Honda Odyssey", licensePlate: "TRP-2244"),
        Driver(id: UUID(), name: "James Okafor", profileImageName: "person.fill",
               rating: 4.95, passengerCapacity: 3, luggageCapacity: 2,
               vehicleModel: "BMW 5 Series", licensePlate: "BMX-9910"),
        Driver(id: UUID(), name: "Priya Patel", profileImageName: "person.fill",
               rating: 4.6, passengerCapacity: 5, luggageCapacity: 3,
               vehicleModel: "Toyota Sienna", licensePlate: "SIE-3305")
    ]

    static let chicagoCoords = CLLocationCoordinate2D(latitude: 41.8781, longitude: -87.6298)
    static let champaignCoords = CLLocationCoordinate2D(latitude: 40.1164, longitude: -88.2434)

    static let availableRides: [Ride] = [
        Ride(id: UUID(), driver: drivers[0],
             pickupLocation: "Chicago, IL", dropoffLocation: "Champaign, IL",
             departureDate: Calendar.current.date(byAdding: .hour, value: 3, to: Date()) ?? Date(),
             price: 48.00, totalSeats: 4, bookedSeats: 2,
             status: .accepted,
             routeCoordinates: [chicagoCoords, champaignCoords]),
        Ride(id: UUID(), driver: drivers[1],
             pickupLocation: "Chicago, IL", dropoffLocation: "Champaign, IL",
             departureDate: Calendar.current.date(byAdding: .hour, value: 5, to: Date()) ?? Date(),
             price: 60.00, totalSeats: 6, bookedSeats: 1,
             status: .pending,
             routeCoordinates: [chicagoCoords, champaignCoords]),
        Ride(id: UUID(), driver: drivers[2],
             pickupLocation: "Chicago, IL", dropoffLocation: "Champaign, IL",
             departureDate: Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date(),
             price: 55.00, totalSeats: 3, bookedSeats: 0,
             status: .pending,
             routeCoordinates: [chicagoCoords, champaignCoords]),
        Ride(id: UUID(), driver: drivers[3],
             pickupLocation: "Chicago, IL", dropoffLocation: "Champaign, IL",
             departureDate: Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date(),
             price: 70.00, totalSeats: 5, bookedSeats: 3,
             status: .accepted,
             routeCoordinates: [chicagoCoords, champaignCoords])
    ]

    static let upcomingRides: [Ride] = [
        Ride(id: UUID(), driver: drivers[0],
             pickupLocation: "Champaign, IL", dropoffLocation: "Chicago, IL",
             departureDate: Calendar.current.date(byAdding: .day, value: 2, to: Date()) ?? Date(),
             price: 48.00, totalSeats: 4, bookedSeats: 3,
             status: .accepted,
             routeCoordinates: [champaignCoords, chicagoCoords]),
        Ride(id: UUID(), driver: drivers[2],
             pickupLocation: "Champaign, IL", dropoffLocation: "Indianapolis, IN",
             departureDate: Calendar.current.date(byAdding: .day, value: 5, to: Date()) ?? Date(),
             price: 65.00, totalSeats: 3, bookedSeats: 1,
             status: .pending,
             routeCoordinates: [champaignCoords, CLLocationCoordinate2D(latitude: 39.7684, longitude: -86.1581)])
    ]

    static let conversations: [Conversation] = [
        Conversation(id: UUID(), participant: drivers[0], messages: [
            Message(id: UUID(), text: "Hey! I'll be at the pickup spot 5 minutes early.", timestamp: Date().addingTimeInterval(-3600), isFromCurrentUser: false, isRead: true),
            Message(id: UUID(), text: "Perfect, I'll be ready! Thanks Marcus.", timestamp: Date().addingTimeInterval(-3500), isFromCurrentUser: true, isRead: true),
            Message(id: UUID(), text: "Can you confirm your pickup address?", timestamp: Date().addingTimeInterval(-300), isFromCurrentUser: false, isRead: false)
        ], lastUpdated: Date().addingTimeInterval(-300)),
        Conversation(id: UUID(), participant: drivers[1], messages: [
            Message(id: UUID(), text: "Your booking is confirmed for tomorrow.", timestamp: Date().addingTimeInterval(-86400), isFromCurrentUser: false, isRead: true),
            Message(id: UUID(), text: "Great, see you then!", timestamp: Date().addingTimeInterval(-85000), isFromCurrentUser: true, isRead: true)
        ], lastUpdated: Date().addingTimeInterval(-85000)),
        Conversation(id: UUID(), participant: drivers[3], messages: [
            Message(id: UUID(), text: "Running 10 mins late, sorry!", timestamp: Date().addingTimeInterval(-600), isFromCurrentUser: false, isRead: false),
            Message(id: UUID(), text: "No worries, take your time.", timestamp: Date().addingTimeInterval(-550), isFromCurrentUser: true, isRead: true)
        ], lastUpdated: Date().addingTimeInterval(-550))
    ]

    static let disputes: [Dispute] = [
        Dispute(id: UUID(), title: "Overcharged for ride", description: "Driver charged extra $10 beyond agreed price.", status: .open, date: Date().addingTimeInterval(-604800)),
        Dispute(id: UUID(), title: "Luggage left in car", description: "Left backpack in vehicle on last trip.", status: .resolved, date: Date().addingTimeInterval(-1209600))
    ]
}

// MARK: - Color Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default: (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(.sRGB,
                  red: Double(r) / 255,
                  green: Double(g) / 255,
                  blue: Double(b) / 255,
                  opacity: Double(a) / 255)
    }
}

// MARK: - App Theme (dark UI — aligned with mockup2 tokens)
struct CruziTheme {
    /// Primary accent (mockup2 `crAccent` — green)
    static let neonGreen      = Color(red: 0.0, green: 0.78, blue: 0.32)
    static let darkGreen      = Color(red: 0.0, green: 0.48, blue: 0.20)
    static let accentSoft     = Color(red: 0.0, green: 0.78, blue: 0.32).opacity(0.15)

    static let background     = Color(red: 0.04, green: 0.04, blue: 0.04)
    static let surface        = Color(red: 0.08, green: 0.08, blue: 0.08)
    static let cardBackground = Color(red: 0.11, green: 0.11, blue: 0.11)
    static let border         = Color(red: 0.18, green: 0.18, blue: 0.18)

    static let textPrimary    = Color(red: 0.96, green: 0.96, blue: 0.96)
    static let textSecondary  = Color(red: 0.53, green: 0.53, blue: 0.53)

    static let danger         = Color(red: 1.0, green: 0.23, blue: 0.19)
    static let warningYellow  = Color(red: 1.0, green: 0.84, blue: 0.04)
    static let infoBlue       = Color(red: 0.20, green: 0.50, blue: 1.00)

    static let shadow         = Color.black.opacity(0.35)
}

// MARK: - Date Formatter Helper
extension Date {
    var rideTimeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE, MMM d · h:mm a"
        return formatter.string(from: self)
    }
    var chatTimeString: String {
        let formatter = DateFormatter()
        let calendar = Calendar.current
        if calendar.isDateInToday(self) {
            formatter.dateFormat = "h:mm a"
        } else {
            formatter.dateFormat = "MMM d"
        }
        return formatter.string(from: self)
    }
}
