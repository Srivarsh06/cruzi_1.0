// MARK: - AddressSearchCompleter.swift
// MapKit address suggestions (Apple Maps–style) for the ride search field.

import Combine
import MapKit

final class AddressSearchCompleter: NSObject, ObservableObject, MKLocalSearchCompleterDelegate {
    @Published private(set) var completions: [MKLocalSearchCompletion] = []

    private let completer = MKLocalSearchCompleter()

    override init() {
        super.init()
        completer.delegate = self
        completer.resultTypes = [.address, .pointOfInterest]
        completer.region = MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 40.1106, longitude: -88.2272),
            span: MKCoordinateSpan(latitudeDelta: 3.5, longitudeDelta: 3.5)
        )
    }

    func updateQuery(_ fragment: String) {
        completer.queryFragment = fragment
    }

    func completerDidUpdateResults(_ completer: MKLocalSearchCompleter) {
        DispatchQueue.main.async {
            self.completions = Array(completer.results.prefix(10))
        }
    }

    func completer(_ completer: MKLocalSearchCompleter, didFailWithError error: Error) {
        DispatchQueue.main.async {
            self.completions = []
        }
    }

    func clearCompletions() {
        completions = []
    }

    static func formattedAddress(_ c: MKLocalSearchCompletion) -> String {
        if c.subtitle.isEmpty { return c.title }
        return "\(c.title), \(c.subtitle)"
    }
}
