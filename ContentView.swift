import SwiftUI

struct ContentView: View {
    @State private var balance: Int = 1000
    @State private var selectedTab = 0
    @State private var dailyBonusClaimed = false
    
    var body: some View {
        TabView(selection: $selectedTab) {
            SlotMachineView(balance: $balance)
                .tabItem {
                    Label("Слоты", systemImage: "dice.fill")
                }
                .tag(0)
            
            GuessNumberView(balance: $balance)
                .tabItem {
                    Label("Угадай число", systemImage: "number.circle.fill")
                }
                .tag(1)
            
            // НОВАЯ ВКЛАДКА
            WheelView(balance: $balance)
                .tabItem {
                    Label("Колесо", systemImage: "circle.circle.fill")
                }
                .tag(2)
        }
        .tint(.yellow)
        .overlay(alignment: .top) {
            if balance < 50 && !dailyBonusClaimed {
                Button(action: {
                    balance += 100
                    dailyBonusClaimed = true
                }) {
                    Text("🎁 Получить бонус +100 🪙")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .background(Color.green)
                        .cornerRadius(20)
                        .shadow(radius: 5)
                }
                .padding(.top, 50)
                .transition(.move(edge: .top).combined(with: .opacity))
                .animation(.spring(), value: balance)
            }
        }
    }
}

#Preview {
    ContentView()
}
