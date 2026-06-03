import SwiftUI

enum letterStatus {
    case correct
    case wrongPlace
    case doesntExist
    case unknown
    
    var color: Color {
        switch self {
        case .correct: return .green
        case .wrongPlace: return .yellow
        case .doesntExist: return .gray
        case .unknown: return .white
        }
    }
}

struct Tries: Identifiable {
    var id: UUID = UUID()
    var word: String
    var status: [letterStatus]
}

extension String {
    subscript(i: Int) -> Character {
        return self[index(startIndex, offsetBy: i)]
    }
}
