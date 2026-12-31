/// Numele zonelor, arătate în harta nivelurilor: câte 25 de niveluri fiecare.
enum Zone {
    static func nume(_ n: Int) -> String { let L = ["Blue Orbit", "Night Side", "Amber Dusk", "Broken Ring", "Drift Ice", "Violet Canyon", "Jade Geode", "Shattered Heart", "Ember Coast", "The Refinery", "Lavafall Canyon", "Star Crown", "Spore Drift", "Lantern Reef", "The Veins", "Heart Nebula", "Wreck Shoals", "The Ring", "Broken Gates", "Event Horizon"]; return L[min(L.count - 1, max(0, n - 1) / 25)] }
}
