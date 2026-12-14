import SwiftUI

struct TodayView: View {
    @Environment(UsageStore.self) private var store
    @Binding var preset: LogPreset?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("오늘 쓸 수 있는 것")
                        .font(.system(.title2, design: .serif))
                    Text(statusLine)
                        .font(.subheadline)
                        .foregroundStyle(Theme.mute)
                }

                Toggle("전월 50만원을 채웠음", isOn: Binding(
                    get: { store.priorSpendMet },
                    set: { store.setPriorSpendMet($0) }
                ))
                Toggle("발급 후 3개월, 실적 없이 열려 있음", isOn: Binding(
                    get: { store.inGracePeriod },
                    set: { store.setGracePeriod($0) }
                ))
                .font(.subheadline)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    ForEach([BenefitKind.valet, .beMyGuest, .lounge, .limousine]) { kind in
                        QuotaCard(kind: kind) {
                            preset = LogPreset(kind: kind)
                        }
                    }
                }

                HStack {
                    Text("바우처 7장")
                        .font(.headline)
                    Spacer()
                    NavigationLink("등급 비교") {
                        LoyaltyCompareView()
                    }
                    .font(.subheadline)
                }

                ForEach(VoucherSlip.all) { slip in
                    SlipRow(slip: slip) {
                        preset = LogPreset(kind: slip.kind, slipID: slip.id)
                    }
                }

                Text("20만원 3장, 10만원 1장은 호텔·면세·여행·일부 쇼핑입니다. 5만원 3장은 한섬·멤버십입니다. 권면을 넘긴 금액만 카드로 결제합니다.")
                    .font(.footnote)
                    .foregroundStyle(Theme.mute)

                if let latest = store.logs.first {
                    Text("최근 기록")
                        .font(.headline)
                    Text(latest.placeLine)
                        .font(.subheadline)
                    Text(latest.date.formatted(date: .abbreviated, time: .omitted))
                        .font(.caption)
                        .foregroundStyle(Theme.mute)
                }
            }
            .padding(20)
        }
        .background(Theme.paper)
        .navigationTitle("플래티넘")
    }

    private var statusLine: String {
        if store.inGracePeriod {
            return "실적 면제 기간으로 표시해 두었습니다."
        }
        if store.priorSpendMet {
            return "전월 실적을 채운 상태로 표시해 두었습니다."
        }
        return "전월 50만원이 아니면 발레, 라운지, 리무진, Be My Guest는 열리지 않습니다. 바우처와 등급은 실적과 별개입니다."
    }
}

private struct QuotaCard: View {
    @Environment(UsageStore.self) private var store
    let kind: BenefitKind
    let onAdd: () -> Void

    var body: some View {
        let remaining = store.remaining(kind)
        VStack(alignment: .leading, spacing: 8) {
            Text(kind.title)
                .font(.subheadline.weight(.semibold))
            Text(remaining.summary)
                .font(.caption)
                .foregroundStyle(remaining.isOver ? Theme.warn : Theme.mute)
                .fixedSize(horizontal: false, vertical: true)
            Button("기록", action: onAdd)
                .font(.caption.weight(.semibold))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .cardSurface()
    }
}

private struct SlipRow: View {
    @Environment(UsageStore.self) private var store
    let slip: VoucherSlip
    let onUse: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(slip.label)
                    .font(.body.weight(.semibold))
                if let log = store.log(forSlip: slip.id) {
                    Text(log.placeLine)
                        .font(.caption)
                        .foregroundStyle(Theme.mute)
                        .lineLimit(2)
                } else {
                    Text("아직 안 씀")
                        .font(.caption)
                        .foregroundStyle(Theme.good)
                }
            }
            Spacer()
            if let log = store.log(forSlip: slip.id) {
                Button("취소") { store.delete(log) }
                    .font(.caption.weight(.semibold))
            } else {
                Button("사용", action: onUse)
                    .font(.caption.weight(.semibold))
                    .buttonStyle(.borderedProminent)
                    .tint(Theme.ink)
            }
        }
        .padding(12)
        .cardSurface()
    }
}

struct LoyaltyCompareView: View {
    var body: some View {
        List(Catalog.loyaltyRows) { row in
            VStack(alignment: .leading, spacing: 8) {
                Text(row.title)
                    .font(.headline)
                labeled("힐튼 골드", row.hilton)
                labeled("메리어트 골드", row.marriott)
                labeled("래디슨 프리미엄", row.radisson)
            }
            .padding(.vertical, 6)
            .listRowBackground(Theme.card)
        }
        .scrollContentBackground(.hidden)
        .background(Theme.paper)
        .navigationTitle("등급 비교")
        .safeAreaInset(edge: .bottom) {
            Text("등록은 현대카드 앱의 멤버십 리워즈에서 영문 이름과 회원번호로 하고, 3–7일 뒤 각 호텔 앱에서 확인합니다. FHR로 예약하면 등급 혜택이 빠지는 호텔이 있습니다.")
                .font(.footnote)
                .foregroundStyle(Theme.mute)
                .padding()
                .background(Theme.paper)
        }
    }

    private func labeled(_ title: String, _ body: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(Theme.metal)
            Text(body)
                .font(.subheadline)
        }
    }
}
