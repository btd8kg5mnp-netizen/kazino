//
//  SlotMachineView.swift
//  kazino
//
//  Created by студент on 25/11/2026.
//

import SwiftUI

struct SlotMachineView: View {
    @Binding var balance: Int
    @State private var reels = ["🍒", "🍋", "🍊"]
    @State private var bet = 50
    @State private var spinning = false
    @State private var message = "Крутите барабаны!"
    @State private var messageColor: Color = .white
    
    let symbols = ["🍒", "🍋", "🍊", "🍇", "⭐️", "💎", "7️⃣"]
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [.black, .purple.opacity(0.7), .black],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 25) {
                Text("🎰 СЛОТ-МАШИНА")
                    .font(.largeTitle.bold())
                    .foregroundColor(.yellow)
                    .shadow(color: .yellow.opacity(0.5), radius: 10)
                
                Text("Баланс: \(balance) 🪙")
                    .font(.title2.bold())
                    .foregroundColor(.white)
                
                // Барабаны
                HStack(spacing: 12) {
                    ForEach(0..<3, id: \.self) { i in
                        Text(reels[i])
                            .font(.system(size: 65))
                            .frame(width: 90, height: 110)
                            .background(
                                RoundedRectangle(cornerRadius: 15)
                                    .fill(Color.white)
                                    .shadow(radius: 5)
                            )
                    }
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.red.opacity(0.6))
                        .shadow(radius: 10)
                )
                
                Text(message)
                    .font(.title3.bold())
                    .foregroundColor(messageColor)
                    .padding()
                
                // Ставка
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
                
                Button(action: spin) {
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
    
    func spin() {
        guard balance >= bet else { return }
        balance -= bet
        spinning = true
        message = "Крутим..."
        messageColor = .white
        
        // Анимация прокрутки
        var counter = 0
        Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { timer in
            reels = (0..<3).map { _ in symbols.randomElement()! }
            counter += 1
            if counter >= 15 {
                timer.invalidate()
                checkResult()
            }
        }
    }
    
    func checkResult() {
        spinning = false
        
        if reels[0] == reels[1] && reels[1] == reels[2] {
            let win = bet * 10
            balance += win
            message = "🎉 ДЖЕКПОТ! +\(win) 🪙"
            messageColor = .green
        } else if reels[0] == reels[1] || reels[1] == reels[2] || reels[0] == reels[2] {
            let win = bet * 2
            balance += win
            message = "Пара! +\(win) 🪙"
            messageColor = .yellow
        } else {
            message = "Повезёт в следующий раз 😢"
            messageColor = .red
        }
    }
}

#Preview {
    SlotMachineView(balance: .constant(1000))
}
