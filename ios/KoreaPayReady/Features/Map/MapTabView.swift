import MapKit
import SwiftUI

struct MapTabView: View {
    @Environment(ReportStore.self) private var reportStore

    @State private var merchants: [Merchant] = []
    @State private var loadError: String?
    @State private var selectedMethod: PaymentMethod = .foreignCard
    @State private var selectedMerchant: Merchant?
    @State private var position: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 37.5636, longitude: 126.9850),
            span: MKCoordinateSpan(latitudeDelta: 0.08, longitudeDelta: 0.08)
        )
    )

    var body: some View {
        NavigationStack {
            Map(position: $position) {
                ForEach(merchants) { merchant in
                    let status = reportStore.status(for: selectedMethod, merchantId: merchant.id)
                    Annotation(merchant.nameEn, coordinate: merchant.coordinate) {
                        Button {
                            selectedMerchant = merchant
                        } label: {
                            MerchantMarker(status: status)
                        }
                        .accessibilityLabel(
                            Text("\(merchant.nameEn), \(Text(selectedMethod.title)): \(Text(status.title))")
                        )
                    }
                }
                UserAnnotation()
            }
            .mapControls {
                MapUserLocationButton()
                MapCompass()
            }
            .safeAreaInset(edge: .top) {
                MethodFilterBar(selection: $selectedMethod)
            }
            .navigationTitle("Card OK Map")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(item: $selectedMerchant) { merchant in
                MerchantDetailView(merchant: merchant)
                    .presentationDetents([.medium, .large])
            }
            .overlay {
                if let loadError {
                    ContentUnavailableView("Map data unavailable", systemImage: "map", description: Text(loadError))
                }
            }
            .task {
                loadMerchants()
                await reportStore.sync()
            }
        }
    }

    private func loadMerchants() {
        guard merchants.isEmpty else { return }
        do {
            merchants = try MerchantLoader.loadBundled()
        } catch {
            loadError = error.localizedDescription
        }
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
