import SwiftUI

struct WordleView: View {
    @Environment(AuthService.self) private var authService
    @State private var game = WordleAlg()
    @FocusState private var keyboardActive: Bool
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(spacing: 12) {
                            ForEach(game.tries) { try1 in
                                LineView(word: try1.word, status: try1.status)
                            }
                            
                            if !game.isFinished {
                                CurrentInputView(text: $game.now)
                                    .id("trenutni-\(game.tries.count)")
                            }
                        }
                        .padding(.top, 20)
                    }
                    .onChange(of: game.tries.count) {
                        proxy.scrollTo("trenutni", anchor: .bottom)
                    }
                }
                
                
                HStack {
                    TextField("", text: $game.now)
                        .focused($keyboardActive)
                        .frame(width: 0, height: 0)
                        .textCase(.uppercase)
                    
                    Text("Pokušaj...")
                        .font(.caption).foregroundStyle(.secondary)
                        .onTapGesture { keyboardActive = true }
                    
                    Spacer()
                    
                    Button(action: { game.check() }) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 40))
                            .foregroundStyle(game.now.count == 5 ? .green : .gray)
                    }
                    .disabled(game.now.count != 5)
                }
                .padding()
            }
            .navigationTitle("Wordle")
            .onAppear { keyboardActive = true }
            .alert("Bravo!", isPresented: $game.isFinished) {
                Button("Nova game") {
                    if let token = authService.token {
                        Task {
                            await game.fetchNewWord(token: token)
                        }
                    }
                }
            } message: {
                Text("Pogodili ste riječ: \(game.solution)")
            }
            .task {
                if let token = authService.token {
                    await game.fetchNewWord(token: token)
                }
            }
        }
    }
}

struct LineView: View {
    var word: String
    var status: [letterStatus]
    
    @State private var revealed: [Bool] = Array(repeating: false, count: 5)
    
    var body: some View {
        HStack(spacing: 10) {
            ForEach(0..<5) { i in
                let wordArray = Array(word)
                let letter = wordArray.count > i ? String(wordArray[i]) : ""
                
                Text(letter)
                    .font(.system(size: 28, weight: .bold))
                    .frame(width: 60, height: 60)
                    .background(revealed[i] ? status[i].color : Color(.systemBackground))
                    .foregroundColor(revealed[i] && status[i] != .unknown ? .white : .black)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.gray.opacity(0.2), lineWidth: 2)
                    )
                    .rotation3DEffect(
                        .degrees(revealed[i] ? 0 : 90),
                        axis: (x: 1, y: 0, z: 0)
                    )
                    .animation(
                        .easeInOut(duration: 0.4).delay(Double(i) * 0.3),
                        value: revealed[i]
                    )
            }
        }
        .onAppear {
            guard status.contains(where: { $0 != .unknown }) else { return }
            revealed = Array(repeating: true, count: 5)
        }
    }
}

#Preview {
    WordleView().environment(AuthService())
}
