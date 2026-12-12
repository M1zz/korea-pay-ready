import MapKit
import SwiftUI

/// Fair Fare: pick a route, see a fair price range, ride with a Live Activity, log what you paid.
struct TaxiView: View {
    @Environment(RideLogStore.self) private var rideLogStore
    @Environment(ExchangeRateStore.self) private var exchangeRates

    @State private var origin: RideEndpoint? = .currentLocation
    @State private var destination: RideEndpoint?
    @State private var leavesCity = false
    /// nil means leaving now.
    @State private var departure: Date?
    @State private var picking: PickTarget?

    @State private var route: MKRoute?
    @State private var routeError: String?
    @State private var isRouting = false

    @State private var session: RideSession?
    @State private var endedRide: RideLog?
    @State private var rules: FareRules? = try? FareRulesRepository.loadBundled()
    @State private var camera: MapCameraPosition = .userLocation(fallback: .region(PlaceSearchView.seoulRegion))

    private enum PickTarget: Identifiable {
        case origin, destination
        var id: Self { self }
    }

    private var rule: FareRule? { rules?.rule(for: "seoul") }

    var body: some View {
        NavigationStack {
            Form {
                mapSection
                if let session {
                    RideInProgressSection(session: session) {
                        Task { await endRide(session) }
                    }
                } else {
                    routeSection
                    estimateSection
                }
                historySection
            }
            .navigationTitle("Taxi")
            .sheet(item: $picking) { target in
                PlaceSearchView(
                    title: target == .origin ? "From" : "To",
                    offersCurrentLocation: target == .origin
                ) { endpoint in
                    if target == .origin { origin = endpoint } else { destination = endpoint }
                }
            }
            .sheet(item: $endedRide) { ride in
                EndRideView(ride: ride, complaint: rules?.complaint) { rideLogStore.save($0) }
            }
            .task(id: routeKey) {
                await loadRoute()
            }
            .task(id: destination?.id) {
                await detectLeavingSeoul()
            }
            .task {
                await exchangeRates.refresh()
            }
        }
    }

    // MARK: Sections

    private var mapSection: some View {
        Section {
            MapReader { proxy in
                Map(position: $camera) {
                    UserAnnotation()
                    if let coordinate = origin?.coordinate {
                        Marker("From", systemImage: "figure.wave", coordinate: coordinate)
                            .tint(.blue)
                    }
                    if let coordinate = destination?.coordinate {
                        Marker("To", systemImage: "flag.fill", coordinate: coordinate)
                            .tint(.red)
                    }
                    if let route {
                        MapPolyline(route)
                            .stroke(.blue, lineWidth: 5)
                    }
                }
                .mapControls {
                    MapUserLocationButton()
                }
                .onTapGesture { point in
                    guard session == nil, let coordinate = proxy.convert(point, from: .local) else { return }
                    Task { await pinDestination(at: coordinate) }
                }
            }
            .frame(height: 280)
            .listRowInsets(EdgeInsets())
        } footer: {
            if session == nil {
                Text("Tap the map to set where you're going, or search below.")
            }
        }
    }

    private var routeSection: some View {
        Section {
            EndpointRow(label: "From", endpoint: origin, placeholder: "Choose start") { picking = .origin }
                .accessibilityIdentifier("taxi.from")
            EndpointRow(label: "To", endpoint: destination, placeholder: "Where to?") { picking = .destination }
                .accessibilityIdentifier("taxi.to")
            Toggle("Ride ends outside Seoul", isOn: $leavesCity)
            DatePicker(
                "Leaving",
                selection: Binding(get: { departure ?? .now }, set: { departure = $0 }),
                in: Date.now...,
                displayedComponents: [.date, .hourAndMinute]
            )
            if departure != nil {
                Button("Leave now instead") { departure = nil }
            }
        } footer: {
            Text("Set automatically from the destination; change it if needed. Pick a later time to see the night fare in advance.")
        }
    }

