import SwiftUI

enum AppTab: String, CaseIterable, Identifiable, Hashable {
    case today, hotels, map, notices, history

    var id: String { rawValue }

    var title: String {
        switch self {
        case .today: "오늘"
        case .hotels: "호텔"
        case .map: "지도"
        case .notices: "공지"
        case .history: "기록"
        }
    }

    var symbol: String {
        switch self {
        case .today: "checkmark.circle"
        case .hotels: "building.2"
        case .map: "map"
        case .notices: "megaphone"
        case .history: "list.bullet"
        }
    }
}

struct RootView: View {
    @State private var tab: AppTab = .today
    @State private var hotelID: String?
    @State private var preset: LogPreset?

    var body: some View {
        GeometryReader { geo in
            Group {
                if geo.size.width >= 560 {
                    WideRoot(tab: $tab, hotelID: $hotelID, preset: $preset)
                } else {
                    PhoneRoot(tab: $tab, preset: $preset)
                }
            }
        }
        .background(Theme.paper)
        .sheet(item: $preset) { item in
            LogSheet(preset: item)
        }
    }
}

private struct PhoneRoot: View {
    @Binding var tab: AppTab
    @Binding var preset: LogPreset?

    var body: some View {
        TabView(selection: $tab) {
            NavigationStack {
                TodayView(preset: $preset)
            }
            .tabItem { Label(AppTab.today.title, systemImage: AppTab.today.symbol) }
            .tag(AppTab.today)

            NavigationStack {
                HotelListView(selectedID: .constant(nil), linksToDetail: true, preset: $preset)
            }
            .tabItem { Label(AppTab.hotels.title, systemImage: AppTab.hotels.symbol) }
            .tag(AppTab.hotels)

            MapScreen(preset: $preset)
                .tabItem { Label(AppTab.map.title, systemImage: AppTab.map.symbol) }
                .tag(AppTab.map)

            NavigationStack {
                NoticesView()
            }
            .tabItem { Label(AppTab.notices.title, systemImage: AppTab.notices.symbol) }
            .tag(AppTab.notices)

            NavigationStack {
                HistoryView()
            }
            .tabItem { Label(AppTab.history.title, systemImage: AppTab.history.symbol) }
            .tag(AppTab.history)
        }
    }
}

private struct WideRoot: View {
    @Binding var tab: AppTab
    @Binding var hotelID: String?
    @Binding var preset: LogPreset?

    var body: some View {
        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 4) {
                ForEach(AppTab.allCases) { item in
                    Button {
                        tab = item
                    } label: {
                        Label(item.title, systemImage: item.symbol)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.vertical, 10)
                            .padding(.horizontal, 12)
                            .background(tab == item ? Theme.card : Color.clear, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(Theme.ink)
                }
                Spacer()
            }
            .padding(8)
            .frame(width: 196)
            .background(Theme.paper)

            Divider()

            Group {
                switch tab {
                case .today:
                    NavigationStack { TodayView(preset: $preset) }
                case .hotels:
                    HStack(spacing: 0) {
                        HotelListView(selectedID: $hotelID, linksToDetail: false, preset: $preset)
                            .frame(minWidth: 280, idealWidth: 340, maxWidth: 420)
                        Divider()
                        if let hotelID, let hotel = Catalog.hotel(hotelID) {
                            HotelDetailView(hotel: hotel, preset: $preset)
                        } else {
                            ContentUnavailableView("호텔을 고르면 식음업장이 나옵니다", systemImage: "fork.knife")
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                .background(Theme.paper)
                        }
                    }
                case .map:
                    MapScreen(preset: $preset)
                case .notices:
                    NavigationStack { NoticesView() }
                case .history:
                    NavigationStack { HistoryView() }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(Theme.paper)
    }
}
