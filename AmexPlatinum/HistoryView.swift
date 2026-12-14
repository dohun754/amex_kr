import SwiftUI

struct HistoryView: View {
    @Environment(UsageStore.self) private var store

    var body: some View {
        Group {
            if store.logs.isEmpty {
                ContentUnavailableView("아직 기록한 혜택이 없습니다", systemImage: "checklist", description: Text("오늘 화면이나 호텔 식음업장에서 사용한 혜택을 남기면 여기에 쌓입니다."))
            } else {
                List {
                    ForEach(store.logs) { log in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(log.kind.title)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Theme.metal)
                            Text(log.placeLine)
                                .font(.body)
                            HStack {
                                Text(log.date.formatted(date: .abbreviated, time: .omitted))
                                if !log.note.isEmpty {
                                    Text(log.note)
                                        .lineLimit(1)
                                }
                            }
                            .font(.caption)
                            .foregroundStyle(Theme.mute)
                        }
                        .padding(.vertical, 4)
                        .swipeActions {
                            Button("삭제", role: .destructive) {
                                store.delete(log)
                            }
                        }
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
        }
        .background(Theme.paper)
        .navigationTitle("사용 기록")
    }
}
