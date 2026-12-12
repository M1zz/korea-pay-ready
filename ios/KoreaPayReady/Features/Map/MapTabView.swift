import MapKit
import SwiftUI

/// Apple Maps with its real stores. Tapping a store opens how visitors paid there;
/// stores that already have reports carry a status marker. See ADR 0004.
struct MapTabView: View {
    @Environment(ReportStore.self) private var reportStore
    @Environment(PlaceDirectory.self) private var placeDirectory

    @State private var selectedMethod: PaymentMethod = .foreignCard
    @State private var selectedFeature: MapFeature?
    @State private var selectedMerchant: Merchant?
    @State private var position: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 37.5636, longitude: 126.9850),
            span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
        )
    )

    /// Places where a visitor pays. Parks, schools and the like would only add noise.
    private static let payingPlaces: [MKPointOfInterestCategory] = [
        .restaurant, .cafe, .bakery, .foodMarket, .store, .pharmacy, .nightlife, .brewery, .winery,
        .hotel, .museum, .movieTheater, .theater, .amusementPark, .aquarium, .zoo, .gasStation, .laundry,
    ]

    var body: some View {
        NavigationStack {
            Map(position: $position, selection: $selectedFeature) {
                ForEach(placeDirectory.places(in: reportStore.reports)) { merchant in
                    let status = reportStore.status(for: selectedMethod, merchantId: merchant.id)
                    Annotation(merchant.name ?? "", coordinate: merchant.coordinate) {
                        Button {
                            selectedMerchant = merchant
                        } label: {
                            MerchantMarker(status: status)
                        }
                        .accessibilityLabel(
                            Text("\(merchant.name.map { Text($0) } ?? Text("Store on the map")), \(Text(selectedMethod.title)): \(Text(status.title))")
                        )
                    }
                }
                UserAnnotation()
            }
            .mapStyle(.standard(pointsOfInterest: .including(Self.payingPlaces)))
            .mapControls {
                MapUserLocationButton()
                MapCompass()
            }
            .safeAreaInset(edge: .top) {
                MethodFilterBar(selection: $selectedMethod)
            }
            .safeAreaInset(edge: .bottom) {
                Label("Tap a store on the map to see how visitors paid there, or to tell others how you paid.", systemImage: "hand.tap")
                    .font(.footnote)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                    .padding(.horizontal)
                    .padding(.bottom, 8)
            }
            .navigationTitle("Card OK Map")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(item: $selectedMerchant) { merchant in
                MerchantDetailView(merchant: merchant)
                    .presentationDetents([.medium, .large])
            }
            .onChange(of: selectedFeature) { _, feature in
                guard let feature else { return }
                Task { await open(feature) }
            }
            .task {
                await reportStore.sync()
            }
        }
    }

    /// Opens the tapped Apple Maps store. Its id comes from the place's own coordinate, which is the
    /// same for every visitor; the tapped point is only the fallback when there is no connection.
    private func open(_ feature: MapFeature) async {
        defer { selectedFeature = nil }
        guard feature.kind == .pointOfInterest else { return }
        var merchant = Merchant(name: feature.title, coordinate: feature.coordinate)
        if let item = try? await MKMapItemRequest(feature: feature).mapItem {
            merchant = Merchant(name: item.name ?? feature.title, coordinate: item.placemark.coordinate)
        }
        if let name = merchant.name {
            placeDirectory.remember(name, for: merchant.id)
        }
        selectedMerchant = merchant
    }
}

private struct MerchantMarker: View {
    let status: AcceptanceStatus

    var body: some View {
        Image(systemName: status.systemImage)
            .font(.title2)
            .foregroundStyle(.white, status.tint)
            .padding(4)
            .background(.background, in: Circle())
            .shadow(radius: 2)
    }
}

private struct MethodFilterBar: View {
    @Binding var selection: PaymentMethod

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(PaymentMethod.reportable) { method in
                    let isSelected = method == selection
                    Button {
                        selection = method
                    } label: {
                        Label {
                            Text(method.title)
                        } icon: {
                            Image(systemName: method.systemImage)
                        }
                        .font(.subheadline.weight(.medium))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(isSelected ? Color.accentColor : Color(uiColor: .secondarySystemBackground), in: Capsule())
                        .foregroundStyle(isSelected ? Color.white : Color.primary)
                    }
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
        .background(.ultraThinMaterial)
    }
}
