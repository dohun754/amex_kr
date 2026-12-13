import Foundation

enum Catalog {
    static let verifiedOn = "2026-12-14"
    static let notice = "현대카드 Edition2 바우처 사용 안내, 2026년 7월 1일~12월 31일"

    static let voucherFootnote = "바우처는 본인 실물 카드로, 권면 이상 결제 1건에 1장입니다. 호텔 예약은 공식 홈페이지나 유선으로 합니다. 임대 업장, 델리 소매, 일부 객실 패키지, 이벤트 기간은 거절될 수 있고, 할인·멤버십·FHR/THC와 중복되지 않습니다."

    static let airports = [
        "인천공항 1터미널",
        "인천공항 2터미널",
        "김포공항 국내선",
        "청주공항"
    ]

    static let hotels: [VoucherHotel] = [
        hotel("jw-seoul", "JW 메리어트 호텔 서울", "서울", "서울 서초구 신반포로 176", 37.504136, 127.004654, [.voucher, .thc, .valet, .marriott], [
            dining("jw-seoul-flavors", "Flavors", "인터내셔널 뷔페", "2층"),
            dining("jw-seoul-tamayura", "Tamayura", "일식", "2층"),
            dining("jw-seoul-margaux", "The Margaux Grill", "스테이크", "호텔 안"),
            dining("jw-seoul-lounge", "The Lounge", "라운지", "8층"),
            dining("jw-seoul-mobo", "MOBO Bar", "바", "호텔 안"),
            dining("jw-seoul-patisserie", "Pâtisserie", "델리", "호텔 안", caution: "델리 소매는 바우처가 거절될 수 있습니다.")
        ], note: "THC는 연속 2박 이상, 아멕스 예약센터 1660-3436. 발레는 5만원 이상 결제 조건이 있습니다."),

        hotel("walkerhill", "그랜드 워커힐 서울", "서울", "서울 광진구 워커힐로 177", 37.555327, 127.110153, [.voucher, .valet, .bmg], [
            dining("wh-ondal", "온달", "한식", "2층", bmg: "6만원 이상 3만원 할인"),
            dining("wh-geumryong", "금룡", "중식", "1층"),
            dining("wh-pavilion", "더파빌리온", "로비 라운지", "로비"),
            dining("wh-lux", "LUX BAR", "바", "16층"),
            dining("wh-passage", "르 파사쥬", "고메 스토어", "1층", caution: "델리·와인 소매는 바우처가 거절될 수 있습니다.")
        ]),

        hotel("grand-ic", "그랜드 인터컨티넨탈 서울 파르나스", "서울", "서울 강남구 테헤란로 521", 37.509073, 127.060719, [.voucher, .fhr, .valet, .bmg], [
            dining("gic-kitchen", "그랜드 키친", "뷔페", "1층", bmg: "6만원 이상 3만원 할인"),
            dining("gic-hinotsuki", "Hinotsuki", "가이세키·오마카세", "1층"),
            dining("gic-kanesaka", "Sushi Kanesaka", "스시", "1층"),
            dining("gic-weilou", "Wei Lou", "중식", "34층"),
            dining("gic-lobby", "로비 라운지 & 바", "라운지", "1층"),
            dining("gic-mercato", "MERCATO521", "다이닝·베이커리", "1층")
        ], note: "FHR은 아멕스 예약센터 1660-3436. 발레 무료 시간은 결제 금액에 따라 다르고, 주차 등록이 필요합니다. 트래블 바우처 사용처입니다."),

        hotel("grand-hyatt-seoul", "그랜드 하얏트 서울", "서울", "서울 용산구 소월로 322", 37.539578, 126.997651, [.voucher, .fhr, .valet], [
            dining("ghs-terrace", "The Terrace Kitchen", "라이브 키친", "L층"),
            dining("ghs-gallery", "The Gallery", "라운지", "L층"),
            dining("ghs-teppan", "322 Sowolro Teppan", "철판", "LL층"),
            dining("ghs-steak", "322 Sowolro Steak House", "스테이크", "LL층"),
            dining("ghs-kauri", "322 Sowolro Kauri", "스시", "LL층"),
            dining("ghs-tenkai", "322 Sowolro Tenkai", "야키토리", "LL층"),
            dining("ghs-paris", "The Paris Bar", "재즈 바", "LL층"),
            dining("ghs-jj", "J.J. Mahoney's", "바", "GL층"),
            dining("ghs-deli", "The Deli", "베이커리", "L층", caution: "델리 소매는 바우처가 거절될 수 있습니다.")
        ], note: "FHR은 1660-3436. 하얏트 등급은 이 카드가 주지 않습니다. 풀사이드 바베큐는 시즌 영업입니다."),

        hotel("lescape", "레스케이프 호텔", "서울", "서울 중구 퇴계로 67", 37.559672, 126.979445, [.voucher, .marriott], [
            dining("les-lamant", "라망 시크레", "컨템포러리", "26층"),
            dining("les-palais", "팔레드 신", "중식", "호텔 안"),
            dining("les-marque", "마크 다모르", "칵테일 바", "최상층"),
            dining("les-tea", "티 살롱", "카페", "호텔 안")
        ]),

        hotel("lotte-seoul", "롯데호텔 서울", "서울", "서울 중구 을지로 30", 37.565876, 126.979861, [.voucher, .thc], [], note: "그랜드 롯데 서울(구 롯데호텔 서울)로 THC 목록에 올라 있습니다. 2026년 7월 바우처 안내는 업장 이름을 적지 않아, 직영 식음은 호텔에 확인하고 이름으로 기록하면 됩니다."),

        hotel("lotte-world", "롯데호텔 월드", "서울", "서울 송파구 잠실로", 37.511394, 127.099833, [.voucher]),

        hotel("vista", "비스타 워커힐 서울", "서울", "서울 광진구 워커힐로 177", 37.554362, 127.111221, [.voucher, .valet], [
            dining("vista-buffet", "The Buffet", "뷔페", "호텔 안"),
            dining("vista-moegi", "모에기", "일식", "1층"),
            dining("vista-pizza", "피자힐", "피자", "별관"),
            dining("vista-myeongwol", "명월관", "한우 구이", "별관")
        ]),

        hotel("sofitel", "소피텔 앰배서더 서울", "서울", "서울 송파구 잠실로", 37.513780, 127.106215, [.voucher, .thc, .valet], [], note: "THC 후보 호텔입니다. 예약은 1660-3436에서 가능 여부를 확인합니다. 발레는 객실·식음·스파에 적용되고 리테일 외주 업장은 빠집니다. 식음 이름은 호텔에 확인한 뒤 기록합니다."),

        hotel("andaz", "안다즈 서울 강남", "서울", "서울 강남구 논현로 854", 37.525631, 127.029000, [.voucher, .thc, .valet, .bmg], [
            dining("andaz-kitchen", "조각보 키친", "한식", "2층", bmg: "6만원 이상 3만원 할인"),
            dining("andaz-meat", "미트 앤 코 스테이크 하우스", "스테이크", "2층", bmg: "6만원 이상 3만원 할인"),
            dining("andaz-bites", "바이츠 앤 와인", "바·올데이", "2층", bmg: "6만원 이상 3만원 할인"),
            dining("andaz-arts", "아츠", "베이커리", "1층"),
            dining("andaz-pierre", "피에르 에르메 파리 카페", "카페", "호텔 안", caution: "임대 업장이면 바우처가 거절될 수 있습니다.")
        ], note: "THC는 연속 2박, 1660-3436."),

        hotel("pullman", "앰배서더 서울 풀만", "서울", "서울 중구 동호로 287", 37.560089, 127.002476, [.voucher, .valet, .bmg], [
            dining("pullman-kings", "더 킹스", "레스토랑", "호텔 안", bmg: "6만원 이상 3만원 할인"),
            dining("pullman-terrace", "풀 하우스 테라스", "레스토랑", "호텔 안", bmg: "6만원 이상 3만원 할인"),
            dining("pullman-1955", "1955 그로세리아", "델리", "호텔 안", bmg: "4만원 이상 2만원 할인", caution: "델리 소매는 바우처가 거절될 수 있습니다.")
        ], note: "여기 적힌 업장은 Edition2 Be My Guest 대상입니다. 다른 직영 식음도 바우처가 될 수 있으니 예약 때 확인합니다."),

        hotel("westin-parnas", "웨스틴 서울 파르나스", "서울", "서울 강남구 삼성동 코엑스", 37.512825, 127.057265, [.voucher, .thc, .marriott], [], note: "THC 후보입니다. 1660-3436에서 예약 가능 여부를 확인합니다. 식음 이름은 호텔에 확인한 뒤 기록합니다."),

        hotel("westin-seoul", "웨스틴 조선 서울", "서울", "서울 중구 소공로 106", 37.564159, 126.979485, [.voucher, .marriott], [
            dining("wjs-aria", "아리아", "뷔페", "저층 로비"),
            dining("wjs-hongyeon", "홍연", "중식", "저층 로비"),
            dining("wjs-sushi", "스시조", "일식", "20층"),
            dining("wjs-ninth", "나인스 게이트", "다이닝", "로비"),
            dining("wjs-lubrica", "루브리카", "이탈리안", "저층 로비"),
            dining("wjs-lounge", "라운지 앤 바", "라운지", "로비"),
            dining("wjs-deli", "조선델리", "델리", "저층 로비", caution: "델리 소매는 바우처가 거절될 수 있습니다.")
        ]),

        hotel("park-hyatt-seoul", "파크 하얏트 서울", "서울", "서울 강남구 테헤란로 606", 37.508552, 127.064066, [.voucher, .fhr, .valet, .bmg], [
            dining("phs-corner", "코너스톤", "이탈리안", "2층", bmg: "6만원 이상 3만원 할인"),
            dining("phs-lounge", "더 라운지", "라운지", "24층"),
            dining("phs-timber", "더 팀버 하우스", "위스키 바", "호텔 안")
        ], note: "FHR은 1660-3436. 발레 무료 주차는 2만원 이상 결제 때 적용된다는 안내가 있습니다. Edition2 Be My Guest 대상 업장은 코너스톤입니다."),

        hotel("fourseasons", "포시즌스 호텔 서울", "서울", "서울 종로구 새문안로 97", 37.570550, 126.975610, [.voucher, .fhr, .valet, .bmg], [
            dining("fs-market", "더 마켓 키친", "뷔페", "저층", bmg: "6만원 이상 3만원 할인"),
            dining("fs-boccalino", "Boccalino", "이탈리안", "호텔 안"),
            dining("fs-akira", "Akira Back", "일식 퓨전", "호텔 안"),
            dining("fs-yuyuan", "Yu Yuan", "광둥", "호텔 안"),
            dining("fs-maru", "Maru", "라운지", "호텔 안"),
            dining("fs-charles", "Charles H.", "칵테일 바", "저층"),
            dining("fs-hbar", "H. Bar", "칵테일 코스", "Charles H. 안"),
            dining("fs-confections", "컨펙션즈 바이 포시즌스", "베이커리", "호텔 안", bmg: "4만원 이상 2만원 할인", caution: "빵·케이크 외 소매는 Be My Guest와 바우처가 거절될 수 있습니다.")
        ], note: "FHR은 1660-3436. 발레는 3만원 이상 결제 조건이 있습니다. 지도 핀은 광화문 호텔 위치입니다."),

        hotel("breeve", "브리브 광주 바이 롯데호텔", "광주", "광주", nil, nil, [.voucher], [], note: "지도 좌표를 호텔 건물로 확인하지 못해 목록에만 둡니다. 식음은 예약 때 확인하고 이름으로 기록합니다."),

        hotel("southcape", "사우스케이프 스파 앤 스위트", "남해", "경남 남해", 34.835777, 128.073914, [.voucher]),

        hotel("interburgo", "호텔 인터불고 엑스코", "대구", "대구 북구 엑스코", nil, nil, [.voucher], [], note: "동구 인터불고와 다른 호텔입니다. 좌표를 엑스코 건물로 확인하지 못해 목록에만 둡니다."),

        hotel("josun-busan", "그랜드 조선 부산", "부산", "부산 해운대구 해운대해변로 292", 35.160151, 129.163216, [.voucher, .valet, .bmg], [
            dining("gjb-aria", "아리아", "그릴·시푸드 뷔페", "호텔 안", bmg: "6만원 이상 3만원 할인"),
            dining("gjb-palais", "팔레드 신", "중식", "호텔 안", bmg: "6만원 이상 3만원 할인"),
            dining("gjb-lounge", "라운지 & 바", "라운지", "호텔 안", bmg: "6만원 이상 3만원 할인"),
            dining("gjb-deli", "조선델리", "델리", "호텔 안", caution: "델리 소매는 바우처가 거절될 수 있습니다.")
        ], note: "트래블 바우처 사용처입니다."),

        hotel("lotte-busan", "롯데호텔 부산", "부산", "부산 부산진구 가야대로 772", 35.157426, 129.056366, [.voucher]),

        hotel("westin-busan", "웨스틴 조선 부산", "부산", "부산 해운대구 동백로 67", 35.156400, 129.152200, [.voucher, .valet, .bmg, .marriott], [
            dining("wjb-camellia", "까밀리아", "뷔페", "호텔 안", bmg: "6만원 이상 3만원 할인"),
            dining("wjb-shovel", "셔블", "한식", "호텔 안", bmg: "6만원 이상 3만원 할인"),
            dining("wjb-okims", "오킴스", "펍", "호텔 안", bmg: "6만원 이상 3만원 할인"),
            dining("wjb-panorama", "파노라마 라운지", "라운지", "호텔 안", bmg: "6만원 이상 3만원 할인"),
            dining("wjb-deli", "조선델리", "델리", "호텔 안", caution: "델리 소매는 바우처가 거절될 수 있습니다.")
        ]),

        hotel("paradise", "파라다이스 호텔 부산", "부산", "부산 해운대구 해운대해변로 296", 35.160204, 129.165207, [.voucher, .fhr, .bmg], [
            dining("paradise-scala", "라 스칼라", "이탈리안 그릴", "신관 2층", bmg: "6만원 이상 3만원 할인"),
            dining("paradise-sakae", "사까에", "일식", "본관 3층", bmg: "6만원 이상 3만원 할인")
        ], note: "FHR은 1660-3436. 호텔 다이닝은 이 두 곳 말고도 있을 수 있습니다."),

        hotel("park-hyatt-busan", "파크 하얏트 부산", "부산", "부산 해운대구 마린시티1로 51", 35.156523, 129.141852, [.voucher, .valet], [
            dining("phb-dining", "다이닝룸", "스테이크·시푸드", "32층"),
            dining("phb-living", "리빙룸", "이탈리안", "31층"),
            dining("phb-bar", "리빙룸 바", "바", "31층"),
            dining("phb-lounge", "라운지", "라운지", "30층"),
            dining("phb-patisserie", "파티세리", "베이커리", "1층", caution: "델리 소매는 바우처가 거절될 수 있습니다.")
        ]),

        hotel("lotte-ulsan", "롯데호텔 울산", "울산", "울산", 35.538574, 129.338009, [.voucher]),

        hotel("jw-jeju", "JW 메리어트 제주 리조트 & 스파", "제주", "제주 서귀포", 33.244070, 126.538928, [.voucher, .fhr, .marriott], [], note: "FHR은 1660-3436. 식음 이름은 리조트에 확인한 뒤 기록합니다."),

        hotel("josun-jeju", "그랜드 조선 제주", "제주", "제주 서귀포 중문", 33.250366, 126.409920, [.voucher, .valet, .bmg], [
            dining("gjj-aria", "아리아", "다이닝", "호텔 안", bmg: "6만원 이상 3만원 할인")
        ], note: "Edition2 Be My Guest에 아리아가 있습니다. 다른 직영 식음도 바우처가 될 수 있습니다."),

        hotel("grand-hyatt-jeju", "그랜드 하얏트 제주", "제주", "제주 제주시", 33.485368, 126.481498, [.voucher]),

        hotel("lotte-jeju", "롯데호텔 제주", "제주", "제주 서귀포 중문", 33.248550, 126.410641, [.voucher]),

        hotel("parnas-jeju", "파르나스 호텔 제주", "제주", "제주 서귀포 중문관광로72번길 100", 33.244640, 126.405841, [.voucher, .bmg], [
            dining("parnas-confetti", "콘페티", "다이닝", "호텔 안", bmg: "6만원 이상 3만원 할인")
        ], note: "Edition2 Be My Guest에 콘페티가 있습니다. 다른 직영 식음도 바우처가 될 수 있습니다."),

        hotel("podo", "포도호텔", "제주", "제주", 33.317862, 126.387421, [.voucher]),

        hotel("haevichi", "해비치 호텔 & 리조트 제주", "제주", "제주 서귀포 표선", 33.322418, 126.845070, [.voucher])
    ]

