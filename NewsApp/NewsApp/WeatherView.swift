import SwiftUI

struct WeatherView:View {
    @State var isSunny = true
    @State var sunnyRayRadius = 100.0
    @State var sunGlow = 1.0
    @State var temp = 26
    var cloud: some View {
        Image(systemName: "cloud.fill")
            .resizable()
            .scaledToFit()
            .frame(width: 150)
            .foregroundColor(.white)
            .shadow(radius: 7)
            .blur(radius: 1)
    }

    var body: some View {
        VStack {
            ZStack {
                Group {
                    cloud.offset(x: -50, y: -40)
                    cloud.offset(x: 50, y: -60)
                }
                .offset(x: isSunny ? -400 : 0)
                .animation(.easeInOut(duration: 0.7),value: isSunny)
                ZStack {
                    WavySunRays(radius: sunnyRayRadius)
                        .fill(Color.yellow.opacity(isSunny ? 1 : 0.5))
                        .animation(.easeInOut(duration: 0.7), value: isSunny)
                        .frame(width: 200, height: 200)
                        .onAppear {
                            withAnimation(
                                .spring(duration: 1.2)
                                .repeatForever(autoreverses: true)
                            ) {
                                sunnyRayRadius = 112
                            }
                        }
                    Circle()
                        .fill(Color.yellow)
                        .frame(width: 120, height: 120)
                        .shadow(radius: 10)
                        .blur(radius: 1)
                }
                Group {
                    cloud.offset(x: -40, y: 40)
                    cloud.offset(x: 60, y: 60)
                }
                .offset(x: isSunny ? 400 : 0)
                .animation(.easeInOut(duration: 0.7), value: isSunny)
            }
            .scaleEffect(sunGlow)
            .animation(
                .easeInOut(duration: 1.2)
                .repeatForever(autoreverses: true)
                , value: sunGlow
            )
            
            .onTapGesture {
                isSunny.toggle()
                temp=isSunny ? 26 : 17
            }
            .onAppear {
                sunGlow = 1.12
            }
            Text("Zagreb")
                .foregroundStyle(Color.white)
                .font(.system(size: 70, weight: .black, design: .rounded))
                .padding(0)
            Text("\(temp)°")
                .foregroundStyle(Color.white)
                .font(.system(size: 60, weight: .black, design: .rounded))
                .padding(10)
                .contentTransition(.interpolate)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(isSunny ? .blue : .gray.opacity(0.5))
        .animation(.easeInOut(duration: 0.7), value: isSunny)
        .ignoresSafeArea(edges: .all)
    }
}

@Animatable
struct WavySunRays: Shape {
    var radius: CGFloat
    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        var path = Path()
        let steps = 100
        for i in 0...steps {
            let angle = Double(i) / Double(steps) * 2 * Double.pi
            let wave = sin(Double(12) * angle) * Double(20)
            let x = center.x + CGFloat(cos(angle) * (Double(radius) + wave))
            let y = center.y + CGFloat(sin(angle) * (Double(radius) + wave))
            if i == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
        }
        path.closeSubpath()
        return path
    }
}


#Preview {
    WeatherView()
}
