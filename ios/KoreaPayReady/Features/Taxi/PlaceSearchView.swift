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

/// Searches places around Seoul as the visitor types.
struct PlaceSearchView: View {
    let title: LocalizedStringKey
    let offersCurrentLocation: Bool
    let onPick: (RideEndpoint) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var query = ""
    @State private var results: [MKMapItem] = []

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
                ForEach(results, id: \.self) { item in
                    Button {
                        pick(RideEndpoint(name: item.name ?? String(localized: "Pinned place"), item: item))
                    } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.name ?? "")
                                .foregroundStyle(.primary)
                            if let address = item.placemark.title {
                                Text(address)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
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
            .task(id: query) {
                await search()
            }
        }
    }

    private func pick(_ endpoint: RideEndpoint) {
        onPick(endpoint)
        dismiss()
    }

    private func search() async {
        let text = query.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else {
            results = []
            return
        }
        try? await Task.sleep(for: .milliseconds(300)) // wait for typing to pause
        guard !Task.isCancelled else { return }

        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = text
        request.region = Self.seoulRegion
        let items = (try? await MKLocalSearch(request: request).start().mapItems) ?? []
        results = items.filter { $0.placemark.countryCode == "KR" } // taxis here only go within Korea
    }
}
