import XCTest

/// Teste pe simulatorul de 46 mm: prima pornire, meniurile, ultimata, pauza, coroana, salvarea.
@MainActor final class ProbaCeas: XCTestCase {
    private let a = XCUIApplication()
    override func setUp() async throws { continueAfterFailure = false }
    private func start(_ s: String) { a.launchArguments = ["-scena", s]; a.launch(); XCTAssertTrue(a.wait(for: .runningForeground, timeout: 90)); XCTAssertTrue(scena.waitForExistence(timeout: 60)) }
    private var scena: XCUIElement { a.descendants(matching: .any).matching(identifier: "scena").firstMatch }
    private var stare: String { scena.value as? String ?? "" }
    private func buton(_ n: String) -> XCUIElement { a.buttons[n].firstMatch }
    private func apasa(_ n: String, _ l: UInt = #line) { let b = buton(n); XCTAssertTrue(b.waitForExistence(timeout: 12), "Lipsește butonul „\(n)”", line: l); b.tap() }
    /// O carte de pe margine vine întâi în mijloc; abia a doua atingere o deschide.
    private func deschide(_ n: String, _ s: String, _ l: UInt = #line) { apasa(n, l); usleep(500_000); if stare.hasPrefix("acasa") { apasa(n, l) }; astept(s, 12, l) }
    private func astept(_ s: String, _ t: Double = 12, _ l: UInt = #line) { let e = expectation(for: NSPredicate { [weak self] _, _ in MainActor.assumeIsolated { self?.stare.hasPrefix(s) ?? false } }, evaluatedWith: nil); XCTAssertEqual(XCTWaiter().wait(for: [e], timeout: t), .completed, "Aștept „\(s)”, este „\(stare)”", line: l) }
    private func punct(_ x: Double, _ y: Double) -> XCUICoordinate { a.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: x, dy: y)) }
    private func poza(_ n: String) { let s = XCTAttachment(screenshot: a.screenshot()); s.name = n; s.lifetime = .keepAlways; add(s) }
    private func text(_ n: String, _ t: String) { let x = XCTAttachment(string: t); x.name = n; x.lifetime = .keepAlways; add(x) }
    private var cazut = false
    override func record(_ i: XCTIssue) { if cazut { super.record(i); return }; cazut = true; poza("la cădere " + name.filter(\.isLetter).suffix(14)); text("arbore la cădere", a.debugDescription); super.record(i) }

    /// Câte unități dă legătura coroanei la o rotație: din numărul acesta iese sensibilitatea navei.
    func testCoroana() {
        start("coroana"); astept("coroana"); let u = a.staticTexts["unitati"]; XCTAssertTrue(u.waitForExistence(timeout: 10)); func v() -> Double { Double(u.label.replacingOccurrences(of: ",", with: ".")) ?? .nan }
        var t = ""; for (d, w) in [(0.25, 0.5), (0.25, 0.5), (0.5, 1.0), (1.0, 1.0), (-1.0, 1.0), (1.0, 3.0), (-0.5, 0.5)] { let o = v(); XCUIDevice.shared.rotateDigitalCrown(delta: d, velocity: .init(w)); sleep(1); t += "delta \(d) viteza \(w): \(o) -> \(v())\n" }
        text("coroana", t + a.staticTexts.allElementsBoundByIndex.map(\.label).joined(separator: "\n")); poza("coroana"); XCTAssertNotEqual(v(), 0)
    }
    func testPrimaPornire() {
        start("prima"); astept("exercitiu"); poza("prima 1")
        for k in 0..<14 where stare.hasPrefix("exercitiu") { XCUIDevice.shared.rotateDigitalCrown(delta: k % 4 < 2 ? 0.3 : -0.3, velocity: 1); if k == 2 { poza("prima 2") } }
        astept("lupta", 20); sleep(3); poza("prima 3 lectie"); sleep(4); poza("prima 4 lectie")
    }
    func testMeniuri() {
        start("acasa"); astept("acasa")
        for (k, n) in ["Niveluri", "Ultimata", "Setări"].enumerated() {
            for _ in 0..<5 where !buton(n).isHittable || abs(buton(n).frame.midX - a.frame.midX) > 20 { XCUIDevice.shared.rotateDigitalCrown(delta: 0.16, velocity: 0.6); usleep(400_000) }
            deschide(n, ["niveluri", "ultimate", "setari"][k]); poza("meniu " + n); if n == "Ultimata" { sleep(2); poza("meniu ultimata 2"); XCUIDevice.shared.rotateDigitalCrown(delta: 0.2, velocity: 0.6); sleep(3); poza("meniu ultimata 3") }
            if n == "Setări" { XCUIDevice.shared.rotateDigitalCrown(delta: 0.6, velocity: 0.8); sleep(1); poza("meniu setari jos") }; apasa("Înapoi"); astept("acasa")
        }
    }
    func testLupta() {
        start("acasa"); astept("acasa"); deschide("Niveluri", "niveluri"); apasa("Nivelul 2"); let b = a.buttons["joaca"]; XCTAssertTrue(b.waitForExistence(timeout: 5)); b.tap(); astept("lupta"); usleep(300_000); poza("lupta intrare"); sleep(6)
        punct(120, 110).tap(); usleep(150_000); poza("lupta ultimata"); astept("lupta"); punct(24, 22).tap(); astept("pauza"); poza("lupta pauza"); apasa("Continuă"); astept("revenire", 3); poza("lupta revenire"); astept("lupta", 5)
        punct(24, 22).tap(); astept("pauza"); apasa("De la capăt"); astept("lupta"); sleep(2); punct(24, 22).tap(); astept("pauza"); apasa("Ieși"); astept("acasa"); sleep(1); poza("lupta iesire")
        XCUIDevice.shared.press(.home); sleep(2); a.activate(); astept("acasa")
    }
}
