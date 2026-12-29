import Foundation

/// Notes from high to low, labelled as in the original app.
struct Note: Identifiable, Hashable {
    let id: String
    let label: String
    let spoken: String

    static let all = [
        Note(id: "zo2", label: "ΖΩ", spoken: "Πάνω Ζω"),
        Note(id: "ke", label: "ΚΕ", spoken: "Κε"),
        Note(id: "di", label: "ΔΙ", spoken: "Δι"),
        Note(id: "ga", label: "ΓΑ", spoken: "Γα"),
        Note(id: "vou", label: "ΒΟΥ", spoken: "Βου"),
        Note(id: "pa", label: "ΠΑ", spoken: "Πα"),
        Note(id: "ni", label: "ΝΗ", spoken: "Νη"),
        Note(id: "zo", label: "ΖΩ", spoken: "Κάτω Ζω"),
        Note(id: "xke", label: "ΚΕ", spoken: "Κάτω Κε"),
        Note(id: "xdi", label: "ΔΙ", spoken: "Κάτω Δι"),
    ]
}

/// The base in steps of half a tone: -5 is -2,5 and 5 is +2,5.
enum Base {
    static let range = -5...5

    static func label(_ step: Int) -> String {
        let size = abs(step)
        let number = size % 2 == 0 ? "\(size / 2)" : "\(size / 2),5"
        return (step > 0 ? "+" : step < 0 ? "-" : "") + number
    }
}

func clipName(_ note: Note, _ base: Int) -> String {
    note.id + "_" + (base < 0 ? "m" : "p") + String(abs(base))
}
