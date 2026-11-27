import SwiftUI

struct GuessNumberView: View {
    @Binding var balance: Int
    @State private var secretNumber = Int.random(in: 1...10)
    @State private var guess = ""
    @State private var message = "Угадай число от 1 до 10"
    @State private var messageColor: Color = .white
    @State private var bet = 50
    
    // Для анимации монет
    @State private var coinAnimationText = ""
    @State private var coinAnimationColor: Color = .white
    @State private var showCoinAnimation = false
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [.black, .blue.opacity(0.7), .black],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 25) {
                Text("🎯 УГАДАЙ ЧИСЛО")
                    .font(.largeTitle.bold())
                    .foregroundColor(.cyan)
                    .shadow(color: .cyan.opacity(0.5), radius: 10)
                
                Text("Баланс: \(balance) 🪙")
                    .font(.title2.bold())
                    .foregroundColor(.white)
                    .overlay(alignment: .trailing) {
                        if showCoinAnimation {
                            Text(coinAnimationText)
                                .font(.system(size: 30, weight: .bold))
                                .foregroundColor(coinAnimationColor)
                                .offset(x: 80, y: -20)
                                .transition(.scale.combined(with: .opacity))
                        }
                    }
                
                Text(message)
                    .font(.title3.bold())
                    .foregroundColor(messageColor)
                    .multilineTextAlignment(.center)
                    .padding()
                
                TextField("Введите число 1-10", text: $guess)
                    .keyboardType(.numberPad)
                    .textFieldStyle(.roundedBorder)
                    .font(.title2)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 60)
                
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
                
                Button(action: play) {
                    Text("ИГРАТЬ (\(bet) 🪙)")
                        .font(.title2.bold())
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            LinearGradient(colors: [.cyan, .blue],
                                           startPoint: .leading,
                                           endPoint: .trailing)
                        )
                        .cornerRadius(15)
                }
                .disabled(balance < bet || guess.isEmpty)
                .padding(.horizontal)
                .opacity(balance < bet ? 0.5 : 1)
                
                Spacer()
            }
            .padding(.top, 40)
        }
    }
    
    func play() {
        guard let number = Int(guess), (1...10).contains(number), balance >= bet else {
            message = "Введите корректное число!"
            messageColor = .orange
            return
        }
        
        // СПИСАНИЕ
        balance -= bet
        showCoinAnim(text: "-\(bet)", color: .red)
        
        if number == secretNumber {
            let win = bet * 5
            balance += win
            message = "🎉 ВЕРНО! Число было \(secretNumber). +\(win) 🪙"
            messageColor = .green
            showCoinAnim(text: "+\(win)", color: .green)
        } else {
            let hint = number < secretNumber ? "больше" : "меньше"
            message = "❌ Мимо! Загаданное число \(hint). Правильно: \(secretNumber)"
            messageColor = .red
        }
        
        secretNumber = Int.random(in: 1...10)
        guess = ""
    }
    
    func showCoinAnim(text: String, color: Color) {
        coinAnimationText = text
        coinAnimationColor = color
        withAnimation(.spring()) {
            showCoinAnimation = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation(.easeOut) {
                showCoinAnimation = false
            }
        }
    }
}

#Preview {
    GuessNumberView(balance: .constant(1000))
}
