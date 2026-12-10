import SwiftUI

struct ContentView: View {
    @State private var count = 0

    var body: some View {
        VStack(spacing: 24) {
            Text("Salom, iPhone!")
                .font(.largeTitle.bold())

            Text("Hisob: \(count)")
                .font(.title2)
                .monospacedDigit()

            Button("Qo'shish") {
                count += 1
            }
            .buttonStyle(.borderedProminent)

            Button("Tozalash") {
                count = 0
            }
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
