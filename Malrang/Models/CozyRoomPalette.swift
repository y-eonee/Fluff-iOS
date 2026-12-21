import Foundation

/// Mint accents follow DESIGN.md; warm furniture colors retain the room's original materials.
enum CozyRoomPalette {
    static let mint = AppColor.palette.mint
    static let floorMint = AppColor.palette.floorMint
    static let softMint = AppColor.palette.softMint
    static let ivory = AppColor.palette.ivory
    static let surface = AppColor.palette.surface
    static let border = AppColor.palette.border
    static let wood = AppColor.palette.wood
    static let detail = AppColor.palette.detail
    static let cream = AppColor.palette.cream
    static let peach = AppColor.palette.peach
    static let blush = AppColor.palette.blush
    static let lavender = AppColor.palette.lavender

    static func color(for name: String, kind: FurnitureKind, fallback: String) -> String {
        let part = name.replacingOccurrences(of: ".pile", with: "")
        let base = [mint, floorMint, softMint, ivory, surface, border, wood, detail, cream, peach, blush, lavender].contains(fallback)
            ? fallback : kind.defaultColorName
        switch kind {
        case .wall:
            if part.hasPrefix("window.") || part.hasPrefix("skirting.") { return wood }
            if part == "wall.back" { return ivory }
            if part.hasPrefix("wall.stripe.") { return floorMint }
            return ivory
        case .floor:
            return part == "floor.tile" ? base : floorMint
        case .bed:
            switch part {
            case "frame", "headboard", "leg", "leg.foot": return wood
            case "duvet.fold", "duvet.fold.drape": return softMint
            case "mattress": return cream
            case "pillow": return surface
            default: return base
            }
        case .desk:
            switch part {
            case "leg", "leg.foot": return wood
            case "notebook.lower.cover": return lavender
            case "notebook.cover": return blush
            case "pencil.cup": return mint
            case "notebook.pages": return cream
            case "pencil": return detail
            default: return base
            }
        case .chair:
            return part == "leg" || part == "leg.foot" ? wood : base
        case .rugRound, .rugSquare: return base
        case .sofa, .flowerCushion:
            if part == "flower.petal" { return kind == .sofa ? cream : base }
            return part == "flower.center" ? peach : base
        case .shelf:
            if part == "book.cover" || part == "book.spine" {
                // Keep a small mix of book colors on both baked and procedural models.
                if ["#B8B1DA", "#C4BADF"].contains(fallback) { return lavender }
                if ["#E9AAB8", "#E8BECD"].contains(fallback) { return blush }
                return base
            }
            if part.contains("leaf") { return mint }
            if part == "plant.bud" || part == "shelf.flower" { return blush }
            if part == "book.pages" || part == "pot" { return cream }
            if part == "book.detail" || part == "shelf.flower.center" { return peach }
            return base
        case .plant:
            if part == "pot" { return peach }
            return part == "stem" ? detail : base
        case .frame:
            if part == "mat" { return surface }
            return part.hasPrefix("heart") || part.isEmpty ? softMint : base
        case .lamp:
            if part == "base" { return mint }
            return part == "stem" ? wood : base
        }
    }
}
