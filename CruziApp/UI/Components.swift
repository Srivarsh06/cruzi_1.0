// MARK: - Components.swift
// Reusable SwiftUI components for the Cruzi app

import SwiftUI
import MapKit

// MARK: - SEARCHBARVIEW
/// Top search bar on the Booking page
struct SearchBarView: View {
    @Binding var text: String
    var placeholder: String = "Where to?"
    var onTap: (() -> Void)? = nil

    var body: some View {
        Button(action: { onTap?() }) {
            HStack(spacing: 12) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(CruziTheme.neonGreen)

                Text(text.isEmpty ? placeholder : text)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(text.isEmpty ? CruziTheme.textSecondary : CruziTheme.textPrimary)

                Spacer()

                if !text.isEmpty {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(CruziTheme.textSecondary)
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 16)
            .background(CruziTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(CruziTheme.neonGreen.opacity(0.3), lineWidth: 1.5)
            )
            .shadow(color: CruziTheme.shadow, radius: 8, x: 0, y: 4)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - MINI MAP WIDGET
/// Small map preview showing route for a ride
struct MiniMapView: View {
    var coordinates: [CLLocationCoordinate2D]
    @State private var region: MKCoordinateRegion

    init(coordinates: [CLLocationCoordinate2D]) {
        self.coordinates = coordinates
        // Center between two points
        if coordinates.count >= 2 {
            let centerLat = (coordinates.first!.latitude + coordinates.last!.latitude) / 2
            let centerLon = (coordinates.first!.longitude + coordinates.last!.longitude) / 2
            let spanLat = abs(coordinates.first!.latitude - coordinates.last!.latitude) * 1.4
            let spanLon = abs(coordinates.first!.longitude - coordinates.last!.longitude) * 1.4
            _region = State(initialValue: MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: centerLat, longitude: centerLon),
                span: MKCoordinateSpan(latitudeDelta: max(spanLat, 0.5), longitudeDelta: max(spanLon, 0.5))
            ))
        } else {
            _region = State(initialValue: MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: 41.0, longitude: -88.0),
                span: MKCoordinateSpan(latitudeDelta: 3, longitudeDelta: 3)
            ))
        }
    }

    var body: some View {
        Map(coordinateRegion: $region, annotationItems: mapAnnotations) { annotation in
            MapAnnotation(coordinate: annotation.coordinate) {
                Circle()
                    .fill(annotation.isPrimary ? CruziTheme.neonGreen : Color.black)
                    .frame(width: annotation.isPrimary ? 10 : 8, height: annotation.isPrimary ? 10 : 8)
                    .overlay(Circle().stroke(Color.white, lineWidth: 2))
            }
        }
        .disabled(true) // disable interaction in mini mode
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var mapAnnotations: [MapAnnotationItem] {
        guard coordinates.count >= 2 else { return [] }
        return [
            MapAnnotationItem(id: "start", coordinate: coordinates.first!, isPrimary: true),
            MapAnnotationItem(id: "end", coordinate: coordinates.last!, isPrimary: false)
        ]
    }
}

struct MapAnnotationItem: Identifiable {
    let id: String
    let coordinate: CLLocationCoordinate2D
    let isPrimary: Bool
}

// MARK: - DRIVER CARD VIEW
/// Reusable card showing driver info, map preview, and pricing
struct DriverCardView: View {
    var ride: Ride
    var isExpanded: Bool = false
    var onTap: (() -> Void)? = nil
    var onBook: (() -> Void)? = nil
    var onCancel: (() -> Void)? = nil
    var showActions: Bool = false    // Show book/cancel buttons
    var isUpcoming: Bool = false     // Trip mode vs. search result mode

