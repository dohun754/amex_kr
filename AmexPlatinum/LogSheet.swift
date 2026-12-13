import SwiftUI

struct LogSheet: View {
    @Environment(UsageStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    let preset: LogPreset

    @State private var kind: BenefitKind
    @State private var slipID: String?
    @State private var hotelID: String?
    @State private var outletID: String?
    @State private var merchantID: String?
    @State private var airport: String?
    @State private var customPlace: String
    @State private var date: Date
    @State private var note: String
    @State private var placeMode: PlaceMode

    init(preset: LogPreset) {
        self.preset = preset
        let modes = PlaceMode.available(for: preset.kind)
        let mode: PlaceMode = {
            if preset.merchantID != nil, modes.contains(.merchant) { return .merchant }
            if preset.hotelID != nil, modes.contains(.hotel) { return .hotel }
            return modes[0]
        }()
        let slip = preset.slipID ?? VoucherSlip.all.first { $0.kind == preset.kind }?.id
        _kind = State(initialValue: preset.kind)
        _slipID = State(initialValue: preset.kind.isVoucher ? slip : nil)
        _hotelID = State(initialValue: preset.hotelID)
        _outletID = State(initialValue: preset.outletID)
        _merchantID = State(initialValue: preset.merchantID)
        _airport = State(initialValue: nil)
        _customPlace = State(initialValue: "")
        _date = State(initialValue: .now)
        _note = State(initialValue: "")
        _placeMode = State(initialValue: mode)
    }

    var body: some View {
        NavigationStack {
            Form {
                Picker("혜택", selection: $kind) {
                    ForEach(BenefitKind.allCases) { item in
                        Text(item.title).tag(item)
                    }
                }

                if kind.isVoucher {
                    Picker("권종", selection: $slipID) {
                        Text("고르기").tag(nil as String?)
                        ForEach(openSlips) { slip in
                            Text(slip.label).tag(slip.id as String?)
                        }
                    }
                }

                Picker("장소", selection: $placeMode) {
                    ForEach(PlaceMode.available(for: kind), id: \.self) { mode in
                        Text(mode.title).tag(mode)
                    }
                }

                switch placeMode {
                case .hotel:
                    Picker("호텔", selection: $hotelID) {
                        Text("고르기").tag(nil as String?)
                        ForEach(Catalog.hotels) { hotel in
                            Text(hotel.name).tag(hotel.id as String?)
                        }
                    }
                    if let hotel = hotelID.flatMap(Catalog.hotel), !hotel.outlets.isEmpty {
                        Picker("식음업장", selection: $outletID) {
                            Text("업장 미정").tag(nil as String?)
                            ForEach(hotel.outlets) { outlet in
                                Text(outlet.name).tag(outlet.id as String?)
                            }
                        }
                    }
                    TextField("업장 이름을 직접 입력", text: $customPlace)
                case .merchant:
                    Picker("사용처", selection: $merchantID) {
                        Text("고르기").tag(nil as String?)
                        ForEach(matchingMerchants) { merchant in
                            Text(merchant.name).tag(merchant.id as String?)
                        }
                    }
                    if let merchant = merchantID.flatMap(Catalog.merchant) {
                        Text(merchant.detail)
                            .font(.footnote)
                            .foregroundStyle(Theme.mute)
                    }
                case .airport:
                    Picker("공항", selection: $airport) {
                        Text("고르기").tag(nil as String?)
                        ForEach(Catalog.airports, id: \.self) { name in
                            Text(name).tag(name as String?)
                        }
                    }
                }

                DatePicker("날짜", selection: $date, displayedComponents: .date)
                TextField("메모", text: $note)
            }
            .navigationTitle("사용 기록")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("닫기") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("저장", action: save)
                        .disabled(!canSave)
                }
            }
            .onAppear {
                if kind.isVoucher {
                    if let slipID, openSlips.contains(where: { $0.id == slipID }) {
                        return
                    }
                    slipID = openSlips.first?.id
                }
            }
            .onChange(of: kind) { _, newKind in
                if !PlaceMode.available(for: newKind).contains(placeMode) {
                    placeMode = PlaceMode.available(for: newKind)[0]
                }
                if newKind.isVoucher {
                    slipID = VoucherSlip.all.first { $0.kind == newKind && !store.isSlipUsed($0.id) }?.id
                } else {
                    slipID = nil
                }
            }
            .onChange(of: hotelID) { _, _ in
                if let hotel = hotelID.flatMap(Catalog.hotel),
                   let outletID,
                   !hotel.outlets.contains(where: { $0.id == outletID }) {
                    self.outletID = nil
                }
            }
        }
    }

    private var openSlips: [VoucherSlip] {
        VoucherSlip.all.filter { $0.kind == kind && !store.isSlipUsed($0.id) }
    }

    private var matchingMerchants: [OtherMerchant] {
        Catalog.merchants.filter { merchant in
            kind == .voucher5 ? merchant.acceptsFashionSlip : merchant.acceptsTravelSlip
        }
    }

    private var canSave: Bool {
        if kind.isVoucher {
            guard let slipID, openSlips.contains(where: { $0.id == slipID }) else { return false }
        }
        return resolvedPlace != nil
    }

    private var resolvedPlace: (place: String, outlet: String)? {
        switch placeMode {
        case .hotel:
            guard let hotel = hotelID.flatMap(Catalog.hotel) else { return nil }
            if let outlet = hotel.outlets.first(where: { $0.id == outletID }) {
                return (hotel.name, outlet.name)
            }
            let typed = customPlace.trimmingCharacters(in: .whitespacesAndNewlines)
            return (hotel.name, typed)
        case .merchant:
            guard let merchant = merchantID.flatMap(Catalog.merchant) else { return nil }
            return (merchant.name, "")
        case .airport:
            guard let airport else { return nil }
            return (airport, "")
        }
    }

    private func save() {
        guard let resolved = resolvedPlace else { return }
        if kind.isVoucher {
            guard let slipID, openSlips.contains(where: { $0.id == slipID }) else { return }
            store.add(UsageLog(
                id: UUID(),
                kind: kind,
                slipID: slipID,
                date: date,
                placeTitle: resolved.place,
                outletTitle: resolved.outlet,
                note: note
            ))
        } else {
            store.add(UsageLog(
                id: UUID(),
                kind: kind,
                slipID: nil,
                date: date,
                placeTitle: resolved.place,
                outletTitle: resolved.outlet,
                note: note
            ))
        }
        dismiss()
    }
}

private enum PlaceMode: Hashable {
    case hotel, merchant, airport

    var title: String {
        switch self {
        case .hotel: "호텔·식음"
        case .merchant: "면세·쇼핑"
        case .airport: "공항"
        }
    }

    static func available(for kind: BenefitKind) -> [PlaceMode] {
        switch kind {
        case .voucher5:
            [.merchant]
        case .voucher20, .voucher10:
            [.hotel, .merchant]
        case .valet, .lounge, .limousine:
            [.airport, .hotel]
        case .beMyGuest:
            [.hotel]
        }
    }
}
