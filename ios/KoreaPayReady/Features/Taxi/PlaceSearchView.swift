import MapKit
import SwiftUI

/// A start or end point for a ride. `item == nil` means the visitor's current location.
struct RideEndpoint: Identifiable {
    let id = UUID()
    let name: String
    let item: MKMapItem?

    static var currentLocation: RideEndpoint {
        RideEndpoint(name: String(localized: "Current location"), item: nil)
    }

    var mapItem: MKMapItem { item ?? .forCurrentLocation() }

    /// nil for the current location, which the map shows as the user's own dot.
    var coordinate: CLLocationCoordinate2D? { item?.placemark.coordinate }

    /// A spot the visitor tapped on the map.
    init(pinnedAt coordinate: CLLocationCoordinate2D, name: String) {
        self.init(name: name, item: MKMapItem(placemark: MKPlacemark(coordinate: coordinate)))
    }

    init(name: String, item: MKMapItem?) {
        self.name = name
        self.item = item
    }
}

/// Suggestions for what the visitor has typed so far.
///
/// Uses Apple's type-ahead rather than `MKLocalSearch`: inside Korea a plain search returns
/// one or two places, and none at all for Korean text.
@MainActor
@Observable
final class PlaceSuggester: NSObject, MKLocalSearchCompleterDelegate {
    private(set) var suggestions: [MKLocalSearchCompletion] = []
    private let completer = MKLocalSearchCompleter()

    override init() {
        super.init()
        completer.delegate = self
        completer.region = PlaceSearchView.seoulRegion
        completer.resultTypes = [.pointOfInterest, .address]
    }

    func update(query: String) {
        let text = query.trimmingCharacters(in: .whitespaces)
        if text.isEmpty {
            completer.cancel()
            suggestions = []
        } else {
            completer.queryFragment = text
        }
    }

    /// The place behind a suggestion, or nil when it is outside Korea or cannot be loaded.
    func place(for suggestion: MKLocalSearchCompletion) async -> MKMapItem? {
        let request = MKLocalSearch.Request(completion: suggestion)
        request.region = PlaceSearchView.seoulRegion
        let items = (try? await MKLocalSearch(request: request).start().mapItems) ?? []
        return items.first { $0.placemark.countryCode == "KR" } // taxis here only go within Korea
    }

    func remove(_ suggestion: MKLocalSearchCompletion) {
        suggestions.removeAll { $0 == suggestion }
    }

    nonisolated func completerDidUpdateResults(_ completer: MKLocalSearchCompleter) {
        MainActor.assumeIsolated {
            guard !self.completer.queryFragment.isEmpty else { return }
            suggestions = KoreaSuggestions.filter(self.completer.results, title: \.title, subtitle: \.subtitle)
        }
    }

    nonisolated func completer(_ completer: MKLocalSearchCompleter, didFailWithError error: Error) {
        MainActor.assumeIsolated { suggestions = [] }
    }
}

/// Searches places around Seoul as the visitor types.
struct PlaceSearchView: View {
    let title: LocalizedStringKey
    let offersCurrentLocation: Bool
    let onPick: (RideEndpoint) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var query = ""
    @State private var suggester = PlaceSuggester()
    @State private var opening: MKLocalSearchCompletion?

    static let seoulRegion = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 37.5665, longitude: 126.9780),
        span: MKCoordinateSpan(latitudeDelta: 0.6, longitudeDelta: 0.6)
    )

    var body: some View {
        NavigationStack {
            List {
                if offersCurrentLocation && query.isEmpty {
                    Button {
                        pick(.currentLocation)
                    } label: {
                        Label("Current location", systemImage: "location.fill")
                    }
                }
                ForEach(suggester.suggestions, id: \.self) { suggestion in
                    Button {
                        open(suggestion)
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(suggestion.title)
                                    .foregroundStyle(.primary)
                                if !suggestion.subtitle.isEmpty {
                                    Text(suggestion.subtitle)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            if opening == suggestion {
                                Spacer()
                                ProgressView()
                            }
                        }
                    }
                    .disabled(opening != nil)
                }
            }
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Hotel, station or address")
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .onChange(of: query) {
                suggester.update(query: query)
            }
        }
    }

    private func pick(_ endpoint: RideEndpoint) {
        onPick(endpoint)
        dismiss()
    }

    /// Loads the suggested place. One that turns out to be abroad, or cannot be loaded, leaves the list.
    private func open(_ suggestion: MKLocalSearchCompletion) {
        opening = suggestion
        Task {
            let item = await suggester.place(for: suggestion)
            opening = nil
            if let item {
                pick(RideEndpoint(name: suggestion.title, item: item))
            } else {
                suggester.remove(suggestion)
            }
        }
    }
}
