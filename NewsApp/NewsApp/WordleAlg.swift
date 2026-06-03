import SwiftUI
import Observation

@Observable
class WordleAlg {
    var solution: String = ""
    var tries: [Tries] = []
    var now: String = ""
    var isFinished: Bool = false
    

    static let possibleWords = ["MATER", "SWIFT", "VATRA", "MAČKA", "PAPIR", "KOTRA", "IZVOR"]
    
    init() {
        resetLocal()
    }
    
    func resetLocal() {
        solution = WordleAlg.possibleWords.randomElement() ?? "MATER"
        tries.removeAll()
        isFinished = false
        now = ""
    }
    
    func fetchNewWord(token: String) async {
        let urlString = "https://ios-vjestina.flabbergast.com/wordle"
        guard let url = URL(string: urlString) else { return }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        do{
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse, (200..<300).contains(httpResponse.statusCode) else {
                print("Greška, mreža ne radi!")
                self.resetLocal()
                return
            }
            
            if let serverWord = String(data: data, encoding: .utf8){
                let finalWord = serverWord.uppercased()
                
                if finalWord.count != 5 {
                    self.resetLocal()
                    print("Greška: Riječi nemaju točno 5 znakova! Input: \(finalWord.count)")
                }
                self.solution = finalWord
                self.tries.removeAll()
                self.isFinished = false
                self.now = ""
            } else {
                print("Nisu dekodirani podatci s poslužitelja!")
                self.resetLocal()
            }
        } catch {
            print("Greška u povezivanju!")
            self.resetLocal()
        }
        
    }
    
    func check() {
        let input = now.uppercased()
        let inputLetters = Array(input)
        let solutionLetters = Array(solution)
        var statuses: [letterStatus] = []
        
        guard inputLetters.count == 5 && solutionLetters.count == 5 else {
            print("Greška: Riječi nemaju točno 5 znakova! Input: \(inputLetters.count), Solution: \(solutionLetters.count)")
            return
            }
        

        for i in 0..<5 {
            let letter = inputLetters[i]
            if letter == solutionLetters[i] {
                statuses.append(.correct)
            } else if solutionLetters.contains(letter) {
                statuses.append(.wrongPlace)
            } else {
                statuses.append(.doesntExist)
            }
        }
        
        let newTry = Tries(word: input, status: statuses)
        tries.append(newTry)
        
        if input == solution {
            isFinished = true
        }
        now = ""
    }
}
