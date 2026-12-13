import SwiftUI

struct OfficialDocument: Identifiable, Hashable {
    let id: String
    let title: String
    let url: URL
    let note: String
}

struct CardNotice: Identifiable, Hashable {
    let id: String
    let title: String
    let registeredOn: String
    let category: String
    let url: URL

    var isVoucherGuide: Bool { title.contains("바우처 사용") }
}

struct NoticesView: View {
    @State private var keyword = "American Express"
    @State private var documents = OfficialDocument.fallback
    @State private var documentsAreLive = false
    @State private var notices: [CardNotice] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var didStart = false

    var body: some View {
        List {
            Section {
                ForEach(documents) { document in
                    Link(destination: document.url) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(document.title)
                                .font(.body.weight(.semibold))
                                .foregroundStyle(Theme.ink)
                            Text(document.note)
                                .font(.caption)
                                .foregroundStyle(Theme.mute)
                        }
                        .padding(.vertical, 4)
                    }
                }
            } header: {
                Text("상품설명서 · 안내장")
            } footer: {
                Text(documentsAreLive
                    ? "Edition2 상품 페이지에 걸려 있는 주소를 방금 읽었습니다."
                    : "상품 페이지를 읽지 못하면 지난번에 확인한 주소로 엽니다.")
            }

            Section {
                if isLoading && notices.isEmpty {
                    ProgressView("공지를 받는 중")
                }
                if let errorMessage {
                    Text(errorMessage)
                        .font(.subheadline)
                        .foregroundStyle(Theme.warn)
                }
                ForEach(notices) { notice in
                    Link(destination: notice.url) {
                        VStack(alignment: .leading, spacing: 4) {
                            if notice.id == latestVoucherID {
                                Text("최신 바우처 안내")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(Theme.good)
                            }
                            Text(notice.title)
                                .font(.body)
                                .foregroundStyle(Theme.ink)
                            Text("\(notice.registeredOn) · \(notice.category)")
                                .font(.caption)
                                .foregroundStyle(Theme.mute)
                        }
                        .padding(.vertical, 4)
                    }
                }
            } header: {
                Text("공지 \(notices.count)")
            } footer: {
                Text("현대카드 공지사항에서 ‘\(keyword)’를 검색한 결과입니다. 글을 열면 공지 본문 화면으로 이동합니다. 목록을 당겨 다시 받습니다.")
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(Theme.paper)
        .safeAreaInset(edge: .top) {
            HStack(spacing: 8) {
                TextField("검색어", text: $keyword)
                    .textFieldStyle(.roundedBorder)
                    .submitLabel(.search)
                    .onSubmit { Task { await reload() } }
                Button("조회") { Task { await reload() } }
                    .buttonStyle(.borderedProminent)
                    .tint(Theme.ink)
                    .disabled(isLoading)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(.ultraThinMaterial)
        }
        .navigationTitle("공지")
        .refreshable { await reload() }
        .task {
            guard !didStart else { return }
            didStart = true
            await reload()
        }
    }

    private var latestVoucherID: String? {
        notices.first { $0.isVoucherGuide }?.id
    }

    private func reload() async {
        let term = keyword.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !term.isEmpty else {
            errorMessage = "검색어를 입력해 주세요."
            return
        }
        isLoading = true
        errorMessage = nil
        async let liveDocuments = HyundaiBoard.documents()
        async let liveNotices = HyundaiBoard.notices(keyword: term)
        if let found = try? await liveDocuments, !found.isEmpty {
            var merged = OfficialDocument.fallback
            for item in found {
                if let index = merged.firstIndex(where: { $0.id == item.id }) {
                    merged[index] = item
                } else {
                    merged.append(item)
                }
            }
            documents = merged
            documentsAreLive = true
        }
        do {
            notices = try await liveNotices
        } catch is CancellationError {
            isLoading = false
            return
        } catch let error as URLError where error.code == .cancelled {
            isLoading = false
            return
        } catch {
            errorMessage = "공지를 받지 못했습니다. 연결을 확인한 뒤 다시 조회해 주세요."
        }
        isLoading = false
    }
}

enum HyundaiBoard {
    private static let origin = "https://www.hyundaicard.com"
    private static let searchURL = URL(string: "https://www.hyundaicard.com/cpu/ug/apiCPUUG3001_0101.hc")!
    private static let productURL = URL(string: "https://www.hyundaicard.com/docfiles/resources/pc/html/carDtl/AMPTE2_PC.html")!