    static let merchants: [OtherMerchant] = [
        OtherMerchant(id: "shilla-seoul", name: "신라면세점 서울점", group: "면세", detail: "오프라인. 인터넷 면세점 제외. 명품·담배·주류는 제한될 수 있습니다.", acceptsTravelSlip: true, acceptsFashionSlip: false),
        OtherMerchant(id: "shilla-jeju", name: "신라면세점 제주점", group: "면세", detail: "오프라인.", acceptsTravelSlip: true, acceptsFashionSlip: false),
        OtherMerchant(id: "shilla-icn", name: "신라면세점 인천공항점", group: "면세", detail: "오프라인.", acceptsTravelSlip: true, acceptsFashionSlip: false),
        OtherMerchant(id: "hyundaitravel", name: "더현대트래블", group: "여행", detail: "국제선 순수 항공요금과 국내외 호텔. 국내선, 유류할증료·세금, 가격비교 경유 결제, 간편결제는 제외.", acceptsTravelSlip: true, acceptsFashionSlip: false),
        OtherMerchant(id: "margiela", name: "메종 마르지엘라 한남", group: "쇼핑", detail: "20만원·10만원권.", acceptsTravelSlip: true, acceptsFashionSlip: false),
        OtherMerchant(id: "bang", name: "뱅앤올룹슨 압구정", group: "쇼핑", detail: "20만원·10만원권.", acceptsTravelSlip: true, acceptsFashionSlip: false),
        OtherMerchant(id: "casetify-dosan", name: "케이스티파이 도산", group: "쇼핑", detail: "20만원·10만원권.", acceptsTravelSlip: true, acceptsFashionSlip: false),
        OtherMerchant(id: "casetify-seongsu", name: "케이스티파이 성수", group: "쇼핑", detail: "20만원·10만원권.", acceptsTravelSlip: true, acceptsFashionSlip: false),
        OtherMerchant(id: "innomessa-yangjae", name: "이노메싸 양재 본점", group: "쇼핑", detail: "20만원·10만원권.", acceptsTravelSlip: true, acceptsFashionSlip: false),
        OtherMerchant(id: "innomessa-jeju", name: "이노메싸 제주", group: "쇼핑", detail: "20만원·10만원권.", acceptsTravelSlip: true, acceptsFashionSlip: false),
        OtherMerchant(id: "tino5", name: "티노파이브", group: "쇼핑", detail: "20만원권은 100만원 이상, 10만원권은 50만원 이상.", acceptsTravelSlip: true, acceptsFashionSlip: false),
        OtherMerchant(id: "oliveyoung", name: "올리브영 기프트카드", group: "쇼핑", detail: "기프트카드 구매·충전. 바우처 자동 사용. 일부 매장 제외.", acceptsTravelSlip: true, acceptsFashionSlip: false),
        OtherMerchant(id: "muui", name: "무이 청담", group: "패션", detail: "5만원권은 결제 20만원 이상.", acceptsTravelSlip: false, acceptsFashionSlip: true),
        OtherMerchant(id: "th-seongsu", name: "톰그레이하운드 성수", group: "패션", detail: "5만원권은 결제 20만원 이상.", acceptsTravelSlip: false, acceptsFashionSlip: true),
        OtherMerchant(id: "th-dosan", name: "톰그레이하운드 도산 다운스테어즈", group: "패션", detail: "5만원권은 결제 20만원 이상.", acceptsTravelSlip: false, acceptsFashionSlip: true),
        OtherMerchant(id: "handsome", name: "더한섬닷컴", group: "패션", detail: "5만원권은 결제 30만원 이상. 간편결제 제외.", acceptsTravelSlip: false, acceptsFashionSlip: true),
        OtherMerchant(id: "samsonite", name: "쌤소나이트 온라인몰", group: "패션", detail: "5만원권. 간편결제 제외.", acceptsTravelSlip: false, acceptsFashionSlip: true),
        OtherMerchant(id: "empty-seongsu", name: "무신사 엠프티 성수", group: "패션", detail: "결제 20만원 이상, 1인 1일 1회.", acceptsTravelSlip: false, acceptsFashionSlip: true),
        OtherMerchant(id: "empty-apgujeong", name: "무신사 엠프티 압구정 베이스먼트", group: "패션", detail: "결제 20만원 이상, 1인 1일 1회.", acceptsTravelSlip: false, acceptsFashionSlip: true),
        OtherMerchant(id: "sulwhasoo", name: "북촌 설화수의 집", group: "패션", detail: "결제 10만원 이상 1매.", acceptsTravelSlip: false, acceptsFashionSlip: true),
        OtherMerchant(id: "naver", name: "네이버 멤버십", group: "멤버십", detail: "연간 멤버십, 4만원 이상. 5만원권 자동 사용.", acceptsTravelSlip: false, acceptsFashionSlip: true),
        OtherMerchant(id: "costco", name: "코스트코 멤버십", group: "멤버십", detail: "오프라인 연간 멤버십, 4만원 이상.", acceptsTravelSlip: false, acceptsFashionSlip: true)
    ]

