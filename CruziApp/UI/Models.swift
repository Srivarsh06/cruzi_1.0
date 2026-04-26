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
    var phoneNumber: String
    var bio: String
    var homeCampus: String
    var profileImageName: String
    var rating: Double
    var tripsCompleted: Int
    var memberSince: Date
}

// MARK: - Driver Model
struct Driver: Identifiable {
    let id: UUID
    var name: String
    var email: String
    var phoneNumber: String
    var profileImageName: String
    var rating: Double
    var isVerified: Bool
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
    case upcoming   = "Upcoming"
    case declined   = "Declined"
    case inProgress = "In Progress"
    case completed  = "Completed"
    case cancelled  = "Cancelled"

    var color: Color {
        switch self {
        case .pending:    return .orange
        case .upcoming:   return CruziTheme.neonGreen
        case .declined:   return CruziTheme.danger
        case .inProgress: return .blue
        case .completed:  return CruziTheme.textSecondary
        case .cancelled:  return .red
        }
    }
}

// MARK: - Rider Profile
struct RiderProfile {
    var name: String = ""
    var email: String = ""
    var phoneNumber: String = ""
    var idVerificationUploaded: Bool = false
}

// MARK: - Driver Application + Dashboard Models
struct DriverApplication {
    var name: String = ""
    var email: String = ""
    var phoneNumber: String = ""
    var hasValidLicense: Bool? = nil
    var hasVehicleAccess: Bool? = nil
    var vehicleModel: String = ""
    var vehicleColor: String = ""
    var motivation: String = ""
}

struct DriverPostedTrip: Identifiable {
    let id: UUID
    var startLocation: String
    var endLocation: String
    var departureDate: Date
    var riderCapacity: Int
}

struct DriverPastTrip: Identifiable {
    let id: UUID
    var riderName: String
    var startLocation: String
    var endLocation: String
    var departureDate: Date
    var passengerCount: Int
    var payoutStatus: String
}

enum DriverMatchStatus: String {
    case pending = "Pending"
    case accepted = "Accepted"
    case denied = "Denied"
}

struct RiderMatch: Identifiable {
    let id: UUID
    var riderName: String
    var riderEmail: String
    var riderPhone: String
    var tripReference: String
    var status: DriverMatchStatus
}

struct DriverPayoutHistory: Identifiable {
    let id: UUID
    var tripReference: String
    var amount: Double
    var payoutStatus: String
    var date: Date
}

enum ReportReason: String, CaseIterable, Identifiable {
    case noShow = "No-show"
    case unsafeBehavior = "Unsafe behavior"
    case harassment = "Harassment"
    case paymentIssue = "Payment issue"
    case other = "Other"

