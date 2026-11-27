import SwiftUI

struct WheelView: View {
    @Binding var balance: Int
    @State private var bet = 50
    @State private var rotation: Double = 0
    @State private var spinning = false
    @State private var message = "Испытай удачу!"
    @State private var messageColor: Color = .white
    
    // Сектора: (множитель, цвет, текст)
    let segments: [(multiplier: Double, color: Color, label: String)] = [
        (2.0, .green, "x2"),
        (0.0, .red, "x0"),
        (1.5, .blue, "x1.5"),
        (0.5, .gray, "x0.5"),
        (5.0, .purple, "x5"),
        (0.0, .red, "x0"),
        (3.0, .orange, "x3"),
        (0.5, .gray, "x0.5")
    ]
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [.black, .red.opacity(0.6), .black],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 30) {
                Text("🎡 КОЛЕСО ФОРТУНЫ")
                    .font(.largeTitle.bold())
                    .foregroundColor(.red)
                    .shadow(color: .red.opacity(0.5), radius: 10)
                
                Text("Баланс: \(balance) 🪙")
                    .font(.title2.bold())
                    .foregroundColor(.white)
                
                // Колесо и указатель
                ZStack {
                    // Вращающаяся часть (колесо)
                    ZStack {
                        ForEach(0..<segments.count, id: \.self) { index in
                            WheelSegment(
                                startAngle: Angle(degrees: Double(index) * (360.0 / Double(segments.count))),
                                endAngle: Angle(degrees: Double(index + 1) * (360.0 / Double(segments.count))),
                                color: segments[index].color,
                                label: segments[index].label
                            )
                        }
                        Circle()
                            .fill(Color.black)
                            .frame(width: 80, height: 80)
                            .overlay(Circle().stroke(Color.yellow, lineWidth: 4))
                    }
                    .rotationEffect(.degrees(rotation))
                    .animation(.easeOut(duration: 3.0), value: rotation)
                    
                    // Неподвижный указатель
                    Triangle()
                        .fill(Color.yellow)
                        .frame(width: 30, height: 40)
                        .offset(y: -170)
                        .shadow(radius: 5)
                }
                .frame(width: 300, height: 300)
                
                Text(message)
                    .font(.title3.bold())
                    .foregroundColor(messageColor)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                HStack {
                    Text("Ставка:")
                        .foregroundColor(.white)
                    Picker("Ставка", selection: $bet) {
                        ForEach([10, 25, 50, 100, 250], id: \.self) { value in
                            Text("\(value)").tag(value)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                .padding(.horizontal)
                
                Button(action: spinWheel) {
                    Text(spinning ? "Крутится..." : "КРУТИТЬ (\(bet) 🪙)")
                        .font(.title2.bold())
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            LinearGradient(colors: [.yellow, .orange],
                                           startPoint: .leading,
                                           endPoint: .trailing)
                        )
                        .cornerRadius(15)
                }
                .disabled(spinning || balance < bet)
                .padding(.horizontal)
                .opacity(balance < bet ? 0.5 : 1)
            }
        }
    }
    
    func spinWheel() {
        guard balance >= bet, !spinning else { return }
        
        // Списываем ставку
        balance -= bet
        spinning = true
        message = "Крутится..."
        messageColor = .white
        
        // Выбираем случайный индекс сектора (от 0 до 7)
        let winningIndex = Int.random(in: 0..<segments.count)
        
        // Высчитываем нужный угол поворота, чтобы этот сектор оказался под указателем (сверху)
        // Каждый сектор = 45 градусов.
        // Чтобы сектор встал наверх, нужно повернуть колесо против часовой стрелки на его середину.
        let segmentAngle = 360.0 / Double(segments.count)
        let targetAngle = 360.0 - (Double(winningIndex) * segmentAngle + segmentAngle / 2)
        
        // Делаем 5 полных оборотов + нужный угол
        let extraTurns = Double.random(in: 5...8) * 360
        
        // Учитываем текущий угол, чтобы колесо крутилось только вперед
        let currentRemainder = rotation.truncatingRemainder(dividingBy: 360)
        let angleToAdd = extraTurns + targetAngle - currentRemainder
        
        rotation += angleToAdd
        
        // Ждем окончания анимации (3 секунды) и начисляем выигрыш
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            spinning = false
            calculateWin(winningIndex: winningIndex)
        }
    }
    
    func calculateWin(winningIndex: Int) {
        let multiplier = segments[winningIndex].multiplier
        let winAmount = Int(Double(bet) * multiplier)
        
        if multiplier > 1 {
            balance += winAmount
            message = "🎉 Выигрыш x\(multiplier)! +\(winAmount) 🪙"
            messageColor = .green
        } else if multiplier == 1.5 {
            balance += winAmount
            message = "Неплохо! x1.5, +\(winAmount) 🪙"
            messageColor = .yellow
        } else if multiplier < 1 && multiplier > 0 {
            balance += winAmount
            message = "Малый выигрыш x\(multiplier). +\(winAmount) 🪙"
            messageColor = .gray
        } else {
            message = "❌ Не повезло... Выпал x0"
            messageColor = .red
        }
    }
}

// Форма сектора колеса
struct WheelSegment: View {
    let startAngle: Angle
    let endAngle: Angle
    let color: Color
    let label: String
    
    var body: some View {
        ZStack {
            Path { path in
                let center = CGPoint(x: 150, y: 150)
                path.move(to: center)
                path.addArc(center: center,
                            radius: 150,
                            startAngle: startAngle,
                            endAngle: endAngle,
                            clockwise: false)
                path.closeSubpath()
            }
            .fill(color)
            .overlay(
                Path { path in
                    let center = CGPoint(x: 150, y: 150)
                    path.move(to: center)
                    path.addArc(center: center,
                                radius: 150,
                                startAngle: startAngle,
                                endAngle: endAngle,
                                clockwise: false)
                    path.closeSubpath()
                }
                .stroke(Color.black, lineWidth: 2)
            )
            
            Text(label)
                .font(.headline.bold())
                .foregroundColor(.white)
                .rotationEffect(startAngle + Angle(degrees: (360.0 / 8.0) / 2))
                .offset(
                    x: cos(CGFloat((startAngle + endAngle).radians / 2)) * 100,
                    y: sin(CGFloat((startAngle + endAngle).radians / 2)) * 100
                )
        }
    }
}

// Треугольник для указателя
struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.closeSubpath()
        return path
    }
}

#Preview {
    WheelView(balance: .constant(1000))
}
