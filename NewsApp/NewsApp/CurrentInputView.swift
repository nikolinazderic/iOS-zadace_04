import SwiftUI

struct CurrentInputView: View {
    @Binding var text: String
    
    var body: some View {
        HStack(spacing: 10) {
            ForEach(0..<5) { i in
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.gray.opacity(0.5), lineWidth: 2)
                        .frame(width: 60, height: 60)
                    
                    if i < text.count {
                        Text(String(text[i]))
                            .font(.system(size: 28, weight: .bold))
                    }
                }
                .onTapGesture {
                    if i < text.count {
                        var temp = Array(text)
                        temp.remove(at: i)
                        text = String(temp)
                    }
                }
            }
        }
    }
}
