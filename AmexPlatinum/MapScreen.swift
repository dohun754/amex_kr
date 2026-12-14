import MapKit
import SwiftUI

struct MapScreen: View {
    @Binding var preset: LogPreset?
    @State private var position: MapCameraPosition = .automatic
    @State private var selectedID: String?
    @State private var city = "전체"

    private var visible: [VoucherHotel] {
        Catalog.hotels.filter { hotel in
            hotel.hasMapPin && (city == "전체" || hotel.city == city)
        }
    }

    var body: some View {
        NavigationStack {
            map
        }
    }

    private var pins: [HotelPin] {
        visible.compactMap { hotel in
            guard let latitude = hotel.latitude, let longitude = hotel.longitude else { return nil }
            return HotelPin(id: hotel.id, name: hotel.name, latitude: latitude, longitude: longitude)
        }
    }

    private var map: some View {
        Map(position: $position, selection: $selectedID) {
            UserAnnotation()
            ForEach(pins) { pin in
                Marker(pin.name, coordinate: CLLocationCoordinate2D(latitude: pin.latitude, longitude: pin.longitude))
                    .tint(Theme.metal)
                    .tag(pin.id)
            }
        }
        .mapStyle(.standard(elevation: .flat))
        .mapControls {
            MapUserLocationButton()
            MapCompass()
        }
        .safeAreaInset(edge: .top) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    filterChip("전체")
                    ForEach(mapCities, id: \.self) { name in
                        filterChip(name)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
            }
        }
        .safeAreaInset(edge: .bottom) {
            if let selectedID, let hotel = Catalog.hotel(selectedID) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(hotel.name)
                        .font(.system(.headline, design: .serif))
                    Text(hotel.outlets.isEmpty ? "식음업장은 상세에서 직접 기록" : "식음 \(hotel.outlets.count)곳")
                        .font(.caption)
                        .foregroundStyle(Theme.mute)
                    HStack {
                        NavigationLink {
                            HotelDetailView(hotel: hotel, preset: $preset)
                        } label: {
                            Text("식음업장")
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(Theme.ink)
                        Button("바우처 기록") {
                            preset = LogPreset(kind: .voucher20, hotelID: hotel.id)
                        }
                        .buttonStyle(.bordered)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .padding(.horizontal, 12)
                .padding(.bottom, 8)
            }
        }
        .navigationTitle("지도")
    }

    private var mapCities: [String] {
        var seen: [String] = []
        for hotel in Catalog.hotels where hotel.hasMapPin && !seen.contains(hotel.city) {
            seen.append(hotel.city)
        }
        return seen
    }

    private func filterChip(_ name: String) -> some View {
        Button {
            city = name
            selectedID = nil
        } label: {
            Text(name)
                .font(.subheadline.weight(city == name ? .semibold : .regular))
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(.ultraThinMaterial, in: Capsule())
        }
        .buttonStyle(.plain)
    }
}

private struct HotelPin: Identifiable {
    let id: String
    let name: String
    let latitude: Double
    let longitude: Double
}