    @State private var showFullMap: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // -- Main card content --
            VStack(alignment: .leading, spacing: 14) {

                // Row 1: Driver info + status badge
                HStack(alignment: .center, spacing: 12) {
                    // Avatar
                    ZStack {
                        Circle()
                            .fill(CruziTheme.accentSoft)
                            .frame(width: 48, height: 48)
                        CruziNeonSideCarView(width: 40, height: 27, showGlow: false, accent: CruziTheme.neonGreen)
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text(ride.driver.name)
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(CruziTheme.textPrimary)
                        Text(ride.driver.vehicleModel)
                            .font(.system(size: 13, weight: .regular))
                            .foregroundColor(CruziTheme.textSecondary)
                    }

                    Spacer()

                    // Status badge
                    Text(ride.status.rawValue)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(ride.status == .accepted ? .black : ride.status.color)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(ride.status.color.opacity(ride.status == .accepted ? 1.0 : 0.15))
                        .clipShape(Capsule())

                    // Star rating
                    HStack(spacing: 3) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 11))
                            .foregroundColor(.yellow)
                        Text(String(format: "%.1f", ride.driver.rating))
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(CruziTheme.textPrimary)
                    }
                }

                // Row 2: Route info
                HStack(spacing: 8) {
                    Image(systemName: "location.circle.fill")
                        .font(.system(size: 14))
                        .foregroundColor(CruziTheme.neonGreen)
                    Text(ride.pickupLocation)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(CruziTheme.textSecondary)
                    Image(systemName: "arrow.right")
                        .font(.system(size: 11))
                        .foregroundColor(CruziTheme.textSecondary)
                    Image(systemName: "mappin.circle.fill")
                        .font(.system(size: 14))
                        .foregroundColor(CruziTheme.danger)
                    Text(ride.dropoffLocation)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(CruziTheme.textPrimary)
                }

                // Row 3: Capacity + map + price
                HStack(alignment: .top, spacing: 12) {

                    // Capacity info
                    VStack(alignment: .leading, spacing: 8) {
                        CapacityBadge(
                            icon: "person.2.fill",
                            label: "\(ride.availableSeats) of \(ride.totalSeats) seats"
                        )
                        CapacityBadge(
                            icon: "bag.fill",
                            label: "\(ride.driver.luggageCapacity) bags"
                        )
                        CapacityBadge(
                            icon: "calendar",
                            label: departureLabel
                        )
                    }

                    Spacer()

                    // Mini map
                    Button(action: { showFullMap = true }) {
                        MiniMapView(coordinates: ride.routeCoordinates)
                            .frame(width: 90, height: 70)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(CruziTheme.neonGreen.opacity(0.4), lineWidth: 1)
                            )
                    }
                    .buttonStyle(PlainButtonStyle())

                    // Pricing
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("$\(String(format: "%.0f", ride.price))")
                            .font(.system(size: 24, weight: .black))
                            .foregroundColor(CruziTheme.textPrimary)
                        Text("total")
                            .font(.system(size: 11))
                            .foregroundColor(CruziTheme.textSecondary)

                        Divider().frame(width: 60)

                        Text("$\(String(format: "%.0f", ride.price / max(Double(ride.totalSeats), 1)))/seat")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(CruziTheme.neonGreen)
                    }
                }

                // Pricing note
                HStack(spacing: 6) {
                    Image(systemName: "info.circle.fill")
                        .font(.system(size: 12))
                        .foregroundColor(CruziTheme.neonGreen)
                    Text("More riders = cheaper price for everyone")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(CruziTheme.textSecondary)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(CruziTheme.neonGreen.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 8))

            }
            .padding(16)

            // -- Expanded trip actions --
            if isExpanded && isUpcoming {
                Divider().padding(.horizontal, 16)
                VStack(spacing: 12) {
                    if ride.status == .accepted {
                        Button(action: { /* Payment flow */ }) {
                            Label("Pay for Ride", systemImage: "creditcard.fill")
                                .font(.system(size: 15, weight: .semibold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 13)
                                .background(CruziTheme.neonGreen)
                                .foregroundColor(.black)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                    Button(action: { onCancel?() }) {
                        Label("Cancel Trip", systemImage: "xmark.circle.fill")
                            .font(.system(size: 15, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background(Color.red.opacity(0.1))
                            .foregroundColor(.red)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
                .padding(16)
            }

            // -- Book button for search results --
            if showActions && !isUpcoming {
                Divider().padding(.horizontal, 16)
                Button(action: { onBook?() }) {
                    Text("Book Ride")
                        .font(.system(size: 16, weight: .bold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(CruziTheme.neonGreen)
                        .foregroundColor(.black)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .padding(16)
            }
        }
        .background(CruziTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: CruziTheme.shadow, radius: 12, x: 0, y: 6)
        .onTapGesture { onTap?() }
        .sheet(isPresented: $showFullMap) {
            FullMapView(ride: ride)
        }
    }

    private var departureLabel: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE, MMM d · h:mm a"
        return formatter.string(from: ride.departureDate)
    }
}

// MARK: - Capacity Badge
struct CapacityBadge: View {
    var icon: String
    var label: String

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 12))
                .foregroundColor(CruziTheme.neonGreen)
            Text(label)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(CruziTheme.textSecondary)
        }
    }
}

// MARK: - CHAT BUBBLE VIEW
/// Single message bubble — iMessage style
struct ChatBubbleView: View {
    var message: Message

    var body: some View {
        HStack {
            if message.isFromCurrentUser { Spacer(minLength: 60) }

            VStack(alignment: message.isFromCurrentUser ? .trailing : .leading, spacing: 4) {
                Text(message.text)
                    .font(.system(size: 15))
                    .foregroundColor(message.isFromCurrentUser ? .black : CruziTheme.textPrimary)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(
                        message.isFromCurrentUser
                            ? CruziTheme.neonGreen
                            : CruziTheme.cardBackground
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .shadow(color: CruziTheme.shadow, radius: 4, x: 0, y: 2)

                Text(message.timestamp.chatTimeString)
                    .font(.system(size: 10))
                    .foregroundColor(CruziTheme.textSecondary)
                    .padding(.horizontal, 4)
            }

            if !message.isFromCurrentUser { Spacer(minLength: 60) }
        }
    }
}

// MARK: - TABBAR VIEW
/// Custom animated bottom tab bar.
/// Tab 0 (Booking) uses `CruziCarIcon` asset via `CruziNeonSideCarView`; others use SF Symbols.
struct TabBarView: View {
    @Binding var selectedTab: Int
    var unreadMessages: Int

    // SF Symbol names for tabs 1-3; tab 0 uses CruziCarIcon
    private let sfSymbols = ["message.fill", "calendar", "person.fill"]
    private let labels    = ["Book", "Messages", "Trips", "Profile"]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<4) { index in
                Button(action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedTab = index
                    }
                }) {
                    VStack(spacing: 5) {
                        ZStack(alignment: .topTrailing) {

                            if index == 0 {
                                CruziNeonSideCarView(
                                    width: selectedTab == 0 ? 36 : 32,
                                    height: selectedTab == 0 ? 24 : 21,
                                    showGlow: false,
                                    accent: selectedTab == 0 ? CruziTheme.neonGreen : CruziTheme.textSecondary
                                )
                                .scaleEffect(selectedTab == 0 ? 1.06 : 1.0)
                                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: selectedTab)
                            } else {
                                // ── Tabs 1-3: SF Symbols ──
                                Image(systemName: sfSymbols[index - 1])
                                    .font(.system(size: selectedTab == index ? 22 : 20,
                                                  weight: selectedTab == index ? .bold : .regular))
                                    .foregroundColor(selectedTab == index ? CruziTheme.neonGreen : CruziTheme.textSecondary)
                                    .scaleEffect(selectedTab == index ? 1.1 : 1.0)
                                    .animation(.spring(response: 0.3, dampingFraction: 0.6), value: selectedTab)

                                // Unread badge on Messages tab (index 1)
                                if index == 1 && unreadMessages > 0 {
                                Text("\(unreadMessages)")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundColor(.white)
                                    .frame(width: 16, height: 16)
                                    .background(CruziTheme.danger)
                                        .clipShape(Circle())
                                        .offset(x: 8, y: -4)
                                }
                            }
                        }
                        .frame(height: 26)

                        Text(labels[index])
                            .font(.system(size: 10, weight: selectedTab == index ? .semibold : .regular))
                            .foregroundColor(selectedTab == index ? CruziTheme.neonGreen : CruziTheme.textSecondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .contentShape(Rectangle())
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.horizontal, 8)
        .background(
            ZStack {
                CruziTheme.cardBackground
                Rectangle()
                    .fill(CruziTheme.border)
                    .frame(height: 1)
                    .frame(maxHeight: .infinity, alignment: .top)
            }
        )
        .shadow(color: CruziTheme.shadow.opacity(0.6), radius: 16, x: 0, y: -4)
    }
}

// MARK: - FULL MAP VIEW
struct FullMapView: View {
    var ride: Ride
    @Environment(\.dismiss) var dismiss

    @State private var region: MKCoordinateRegion

    init(ride: Ride) {
        self.ride = ride
        let coords = ride.routeCoordinates
        if coords.count >= 2 {
            let centerLat = (coords.first!.latitude + coords.last!.latitude) / 2
            let centerLon = (coords.first!.longitude + coords.last!.longitude) / 2
            let spanLat = abs(coords.first!.latitude - coords.last!.latitude) * 1.5
            let spanLon = abs(coords.first!.longitude - coords.last!.longitude) * 1.5
            _region = State(initialValue: MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: centerLat, longitude: centerLon),
                span: MKCoordinateSpan(latitudeDelta: max(spanLat, 0.5), longitudeDelta: max(spanLon, 0.5))
            ))
        } else {
            _region = State(initialValue: MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: 41.0, longitude: -88.0),
                span: MKCoordinateSpan(latitudeDelta: 3, longitudeDelta: 3)
            ))
        }
    }

    var body: some View {
        NavigationStack {
            Map(coordinateRegion: $region, annotationItems: annotations) { item in
                MapAnnotation(coordinate: item.coordinate) {
                    VStack(spacing: 4) {
                        Text(item.isPrimary ? "Pickup" : "Dropoff")
                            .font(.system(size: 11, weight: .bold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(item.isPrimary ? CruziTheme.neonGreen : Color.black)
                            .foregroundColor(item.isPrimary ? .black : .white)
                            .clipShape(Capsule())
                        Circle()
                            .fill(item.isPrimary ? CruziTheme.neonGreen : Color.black)
                            .frame(width: 12, height: 12)
                            .overlay(Circle().stroke(Color.white, lineWidth: 2))
                    }
                }
            }
            .ignoresSafeArea()
            .navigationTitle("\(ride.pickupLocation) → \(ride.dropoffLocation)")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .foregroundColor(CruziTheme.neonGreen)
                        .fontWeight(.semibold)
                }
            }
        }
    }

    private var annotations: [MapAnnotationItem] {
        guard ride.routeCoordinates.count >= 2 else { return [] }
        return [
            MapAnnotationItem(id: "start", coordinate: ride.routeCoordinates.first!, isPrimary: true),
            MapAnnotationItem(id: "end", coordinate: ride.routeCoordinates.last!, isPrimary: false)
        ]
    }
}

