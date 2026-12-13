import Foundation

enum Perk: String, CaseIterable, Identifiable, Hashable {
    case voucher
    case fhr
    case thc
    case valet
    case bmg
    case marriott

    var id: String { rawValue }

    var title: String {
        switch self {
        case .voucher: "바우처"
        case .fhr: "FHR"
        case .thc: "THC"
        case .valet: "발레"
        case .bmg: "Be My Guest"
        case .marriott: "메리어트 골드"
        }
    }
}

enum BenefitKind: String, Codable, CaseIterable, Identifiable {
    case valet
    case beMyGuest
    case lounge
    case limousine
    case voucher20
    case voucher10
    case voucher5

    var id: String { rawValue }

    var title: String {
        switch self {
        case .valet: "발레파킹"
        case .beMyGuest: "Be My Guest"
        case .lounge: "공항 라운지"
        case .limousine: "리무진·공항철도"
        case .voucher20: "바우처 20만원"
        case .voucher10: "바우처 10만원"
        case .voucher5: "바우처 5만원"
        }
    }

    var isVoucher: Bool {
        switch self {
        case .voucher20, .voucher10, .voucher5: true
        default: false
        }
    }

    var monthCap: Int? {
        switch self {
        case .valet: 5
        case .beMyGuest: 1
        default: nil
        }
    }

    var yearCap: Int? {
        switch self {
        case .beMyGuest: 3
        case .lounge: 10
        case .limousine: 12
        default: nil
        }
    }

    var dayCap: Int? {
        switch self {
        case .lounge, .limousine: 1
        default: nil
        }
    }
}

struct VoucherSlip: Identifiable, Hashable {
    let id: String
    let kind: BenefitKind
    let amount: Int
    let label: String

    static let all: [VoucherSlip] = [
        VoucherSlip(id: "v20-1", kind: .voucher20, amount: 200_000, label: "20만원 1"),
        VoucherSlip(id: "v20-2", kind: .voucher20, amount: 200_000, label: "20만원 2"),
        VoucherSlip(id: "v20-3", kind: .voucher20, amount: 200_000, label: "20만원 3"),
        VoucherSlip(id: "v10-1", kind: .voucher10, amount: 100_000, label: "10만원"),
        VoucherSlip(id: "v5-1", kind: .voucher5, amount: 50_000, label: "5만원 1"),
        VoucherSlip(id: "v5-2", kind: .voucher5, amount: 50_000, label: "5만원 2"),
        VoucherSlip(id: "v5-3", kind: .voucher5, amount: 50_000, label: "5만원 3")
    ]
}

struct DiningOutlet: Identifiable, Hashable {
    let id: String
    let name: String
    let cuisine: String
    let floor: String
    var beMyGuest: String? = nil
    var caution: String? = nil
}

struct VoucherHotel: Identifiable, Hashable {
    let id: String
    let name: String
    let city: String
    let address: String
    let latitude: Double?
    let longitude: Double?
    let perks: [Perk]
    let outlets: [DiningOutlet]
    var outletNote: String? = nil

    var hasMapPin: Bool { latitude != nil && longitude != nil }
}

struct OtherMerchant: Identifiable, Hashable {
    let id: String
    let name: String
    let group: String
    let detail: String
    let acceptsTravelSlip: Bool
    let acceptsFashionSlip: Bool
}

struct UsageLog: Codable, Identifiable, Hashable {
    var id: UUID
    var kind: BenefitKind
    var slipID: String?
    var date: Date
    var placeTitle: String
    var outletTitle: String
    var note: String

    var placeLine: String {
        if outletTitle.isEmpty { return placeTitle }
        if placeTitle.isEmpty { return outletTitle }
        return "\(placeTitle) · \(outletTitle)"
    }
}

struct LogPreset: Identifiable, Hashable {
    let id = UUID()
    var kind: BenefitKind = .voucher20
    var slipID: String?
    var hotelID: String?
    var outletID: String?
    var merchantID: String?
}

struct StoredState: Codable {
    var logs: [UsageLog]
    var priorSpendMet: Bool
    var inGracePeriod: Bool
}