    static func notices(keyword: String) async throws -> [CardNotice] {
        var page = 1
        var totalPages = 1
        var seen: [String: CardNotice] = [:]
        var order: [String] = []
        while page <= totalPages && page <= 8 {
            let batch = try await fetchPage(keyword: keyword, page: page, more: page > 1)
            if let reported = batch.totalPages, reported > 0 {
                totalPages = reported
            }
            if batch.items.isEmpty { break }
            for item in batch.items where seen[item.id] == nil {
                seen[item.id] = item
                order.append(item.id)
            }
            page += 1
        }
        return order.compactMap { seen[$0] }
    }

    static func documents() async throws -> [OfficialDocument] {
        let html = try await text(from: productURL, method: "GET", body: nil, referer: origin)
        return documents(in: html)
    }

    private static func fetchPage(keyword: String, page: Int, more: Bool) async throws -> (items: [CardNotice], totalPages: Int?) {
        let body = form([
            "pageNum": String(page),
            "pageSize": "10",
            "ctgrCd": "",
            "srchForKwrdCn": keyword,
            "srchType": more ? "MORE" : ""
        ])
        let raw = try await text(
            from: searchURL,
            method: "POST",
            body: body,
            referer: origin + "/cpu/ug/CPUUG3001_01.hc"
        )
        guard let data = raw.data(using: .utf8),
              let root = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let bdy = root["bdy"] as? [String: Any] else {
            throw URLError(.cannotParseResponse)
        }
        if let hdr = root["hdr"] as? [String: Any],
           let code = hdr["rsltCd"] as? String,
           !code.isEmpty, code != "0000" {
            throw URLError(.badServerResponse)
        }
        let result = bdy["result"] as? [String: Any]
        let rows = noticeRows(result?["cpuug3001DAO"])
        let items = rows.compactMap(CardNotice.init(row:))
        let total = rows.first?["totalPage"].flatMap { Int(string($0)) }
        return (items, total)
    }

    private static func noticeRows(_ value: Any?) -> [[String: Any]] {
        if let rows = value as? [[String: Any]] { return rows }
        if let row = value as? [String: Any] { return [row] }
        return []
    }

    static func documents(in html: String) -> [OfficialDocument] {
        var found: [OfficialDocument] = []
        if let marker = html.range(of: "상품설명서(약관)"),
           let href = firstHref(in: String(html[marker.upperBound...].prefix(800))),
           let url = absolute(href) {
            found.append(OfficialDocument(
                id: "manual",
                title: "상품설명서",
                url: url,
                note: "Edition2 상품 페이지의 약관 다운로드"
            ))
        }
        let pattern = #"href="([^"]+)"[\s\S]{0,280}?안내장 보기"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return found }
        let range = NSRange(html.startIndex..., in: html)
        for match in regex.matches(in: html, range: range) {
            guard match.numberOfRanges > 1,
                  let hrefRange = Range(match.range(at: 1), in: html),
                  let url = absolute(String(html[hrefRange])) else { continue }
            let nearby = Range(match.range, in: html).map { String(html[$0]) } ?? ""
            let title = nearby.contains("선택제공") ? "선택제공서비스 안내장" : "기본제공서비스 안내장"
            let id = title == "선택제공서비스 안내장" ? "guide-selected" : "guide-basic"
            guard !found.contains(where: { $0.id == id }) else { continue }
            found.append(OfficialDocument(
                id: id,
                title: title,
                url: url,
                note: "Edition2 상품 페이지에 연결된 PDF"
            ))
        }
        return found
    }