    @ViewBuilder
    private var estimateSection: some View {
        if isRouting {
            Section { ProgressView("Finding the route…") }
        } else if let routeError {
            Section {
                Label(routeError, systemImage: "exclamationmark.triangle")
                    .foregroundStyle(.orange)
            }
        } else if let route, let rule, let estimate = estimate(for: route, rule: rule) {
            Section {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Fair fare")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(fareRange(estimate))
                        .font(.largeTitle.bold())
                        .minimumScaleFactor(0.6)
                    if let home = exchangeRates.approximate(estimate) {
                        Text(home)
                            .font(.headline)
                            .foregroundStyle(.secondary)
                    }
                    Text("\(distanceText(route.distance)) · about \(Duration.seconds(route.expectedTravelTime).formatted(.units(allowed: [.hours, .minutes], width: .abbreviated)))")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .accessibilityElement(children: .combine)

                Button {
                    startRide(route: route, rule: rule)
                } label: {
                    Label("Start ride", systemImage: "car.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("taxi.startRide")
            } footer: {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(estimate.assumptions, id: \.self) { Text($0) }
                    Text("Seoul standard taxi fares from \(rule.effectiveFrom). Last verified \(rule.lastVerified).")
                    if let rate = exchangeRates.rate {
                        Text("Exchange rate: European Central Bank, \(rate.date).")
                    }
                    Link("Official fare table", destination: rule.sourceURL)
                }
            }
        }
    }

    @ViewBuilder
    private var historySection: some View {
        if !rideLogStore.rides.isEmpty {
            Section("Your rides") {
                ForEach(rideLogStore.rides) { ride in
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(ride.origin.name) → \(ride.destination.name)")
                            .lineLimit(1)
                        HStack {
                            Text(ride.startedAt, format: .dateTime.month().day().hour().minute())
                            Spacer()
                            if let actual = ride.actualFare {
                                Label {
                                    Text(actual, format: .currency(code: "KRW"))
                                } icon: {
                                    Image(systemName: ride.looksOvercharged ? "exclamationmark.triangle.fill" : "checkmark.circle")
                                }
                                .foregroundStyle(ride.looksOvercharged ? .orange : .secondary)
                            }
                        }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityValue(ride.looksOvercharged ? Text("Above the fair range") : Text(""))
                }
            }
        }
    }

    // MARK: Logic

    /// Re-route when either end changes.
    private var routeKey: String {
        "\(origin?.id.uuidString ?? "-")|\(destination?.id.uuidString ?? "-")|\(Int((departure?.timeIntervalSince1970 ?? 0) / 300))"
    }

    private func estimate(for route: MKRoute, rule: FareRule) -> FareEstimate? {
        FareEngine.estimate(
            .init(distanceMeters: route.distance, expectedSeconds: route.expectedTravelTime, departure: departure ?? .now, leavesCity: leavesCity),
            rule: rule
        )
    }

    private func loadRoute() async {
        route = nil
        routeError = nil
        guard let origin, let destination else { return }
        defer { camera = .automatic } // fit both ends and the route
        if origin.item == nil {
            CLLocationManager().requestWhenInUseAuthorization()
        }
        let request = MKDirections.Request()
        request.source = origin.mapItem
        request.destination = destination.mapItem
        request.transportType = .automobile
        request.departureDate = departure ?? .now // travel time with expected traffic
        isRouting = true
        defer { isRouting = false }
        do {
            route = try await MKDirections(request: request).calculate().routes.first
        } catch {
            routeError = String(localized: "Couldn't find a driving route. Check your location permission or pick another place.")
        }
    }

    /// Seoul's out-of-city surcharge applies when the ride ends outside Seoul.
    /// Asks for the area name in English so the check does not depend on the device language.
    private func detectLeavingSeoul() async {
        guard let coordinate = destination?.coordinate else { return }
        let location = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
        guard let area = try? await CLGeocoder()
            .reverseGeocodeLocation(location, preferredLocale: Locale(identifier: "en_US"))
            .first?.administrativeArea else { return }
        leavesCity = !area.localizedCaseInsensitiveContains("Seoul")
    }

    private func pinDestination(at coordinate: CLLocationCoordinate2D) async {
        let location = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
        let name = try? await CLGeocoder().reverseGeocodeLocation(location).first?.name
        destination = RideEndpoint(pinnedAt: coordinate, name: name ?? String(localized: "Pinned place"))
    }

    /// The ride starts now, so the range is worked out again for the current time.
    private func startRide(route: MKRoute, rule: FareRule) {
        departure = nil
        let estimate = FareEngine.estimate(
            .init(distanceMeters: route.distance, expectedSeconds: route.expectedTravelTime, departure: .now, leavesCity: leavesCity),
            rule: rule
        )
        let newSession = RideSession(estimate: estimate, rule: rule, leavesCity: leavesCity)
        newSession.start()
        session = newSession
        camera = .userLocation(followsHeading: false, fallback: .automatic)
    }

    private func endRide(_ session: RideSession) async {
        await session.stop()
        self.session = nil
        guard let route else { return }
        let points = route.polyline.points()
        let start = points[0].coordinate
        let end = points[route.polyline.pointCount - 1].coordinate
        endedRide = RideLog(
            id: UUID(),
            origin: RidePlace(name: origin?.name ?? "", latitude: start.latitude, longitude: start.longitude),
            destination: RidePlace(name: destination?.name ?? "", latitude: end.latitude, longitude: end.longitude),
            estimate: session.estimate,
            actualFare: nil,
            startedAt: session.startedAt,
            endedAt: .now
        )
    }

    private func distanceText(_ meters: CLLocationDistance) -> String {
        Measurement(value: meters, unit: UnitLength.meters).formatted(.measurement(width: .abbreviated, usage: .road))
    }
}

private struct EndpointRow: View {
    let label: LocalizedStringKey
    let endpoint: RideEndpoint?
    let placeholder: LocalizedStringKey
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            LabeledContent(label) {
                if let endpoint {
                    Text(endpoint.name).foregroundStyle(.primary)
                } else {
                    Text(placeholder).foregroundStyle(.secondary)
                }
            }
        }
        .tint(.primary)
    }
}

private struct RideInProgressSection: View {
    let session: RideSession
    let onEnd: () -> Void

    var body: some View {
        Section {
            VStack(alignment: .leading, spacing: 8) {
                Text("The meter should show about")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(session.meter.fare, format: .currency(code: "KRW"))
                    .font(.largeTitle.bold())
                    .contentTransition(.numericText())
                    .animation(.default, value: session.meter.fare)
                Text("Fair range for this route: \(fareRange(session.estimate))")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                HStack {
                    Label {
                        Text(timerInterval: session.startedAt...Date.distantFuture, countsDown: false)
                    } icon: {
                        Image(systemName: "clock")
                    }
                    Spacer()
                    Text(Measurement(value: session.meter.distanceMeters, unit: UnitLength.meters), format: .measurement(width: .abbreviated, usage: .road))
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
            }
            .accessibilityElement(children: .combine)

            Button("End ride", role: .destructive, action: onEnd)
                .frame(maxWidth: .infinity)
                .accessibilityIdentifier("taxi.endRide")
        } footer: {
            Text("Counted from your location like a real meter: by distance when moving, by time in slow traffic, with the night surcharge for each moment. Your location is used only until you end the ride.")
        }
    }
}

#Preview {
    TaxiView()
        .environment(RideLogStore(defaults: UserDefaults(suiteName: "preview")!))
        .environment(ExchangeRateStore(defaults: UserDefaults(suiteName: "preview")!))
}
