import SwiftUI

extension Color {
    static let ison = Color(red: 200 / 255, green: 4 / 255, blue: 17 / 255)
    static let isonDark = Color(red: 184 / 255, green: 0, blue: 9 / 255)
    static let key = Color(red: 214 / 255, green: 215 / 255, blue: 215 / 255)
    static let paper = Color(red: 246 / 255, green: 246 / 255, blue: 234 / 255)
}

@main
struct SYNAGMAisonApp: App {
    @StateObject private var player = IsonPlayer()
    var body: some Scene { WindowGroup { ContentView().environmentObject(player) } }
}

struct ContentView: View {
    @EnvironmentObject private var player: IsonPlayer

    var body: some View {
        VStack(spacing: 0) {
            header
            VStack(spacing: 10) {
                notes
                BasePicker()
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 12)
            .padding(.top, 12)
        }
        .background {
            Image("Manuscript").resizable().scaledToFill().ignoresSafeArea().accessibilityHidden(true)
        }
        .overlay(alignment: .bottom) {
            if let problem = player.problem {
                Text(problem).font(.subheadline).foregroundColor(.white)
                    .padding(.horizontal, 20).padding(.vertical, 12)
                    .background(Capsule().fill(Color(white: 0.2))).padding(.bottom, 110)
            }
        }
    }

    private var header: some View {
        HStack {
            Text("SYNAGMAison").font(.system(size: 20, weight: .medium)).accessibilityAddTraits(.isHeader)
            Spacer()
            Button { player.stop() } label: {
                Text("STOP").font(.system(size: 15, weight: .medium)).padding(.horizontal, 16).frame(height: 48).contentShape(Rectangle())
            }
            .accessibilityIdentifier("stop")
        }
        .foregroundColor(.white)
        .padding(.leading, 16)
        .frame(height: 56)
        .background(Color.ison)
        .background(Color.isonDark.ignoresSafeArea(edges: .top))
        .shadow(color: .black.opacity(0.35), radius: 3, y: 2)
        .zIndex(1)
    }

    private var notes: some View {
        VStack(spacing: 9) {
            ForEach(Note.all) { note in
                let on = player.note == note
                Button { player.play(note) } label: {
                    Text(note.label).font(.system(size: 16, weight: .bold))
                        .foregroundColor(on ? .white : .ison)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(RoundedRectangle(cornerRadius: 2).fill(on ? Color.ison : Color.key))
                        .shadow(color: .black.opacity(0.35), radius: 1, y: 1)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier(note.id)
                .accessibilityLabel(note.spoken)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
        .frame(width: 262)
        .frame(maxHeight: 580)
    }
}

struct BasePicker: View {
    @EnvironmentObject private var player: IsonPlayer

    var body: some View {
        HStack(spacing: 0) {
            radio(0).frame(width: 46)
            VStack(spacing: 0) {
                row(Array(1...5))
                row([-1, -2, -3, -4, -5])
            }
        }
        .frame(maxWidth: 360)
    }

    private func row(_ steps: [Int]) -> some View {
        HStack(spacing: 0) { ForEach(steps, id: \.self) { radio($0).frame(maxWidth: .infinity, alignment: .leading) } }
    }

    private func radio(_ step: Int) -> some View {
        let on = player.base == step
        return Button { player.setBase(step) } label: {
            HStack(spacing: 3) {
                ZStack {
                    Circle().fill(Color.paper)
                    Circle().strokeBorder(Color.ison, lineWidth: 2)
                    if on { Circle().fill(Color.ison).frame(width: 10, height: 10) }
                }
                .frame(width: 20, height: 20)
                Text(Base.label(step)).font(.system(size: 16, weight: .medium)).foregroundColor(.black).lineLimit(1).fixedSize()
                    .shadow(color: .paper, radius: 2).shadow(color: .paper, radius: 4)
            }
            .frame(height: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("base\(step)")
        .accessibilityLabel("Βάση \(Base.label(step))")
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}
