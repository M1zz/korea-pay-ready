import Foundation
import Testing
@testable import KoreaPayReady

struct PlaceIDTests {
    @Test func idIsBuiltFromTheCoordinate() {
        #expect(PlaceID.make(latitude: 37.5636, longitude: 126.985) == "poi:37.56360,126.98500")
    }

    @Test func nearbyReadingsOfTheSamePointShareAnID() {
        let a = PlaceID.make(latitude: 37.563601, longitude: 126.985002)
        let b = PlaceID.make(latitude: 37.563599, longitude: 126.984998)
        #expect(a == b)
    }

    @Test func coordinateComesBackFromTheID() throws {
        let merchant = try #require(Merchant(id: "poi:37.56360,126.98500"))
        #expect(merchant.latitude == 37.5636)
        #expect(merchant.longitude == 126.985)
        #expect(merchant.source == .user)
    }

    @Test(arguments: ["sample-001", "live-test", "poi:", "poi:abc,def", "poi:37.5", "poi:91.00000,10.00000", "poi:10.00000,181.00000"])
    func otherIDsAreNotPlaces(id: String) {
        #expect(Merchant(id: id) == nil)
    }
}

@MainActor
struct PlaceDirectoryTests {
    private func defaults() -> UserDefaults {
        let name = "PlaceDirectoryTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    @Test func remembersNamesAcrossLaunches() {
        let defaults = defaults()
        PlaceDirectory(defaults: defaults).remember("Cafe Onion", for: "poi:37.54450,127.05570")
        #expect(PlaceDirectory(defaults: defaults).name(for: "poi:37.54450,127.05570") == "Cafe Onion")
    }

    @Test func unknownPlaceHasNoName() {
        #expect(PlaceDirectory(defaults: defaults()).name(for: "poi:37.00000,127.00000") == nil)
    }

    @Test func reportedPlacesAreUniqueAndSkipOldIDs() {
        let directory = PlaceDirectory(defaults: defaults())
        directory.remember("Cafe Onion", for: "poi:37.54450,127.05570")
        let reports = ["poi:37.54450,127.05570", "poi:37.54450,127.05570", "sample-001", "poi:37.57000,126.99960"].map {
            PaymentReport(merchantId: $0, method: .foreignCard, outcome: .worked, installId: UUID())
        }
        let places = directory.places(in: reports)
        #expect(places.map(\.id) == ["poi:37.54450,127.05570", "poi:37.57000,126.99960"])
        #expect(places.map(\.name) == ["Cafe Onion", nil])
    }
}