    static var cities: [String] {
        var seen: [String] = []
        for hotel in hotels where !seen.contains(hotel.city) {
            seen.append(hotel.city)
        }
        return seen
    }

    static func hotel(_ id: String) -> VoucherHotel? {
        hotels.first { $0.id == id }
    }

    static func merchant(_ id: String) -> OtherMerchant? {
        merchants.first { $0.id == id }
    }

    static let loyaltyRows: [LoyaltyRow] = [
        LoyaltyRow(title: "포인트", hilton: "기본의 80% 추가", marriott: "25% 추가", radisson: "Discount Booster를 켜면 적립이 줄고 숙박 할인이 커짐"),
        LoyaltyRow(title: "업그레이드", hilton: "가능 시, 이그제큐티브 플로어까지. 스위트는 약속되지 않음", marriott: "가능 시 전망·고층·코너. 리츠 클럽 객실은 제외", radisson: "가능 시"),
        LoyaltyRow(title: "식사", hilton: "한국 등 미국 밖 선택 브랜드는 보통 2인 컨티넨탈 조식. 일부 브랜드는 식음 크레딧", marriott: "조식 없음. 웰컴은 브랜드별 250 또는 500포인트", radisson: "무료 조식은 VIP. 프리미엄은 업그레이드와 할인"),
        LoyaltyRow(title: "라운지", hilton: "등급 혜택이 아님. 이그제큐티브 객실로 올라간 경우만", marriott: "없음. 플래티넘부터", radisson: "프리미엄 기본 혜택이 아님"),
        LoyaltyRow(title: "레이트 체크아웃", hilton: "요청, 가능 시", marriott: "오후 2시까지, 가능 시", radisson: "호텔 약관"),
        LoyaltyRow(title: "빠지는 곳", hilton: "가든인, 햄프턴, 홈우드 등", marriott: "조식과 클럽 라운지", radisson: "VIP와 프리미엄을 섞지 않음")
    ]
}

struct LoyaltyRow: Identifiable {
    var id: String { title }
    let title: String
    let hilton: String
    let marriott: String
    let radisson: String
}

private func hotel(
    _ id: String,
    _ name: String,
    _ city: String,
    _ address: String,
    _ latitude: Double?,
    _ longitude: Double?,
    _ perks: [Perk],
    _ outlets: [DiningOutlet] = [],
    note: String? = nil
) -> VoucherHotel {
    let fallback = outlets.isEmpty
        ? "2026년 7월 바우처 안내는 이 호텔을 사용처로 적고 업장 이름은 적지 않았습니다. 직영 식음을 확인한 뒤 이름으로 기록하면 됩니다."
        : nil
    return VoucherHotel(
        id: id,
        name: name,
        city: city,
        address: address,
        latitude: latitude,
        longitude: longitude,
        perks: perks,
        outlets: outlets,
        outletNote: note ?? fallback
    )
}

private func dining(
    _ id: String,
    _ name: String,
    _ cuisine: String,
    _ floor: String,
    bmg: String? = nil,
    caution: String? = nil
) -> DiningOutlet {
    DiningOutlet(id: id, name: name, cuisine: cuisine, floor: floor, beMyGuest: bmg, caution: caution)
}