    private static func firstHref(in fragment: String) -> String? {
        guard let regex = try? NSRegularExpression(pattern: #"href="([^"]+)""#),
              let match = regex.firstMatch(in: fragment, range: NSRange(fragment.startIndex..., in: fragment)),
              let range = Range(match.range(at: 1), in: fragment) else { return nil }
        return String(fragment[range])
    }

    private static func absolute(_ href: String) -> URL? {
        if href.hasPrefix("http://") || href.hasPrefix("https://") {
            return URL(string: href)
        }
        let path = href.hasPrefix("/") ? href : "/" + href
        return URL(string: origin + path)
    }

    private static func text(from url: URL, method: String, body: Data?, referer: String) async throws -> String {
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.httpBody = body
        request.timeoutInterval = 20
        request.setValue("Mozilla/5.0 PlatinumGuide/1.0", forHTTPHeaderField: "User-Agent")
        request.setValue(referer, forHTTPHeaderField: "Referer")
        if body != nil {
            request.setValue("application/x-www-form-urlencoded; charset=UTF-8", forHTTPHeaderField: "Content-Type")
        }
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        guard let text = String(data: data, encoding: .utf8) else {
            throw URLError(.cannotDecodeContentData)
        }
        return text
    }

    private static func form(_ fields: [String: String]) -> Data {
        var parts: [String] = []
        for (key, value) in fields {
            let name = key.addingPercentEncoding(withAllowedCharacters: .hyundaiForm) ?? key
            let encoded = value.addingPercentEncoding(withAllowedCharacters: .hyundaiForm) ?? value
            parts.append("\(name)=\(encoded)")
        }
        return Data(parts.joined(separator: "&").utf8)
    }

    fileprivate static func string(_ value: Any?) -> String {
        switch value {
        case let text as String:
            return text
        case let number as NSNumber:
            return number.stringValue
        default:
            return ""
        }
    }
}

fileprivate extension CardNotice {
    init?(row: [String: Any]) {
        let identifier = HyundaiBoard.string(row["cmssCntnId"])
        guard !identifier.isEmpty else { return nil }
        let title = HyundaiBoard.stripHTML(HyundaiBoard.string(row["cmssCntnTitl"]))
        guard !title.isEmpty else { return nil }
        id = identifier
        self.title = title
        registeredOn = HyundaiBoard.displayDate(HyundaiBoard.string(row["regDt"]))
        category = HyundaiBoard.string(row["clasVl"]) == "2960" ? "공지사항" : "상품·서비스 변경안내"
        url = HyundaiBoard.detailURL(id: identifier, link: HyundaiBoard.string(row["linkUrl"]))
    }
}

extension HyundaiBoard {
    static func stripHTML(_ raw: String) -> String {
        var text = raw
        let patterns = ["(?i)<br\\s*/?>", "(?i)</?sup>", "<[^>]+>"]
        for pattern in patterns {
            text = text.replacingOccurrences(of: pattern, with: " ", options: .regularExpression)
        }
        let entities = ["&reg;": "®", "&#174;": "®", "&amp;": "&", "&nbsp;": " "]
        for (entity, mark) in entities {
            text = text.replacingOccurrences(of: entity, with: mark)
        }
        while text.contains("  ") {
            text = text.replacingOccurrences(of: "  ", with: " ")
        }
        return text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func displayDate(_ raw: String) -> String {
        guard raw.count == 8, raw.allSatisfy(\.isNumber) else { return raw }
        let year = raw.prefix(4)
        let month = Int(raw.dropFirst(4).prefix(2)) ?? 0
        let day = Int(raw.suffix(2)) ?? 0
        return "\(year). \(month). \(day)"
    }

    static func detailURL(id: String, link: String) -> URL {
        if link.hasPrefix("http://") || link.hasPrefix("https://"), let url = URL(string: link) {
            return url
        }
        if link.hasPrefix("/"), let url = URL(string: origin + link) {
            return url
        }
        var components = URLComponents(string: origin + "/cpu/ug/CPUUG3001_02.hc")
        components?.queryItems = [URLQueryItem(name: "cmssCntnId", value: id)]
        return components?.url ?? searchURL
    }
}

fileprivate extension OfficialDocument {
    static let fallback: [OfficialDocument] = [
        OfficialDocument(
            id: "manual",
            title: "상품설명서",
            url: URL(string: "https://www.hyundaicard.com/cpu/ug/CPUUG2001_0405.hc?cDS=00&c=03186")!,
            note: "Edition2 상품 페이지의 약관 다운로드"
        ),
        OfficialDocument(
            id: "guide-basic",
            title: "기본제공서비스 안내장",
            url: URL(string: "https://www.hyundaicard.com/upload/card/26%20AMEX%20THE%20PLATINUM.pdf")!,
            note: "Edition2 상품 페이지에 연결된 PDF"
        ),
        OfficialDocument(
            id: "guide-selected",
            title: "선택제공서비스 안내장",
            url: URL(string: "https://www.hyundaicard.com/upload/card/26%EB%85%84%20AMEX%20THE%20PLATINUM_PLATINUM%20Ed2_2610.pdf")!,
            note: "Edition2 상품 페이지에 연결된 PDF"
        )
    ]
}

fileprivate extension CharacterSet {
    static let hyundaiForm = CharacterSet(charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._*")
}
