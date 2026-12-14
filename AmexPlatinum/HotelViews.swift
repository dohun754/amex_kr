import SwiftUI

struct HotelListView: View {
    @Binding var selectedID: String?
    var linksToDetail: Bool
    @Binding var preset: LogPreset?

    @State private var query = ""
    @State private var city = "전체"

    private var filtered: [VoucherHotel] {
        Catalog.hotels.filter { hotel in
            (city == "전체" || hotel.city == city)
                && (query.isEmpty
                    || hotel.name.localizedStandardContains(query)
                    || hotel.outlets.contains { $0.name.localizedStandardContains(query) })
        }
    }

    var body: some View {
        List(filtered) { hotel in
            if linksToDetail {
                NavigationLink(value: hotel.id) {
                    HotelRow(hotel: hotel)
                }
            } else {
                Button {
                    selectedID = hotel.id
                } label: {
                    HotelRow(hotel: hotel)
                        .overlay(alignment: .trailing) {
                            if selectedID == hotel.id {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(Theme.metal)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(Theme.paper)
        .searchable(text: $query, prompt: "호텔, 식음업장")
        .navigationTitle("바우처 호텔")
        .navigationDestination(for: String.self) { id in
            if let hotel = Catalog.hotel(id) {
                HotelDetailView(hotel: hotel, preset: $preset)
            }
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    cityChip("전체")
                    ForEach(Catalog.cities, id: \.self, content: cityChip)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
            }
            .background(Theme.paper)
        }
    }

    private func cityChip(_ name: String) -> some View {
        Button {
            city = name
        } label: {
            Text(name)
                .font(.subheadline.weight(city == name ? .semibold : .regular))
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(city == name ? Theme.ink : Theme.card, in: Capsule())
                .foregroundStyle(city == name ? Theme.paper : Theme.ink)
                .overlay(Capsule().stroke(Theme.line, lineWidth: city == name ? 0 : 1))
        }
        .buttonStyle(.plain)
    }
}

private struct HotelRow: View {
    let hotel: VoucherHotel

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(hotel.name)
                    .font(.system(.body, design: .serif))
                    .foregroundStyle(Theme.ink)
                Spacer(minLength: 8)
                Text(hotel.city)
                    .font(.caption)
                    .foregroundStyle(Theme.mute)
            }
            Text(outletLine)
                .font(.caption)
                .foregroundStyle(Theme.mute)
                .lineLimit(2)
        }
        .padding(.vertical, 4)
    }

    private var outletLine: String {
        if hotel.outlets.isEmpty {
            return "식음업장은 예약 때 확인"
        }
        let names = hotel.outlets.prefix(3).map(\.name).joined(separator: ", ")
        let extra = hotel.outlets.count > 3 ? " 외 \(hotel.outlets.count - 3)" : ""
        return "\(names)\(extra)"
    }
}

struct HotelDetailView: View {
    let hotel: VoucherHotel
    @Binding var preset: LogPreset?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(hotel.city)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Theme.mute)
                    Text(hotel.name)
                        .font(.system(.title2, design: .serif))
                        .foregroundStyle(Theme.ink)
                    Text(hotel.address)
                        .font(.subheadline)
                        .foregroundStyle(Theme.mute)
                    PerkChips(perks: hotel.perks)
                }

                Button {
                    preset = LogPreset(kind: .voucher20, hotelID: hotel.id)
                } label: {
                    Label("이 호텔에서 바우처 사용 기록", systemImage: "ticket")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(Theme.ink)

                if hotel.perks.contains(.valet) {
                    Button {
                        preset = LogPreset(kind: .valet, hotelID: hotel.id)
                    } label: {
                        Label("발레 사용 기록", systemImage: "parkingsign")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                }

                if let note = hotel.outletNote {
                    Text(note)
                        .font(.footnote)
                        .foregroundStyle(Theme.mute)
                }

                Text("식음업장")
                    .font(.headline)
                    .padding(.top, 4)

                if hotel.outlets.isEmpty {
                    Button {
                        preset = LogPreset(kind: .voucher20, hotelID: hotel.id)
                    } label: {
                        Text("업장 이름을 직접 적고 기록")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                } else {
                    ForEach(hotel.outlets) { outlet in
                        OutletCard(outlet: outlet) {
                            preset = LogPreset(kind: .voucher20, hotelID: hotel.id, outletID: outlet.id)
                        }
                    }
                }

                Text(Catalog.voucherFootnote)
                    .font(.footnote)
                    .foregroundStyle(Theme.mute)
                Text("확인 \(Catalog.verifiedOn) · \(Catalog.notice)")
                    .font(.caption2)
                    .foregroundStyle(Theme.mute)
            }
            .padding(20)
        }
        .background(Theme.paper)
        .navigationTitle(hotel.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct OutletCard: View {
    let outlet: DiningOutlet
    let onLog: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(outlet.name)
                    .font(.body.weight(.semibold))
                Spacer()
                Text(outlet.floor)
                    .font(.caption)
                    .foregroundStyle(Theme.mute)
            }
            Text(outlet.cuisine)
                .font(.subheadline)
                .foregroundStyle(Theme.mute)
            if let bmg = outlet.beMyGuest {
                Text(bmg)
                    .font(.caption.weight(.medium))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Theme.paper, in: Capsule())
            }
            if let caution = outlet.caution {
                Text(caution)
                    .font(.caption)
                    .foregroundStyle(Theme.warn)
            }
            Button("여기서 바우처 기록", action: onLog)
                .font(.subheadline.weight(.semibold))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .cardSurface()
    }
}
