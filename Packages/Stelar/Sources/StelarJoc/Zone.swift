/// Numele zonelor, arătate în harta nivelurilor: câte 25 de niveluri fiecare.
enum Zone {
    static func nume(_ n: Int) -> String { ["Blue Orbit", "Night Side", "Amber Dusk", "Broken Ring"][max(0, n - 1) % 100 / 25] }
}
