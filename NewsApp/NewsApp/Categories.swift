import SwiftUI

enum Category: Equatable, Hashable, Codable {
    case tech
    case sport(subcategory: SportsSubcategory)
    case lifestyle
    case politics
    case science
    case top
    case world
    case unknown

    var displayName: String {
        switch self {
        case .tech: return "Tehnologija"
        case .sport(let sub): return "Sport – \(sub.displayName)"
        case .lifestyle: return "Lifestyle"
        case .politics: return "Politika"
        case .science: return "Znanost"
        case .top: return "Top"
        case .world: return "Svijet"
        case .unknown: return "Neodređeno"
        }
    }

    var color: Color {
        switch self {
        case .tech: return Color("plava")
        case .sport: return Color("zuta")
        case .lifestyle: return Color("roza")
        case .politics: return Color("ljubicasta")
        case .science: return Color("zelena")
        case .top: return .cyan
        case .world: return .orange
        case .unknown: return .gray
        }
    }
}

enum SportsSubcategory: Equatable, Codable {
    case nogomet
    case košarka
    case tenis
    case formula1

    var displayName: String {
        switch self {
        case .nogomet: return "Nogomet"
        case .košarka: return "Košarka"
        case .tenis: return "Tenis"
        case .formula1: return "Formula 1"
        }
    }
}