// MARK: - CAR ICON (`CruziCarIcon` asset — side-profile sedan)
/// Vector `Shape` was replaced by the `CruziCarIcon` imageset (template: tints with `accent`).
struct CruziNeonSideCarView: View {
    var width: CGFloat = 56
    var height: CGFloat = 30
    var showGlow: Bool = true
    var accent: Color = CruziTheme.neonGreen

    var body: some View {
        ZStack {
            if showGlow {
                carImage
                    .blur(radius: width * 0.11)
                    .opacity(0.72)
            }
            carImage
        }
        .frame(width: width, height: height)
        .accessibilityHidden(true)
    }

    private var carImage: some View {
        Image("CruziCarIcon")
            .resizable()
            .renderingMode(.template)
            .aspectRatio(contentMode: .fit)
            .frame(maxWidth: width, maxHeight: height)
            .foregroundStyle(accent)
    }
}

// MARK: - GREEN BUTTON STYLE
struct GreenButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .opacity(configuration.isPressed ? 0.9 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

// MARK: - Previews
#Preview("SearchBar") {
    SearchBarView(text: .constant(""), placeholder: "Where to?")
        .padding()
}

#Preview("DriverCard") {
    DriverCardView(ride: MockData.availableRides[0], showActions: true)
        .padding()
}

#Preview("ChatBubble") {
    VStack {
        ChatBubbleView(message: Message(id: UUID(), text: "Hey, I'll be there at 3pm!", timestamp: Date(), isFromCurrentUser: false, isRead: true))
        ChatBubbleView(message: Message(id: UUID(), text: "Perfect, see you then!", timestamp: Date(), isFromCurrentUser: true, isRead: true))
    }
    .padding()
}
