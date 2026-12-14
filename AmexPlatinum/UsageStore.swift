import Foundation
import Observation

@MainActor
@Observable
final class UsageStore {
    var logs: [UsageLog] = []
    var priorSpendMet = true
    var inGracePeriod = false

    private let fileURL: URL

    init() {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        fileURL = base.appendingPathComponent("platinum-usage.json")
        load()
    }

    func logs(of kind: BenefitKind) -> [UsageLog] {
        logs.filter { $0.kind == kind }
    }

    func count(_ kind: BenefitKind, on date: Date = .now, scope: CountScope) -> Int {
        let calendar = Calendar.current
        return logs(of: kind).filter { log in
            switch scope {
            case .day:
                calendar.isDate(log.date, inSameDayAs: date)
            case .month:
                calendar.isDate(log.date, equalTo: date, toGranularity: .month)
            case .year:
                calendar.isDate(log.date, equalTo: date, toGranularity: .year)
            }
        }.count
    }

    func remaining(_ kind: BenefitKind, on date: Date = .now) -> Remaining {
        Remaining(
            day: kind.dayCap.map { max(0, $0 - count(kind, on: date, scope: .day)) },
            month: kind.monthCap.map { max(0, $0 - count(kind, on: date, scope: .month)) },
            year: kind.yearCap.map { max(0, $0 - count(kind, on: date, scope: .year)) },
            dayUsed: kind.dayCap == nil ? nil : count(kind, on: date, scope: .day),
            monthUsed: kind.monthCap == nil ? nil : count(kind, on: date, scope: .month),
            yearUsed: kind.yearCap == nil ? nil : count(kind, on: date, scope: .year)
        )
    }

    func isSlipUsed(_ id: String) -> Bool {
        logs.contains { $0.slipID == id }
    }

    func log(forSlip id: String) -> UsageLog? {
        logs.first { $0.slipID == id }
    }

    func add(_ log: UsageLog) {
        if let slipID = log.slipID {
            logs.removeAll { $0.slipID == slipID }
        }
        logs.append(log)
        logs.sort { $0.date > $1.date }
        save()
    }

    func delete(_ log: UsageLog) {
        logs.removeAll { $0.id == log.id }
        save()
    }

    func setPriorSpendMet(_ value: Bool) {
        priorSpendMet = value
        save()
    }

    func setGracePeriod(_ value: Bool) {
        inGracePeriod = value
        save()
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL),
              let state = try? JSONDecoder().decode(StoredState.self, from: data) else { return }
        logs = state.logs.sorted { $0.date > $1.date }
        priorSpendMet = state.priorSpendMet
        inGracePeriod = state.inGracePeriod
    }

    private func save() {
        let state = StoredState(logs: logs, priorSpendMet: priorSpendMet, inGracePeriod: inGracePeriod)
        guard let data = try? JSONEncoder().encode(state) else { return }
        let folder = fileURL.deletingLastPathComponent()
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try? data.write(to: fileURL, options: .atomic)
    }
}

enum CountScope {
    case day, month, year
}

struct Remaining {
    let day: Int?
    let month: Int?
    let year: Int?
    let dayUsed: Int?
    let monthUsed: Int?
    let yearUsed: Int?

    var isOver: Bool {
        (day ?? 1) == 0 || (month ?? 1) == 0 || (year ?? 1) == 0
    }

    var summary: String {
        var parts: [String] = []
        if let dayUsed, let day {
            parts.append("오늘 \(dayUsed)/\(dayUsed + day)")
        }
        if let monthUsed, let month {
            parts.append("이번 달 \(monthUsed)/\(monthUsed + month)")
        }
        if let yearUsed, let year {
            parts.append("올해 \(yearUsed)/\(yearUsed + year)")
        }
        return parts.joined(separator: " · ")
    }
}
