import Foundation

enum FurnitureCategory: String, CaseIterable {
    case furniture, wallpaper, flooring, rug, decor

    var label: String {
        switch self {
        case .furniture: "가구"
        case .wallpaper: "벽지"
        case .flooring: "바닥재"
        case .rug: "러그"
        case .decor: "장식"
        }
    }
}

enum FurnitureKind: String, CaseIterable {
    case wall, floor
    case bed, desk, shelf, chair, sofa
    case rugRound, rugSquare
    case plant, frame, lamp, flowerCushion

    static var catalog: [Self] { allCases.filter { $0 != .flowerCushion } }

    var label: String {
        switch self {
        case .wall: "벽지"
        case .floor: "바닥재"
        case .bed: "침대"
        case .desk: "책상"
        case .shelf: "선반"
        case .chair: "의자"
        case .sofa: "소파"
        case .rugRound: "원형 러그"
        case .rugSquare: "사각 러그"
        case .plant: "화분"
        case .frame: "액자"
        case .lamp: "조명"
        case .flowerCushion: "꽃 쿠션"
        }
    }

    var category: FurnitureCategory {
        switch self {
        case .wall: .wallpaper
        case .floor: .flooring
        case .bed, .desk, .shelf, .chair, .sofa: .furniture
        case .rugRound, .rugSquare: .rug
        case .plant, .frame, .lamp, .flowerCushion: .decor
        }
    }

    var symbol: String {
        switch self {
        case .wall: "square.split.bottomrightquarter"
        case .floor: "square.grid.3x3"
        case .bed: "bed.double"
        case .desk: "table.furniture"
        case .shelf: "books.vertical"
        case .chair: "chair"
        case .sofa: "sofa"
        case .rugRound: "circle.dashed"
        case .rugSquare: "rectangle.dashed"
        case .plant: "leaf"
        case .frame: "photo.artframe"
        case .lamp: "lamp.floor"
        case .flowerCushion: "camera.macro"
        }
    }

    /// 나중에 넣을 USDZ 파일 이름. Resources에 이 이름의 모델이 있으면 내장 3D 모델 대신 쓴다.
    var assetName: String { rawValue }

    var defaultColorName: String {
        switch self {
        case .wall: CozyRoomPalette.ivory
        case .floor: CozyRoomPalette.floorMint
        case .bed: AppColor.furniture.bedKind
        case .plant: CozyRoomPalette.mint
        case .desk, .chair: CozyRoomPalette.peach
        case .shelf, .frame: CozyRoomPalette.wood
        case .sofa: CozyRoomPalette.blush
        case .rugRound, .rugSquare, .lamp: CozyRoomPalette.cream
        case .flowerCushion: CozyRoomPalette.softMint
        }
    }

    /// 가로(x), 높이(y), 깊이(z). 단위는 m.
    var size: SIMD3<Float> {
        switch self {
        case .wall: [2, 1.55, 2]
        case .floor: [2, 0.145, 2]
        case .bed: [0.85, 0.75, 1.30]
        case .desk: [0.72, 0.705, 0.48]
        case .shelf: [0.602, 0.217, 0.142]
        case .chair: [0.35, 0.55, 0.35]
        case .sofa: [0.80, 0.50, 0.62]
        case .rugRound: [1.32, 0.01, 0.79]
        case .rugSquare: [0.9, 0.011, 0.6]
        case .plant: [0.208, 0.528, 0.208]
        case .frame: [0.32, 0.40, 0.025]
        case .lamp: [0.16, 0.268, 0.16]
        case .flowerCushion: [0.25, 0.10, 0.25]
        }
    }

    /// 사진이 붙는 면의 가로 / 세로 비율. 사진을 프레임에 맞출 때 쓴다.
    var photoAspect: Float {
        switch self {
        case .wall: size.z / size.y
        case .floor, .desk, .sofa, .rugRound, .rugSquare: size.x / size.z
        case .bed: size.x / size.z
        case .chair: 1.5
        case .frame: (size.x * 0.76) / (size.y * 0.77)
        case .shelf, .plant, .lamp, .flowerCushion: size.x / size.y
        }
    }

    /// 가구 윗면의 물리적 높이. 인형 배치 가능 여부는 allowsDollPlacement로 판단한다.
    var seatHeight: Float? {
        switch self {
        case .bed: 0.39
        case .desk: 0.47
        case .shelf: nil
        case .chair: 0.227
        case .sofa: 0.16
        case .rugRound, .rugSquare: 0.01
        default: nil
        }
    }

    /// Sofa seats are reserved for its activity; only the bed also accepts manual placement.
    var hasHomeInteraction: Bool { [.bed, .desk, .wall, .frame, .sofa].contains(self) }
    var allowsDollPlacement: Bool { self == .bed || (seatHeight != nil && !hasHomeInteraction) }

    var isMovable: Bool { self != .wall && self != .floor }

    /// 벽에 걸리는 가구(액자·선반). 바닥이 아니라 벽면을 따라 옮긴다.
    var hangsOnWall: Bool { self == .frame || self == .shelf }

    /// 벽에 걸릴 때 아래쪽 끝의 높이
    var hangingHeight: Float { self == .shelf ? 0.49 : 0.654 }

    /// 러그는 다른 가구와 겹쳐 놓을 수 있다.
    var blocksFloor: Bool { isMovable && self != .flowerCushion && category != .rug && !hangsOnWall }
}