    var id: String { rawValue }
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
        phoneNumber: "(217) 555-0198",
        bio: "CS junior who often travels between campus and downtown.",
        homeCampus: "University of Illinois",
        profileImageName: "person.circle.fill",
        rating: 4.8,
        tripsCompleted: 23,
        memberSince: Calendar.current.date(byAdding: .year, value: -1, to: Date()) ?? Date()
    )

    static let drivers: [Driver] = [
        Driver(id: UUID(), name: "Marcus Rivera", email: "marcus@cruzi.app", phoneNumber: "(312) 555-1101", profileImageName: "person.fill",
               rating: 4.9, isVerified: true, passengerCapacity: 4, luggageCapacity: 3,
               vehicleModel: "Tesla Model 3", licensePlate: "ECO-4821"),
        Driver(id: UUID(), name: "Sarah Chen", email: "sarah@cruzi.app", phoneNumber: "(312) 555-5501", profileImageName: "person.fill",
               rating: 4.7, isVerified: true, passengerCapacity: 6, luggageCapacity: 4,
               vehicleModel: "Honda Odyssey", licensePlate: "TRP-2244"),
        Driver(id: UUID(), name: "James Okafor", email: "james@cruzi.app", phoneNumber: "(312) 555-8822", profileImageName: "person.fill",
               rating: 4.95, isVerified: false, passengerCapacity: 3, luggageCapacity: 2,
               vehicleModel: "BMW 5 Series", licensePlate: "BMX-9910"),
        Driver(id: UUID(), name: "Priya Patel", email: "priya@cruzi.app", phoneNumber: "(312) 555-9034", profileImageName: "person.fill",
               rating: 4.6, isVerified: true, passengerCapacity: 5, luggageCapacity: 3,
               vehicleModel: "Toyota Sienna", licensePlate: "SIE-3305")
    ]

    static let chicagoCoords = CLLocationCoordinate2D(latitude: 41.8781, longitude: -87.6298)
    static let champaignCoords = CLLocationCoordinate2D(latitude: 40.1164, longitude: -88.2434)

    static let availableRides: [Ride] = [
        Ride(id: UUID(), driver: drivers[0],
             pickupLocation: "Chicago, IL", dropoffLocation: "Champaign, IL",
             departureDate: Calendar.current.date(byAdding: .hour, value: 3, to: Date()) ?? Date(),
             price: 45.00, totalSeats: 4, bookedSeats: 2,
             status: .upcoming,
             routeCoordinates: [chicagoCoords, champaignCoords]),
        Ride(id: UUID(), driver: drivers[1],
             pickupLocation: "Chicago, IL", dropoffLocation: "Champaign, IL",
             departureDate: Calendar.current.date(byAdding: .hour, value: 5, to: Date()) ?? Date(),
             price: 35.00, totalSeats: 6, bookedSeats: 1,
             status: .pending,
             routeCoordinates: [chicagoCoords, champaignCoords]),
        Ride(id: UUID(), driver: drivers[2],
             pickupLocation: "Chicago, IL", dropoffLocation: "Champaign, IL",
             departureDate: Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date(),
             price: 25.00, totalSeats: 3, bookedSeats: 0,
             status: .pending,
             routeCoordinates: [chicagoCoords, champaignCoords]),
        Ride(id: UUID(), driver: drivers[3],
             pickupLocation: "Chicago, IL", dropoffLocation: "Champaign, IL",
             departureDate: Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date(),
             price: 70.00, totalSeats: 5, bookedSeats: 3,
             status: .upcoming,
             routeCoordinates: [chicagoCoords, champaignCoords])
    ]

    static let upcomingRides: [Ride] = [
        Ride(id: UUID(), driver: drivers[0],
             pickupLocation: "Champaign, IL", dropoffLocation: "Chicago, IL",
             departureDate: Calendar.current.date(byAdding: .day, value: 2, to: Date()) ?? Date(),
             price: 48.00, totalSeats: 4, bookedSeats: 3,
             status: .upcoming,
             routeCoordinates: [champaignCoords, chicagoCoords]),
        Ride(id: UUID(), driver: drivers[2],
             pickupLocation: "Champaign, IL", dropoffLocation: "Indianapolis, IN",
             departureDate: Calendar.current.date(byAdding: .day, value: 5, to: Date()) ?? Date(),
             price: 65.00, totalSeats: 3, bookedSeats: 1,
             status: .declined,
             routeCoordinates: [champaignCoords, CLLocationCoordinate2D(latitude: 39.7684, longitude: -86.1581)])
    ]

    static let driverPastTrips: [DriverPastTrip] = [
        DriverPastTrip(
            id: UUID(),
            riderName: "Alex Johnson",
            startLocation: "Chicago, IL",
            endLocation: "Champaign, IL",
            departureDate: Calendar.current.date(byAdding: .day, value: -3, to: Date()) ?? Date(),
            passengerCount: 2,
            payoutStatus: "Paid"
        ),
        DriverPastTrip(
            id: UUID(),
            riderName: "Nina Gomez",
            startLocation: "Champaign, IL",
            endLocation: "O'Hare Airport",
            departureDate: Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date(),
            passengerCount: 1,
            payoutStatus: "Processing"
        )
    ]

    static let sampleMatches: [RiderMatch] = [
        RiderMatch(
            id: UUID(),
            riderName: "Jordan Lee",
            riderEmail: "jordan@illinois.edu",
            riderPhone: "(217) 555-1010",
            tripReference: "CRZ-2081",
            status: .pending
        ),
        RiderMatch(
            id: UUID(),
            riderName: "Ava Brooks",
            riderEmail: "ava@illinois.edu",
            riderPhone: "(217) 555-2440",
            tripReference: "CRZ-2082",
            status: .pending
        )
    ]

    static let driverPayoutHistory: [DriverPayoutHistory] = [
        DriverPayoutHistory(id: UUID(), tripReference: "CRZ-1722", amount: 36.50, payoutStatus: "Paid", date: Calendar.current.date(byAdding: .day, value: -6, to: Date()) ?? Date()),
        DriverPayoutHistory(id: UUID(), tripReference: "CRZ-1808", amount: 52.00, payoutStatus: "Paid", date: Calendar.current.date(byAdding: .day, value: -4, to: Date()) ?? Date()),
        DriverPayoutHistory(id: UUID(), tripReference: "CRZ-1980", amount: 28.25, payoutStatus: "Processing", date: Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date())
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
