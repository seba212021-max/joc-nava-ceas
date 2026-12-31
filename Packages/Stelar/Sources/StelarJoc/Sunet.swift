import AVFoundation
#if os(watchOS)
import WatchKit
#endif
import StelarCore
import StelarRegie

/// Efectele și muzica. Categoria „ambient” respectă modul silențios și lasă muzica altor aplicații să meargă.
@MainActor final class Boxa {
    private let motor = AVAudioEngine(); private var voci: [AVAudioPlayerNode] = [], urm = 0, straturi: [AVAudioPlayerNode] = [], vol: [Float] = [0, 0, 0, 0]
    private var pietre: [String: AVAudioPCMBuffer] = [:], ultima: [String: Double] = [:], legat = false, merge = false, paznici: [NSObjectProtocol] = []
    /// Muzica fiecărei lumi, cu aceleași patru straturi. În memorie stă doar cea care se aude.
    private static let teme = ["muzica", "centura", "forja", "nebula", "orizont"], felStrat = ["baza", "tobe", "tema", "sef"]
    static func muzici(_ k: Int) -> [String] { felStrat.map { "\(teme[min(k, teme.count - 1)])_\($0)" } }
    private var tema = 0, ceruta = 0, noua: Strate?
    private struct Strate: @unchecked Sendable { let k: Int, b: [AVAudioPCMBuffer] }
    private nonisolated static func citeste(_ n: String) -> AVAudioPCMBuffer? {
        guard let u = Bundle.module.url(forResource: n, withExtension: "wav", subdirectory: "Sunete"), let f = try? AVAudioFile(forReading: u), let b = AVAudioPCMBuffer(pcmFormat: f.processingFormat, frameCapacity: AVAudioFrameCount(f.length)), (try? f.read(into: b)) != nil else { return nil }; return b
    }
    /// Trece la muzica altei lumi: o citește în fundal, apoi cea veche se stinge și intră cea nouă.
    func lume(_ k: Int) {
        let k = min(k, Self.teme.count - 1); guard k != ceruta, k >= 0 else { return }; ceruta = k; noua = nil; guard k != tema else { return }; let n = Self.muzici(k)
        Task { [weak self] in let s = await Task.detached(priority: .utility) { Strate(k: k, b: n.compactMap(Boxa.citeste)) }.value; guard let me = self, me.ceruta == k, s.b.count == 4 else { return }; me.noua = s }
    }
    private func schimbaTema(_ s: Strate) { for n in Self.muzici(tema) { pietre[n] = nil }; tema = s.k; noua = nil; for (n, b) in zip(Self.muzici(tema), s.b) { pietre[n] = b }; canta() }
    var efecte = true, muzica = true
    /// Sunetele dese, cu tonurile folosite; se calculează în ecranul de pornire.
    private static let dese: [(String, [Int])] = [("tir", [-1, 0, 1]), ("evantai", [-1, 0, 1]), ("laser", [-1, 0, 1]), ("racheta", [-1, 0, 1]), ("plasma_tir", [-1, 0, 1]), ("arc", [-1, 0, 1]), ("bumerang", [-1, 0, 1]), ("gravit", [-1, 0, 1]), ("coasa", [-1, 0, 1]), ("cristalizare", [-3, -2, -1, 0, 1, 2, 3]), ("stelute", [-3, -2, -1, 0, 1, 2, 3]), ("floare", [-3, -2, -1, 0, 1, 2, 3]), ("undire", [-3, -2, -1, 0, 1, 2, 3]), ("pip", [-1, 0, 1, 2, 3, 4]), ("pocnet", [-2, -1, 0, 1, 2]), ("lovit", [-2, -1, 0, 1, 2]), ("explozie_mica", [-2, -1, 0, 1, 2]), ("explozie_medie", [-3, -2, -1, 0, 1, 2]), ("foc_inamic", [-1, 0, 1]), ("scut_inamic", [-1, 0, 1]), ("razant", [-1, 0, 1]), ("moneda", [0, 2, 4, 7, 9, 12, 14, 16, 19, 21, 24, 26, 28])]

    private func ia(_ n: String) -> AVAudioPCMBuffer? {
        if let b = pietre[n] { return b }
        guard let b = Self.citeste(n) else { return nil }; pietre[n] = b; return b
    }
    /// Același sunet mutat cu `k` semitonuri.
    private func ton(_ n: String, _ k: Int) -> AVAudioPCMBuffer? {
        guard k != 0 else { return ia(n) }; let id = "\(n)#\(k)"; if let b = pietre[id] { return b }
        guard let a = ia(n), let s = a.floatChannelData?[0] else { return nil }; let r = pow(2, Double(k) / 12), m = Int(Double(a.frameLength) / r) - 1
        guard m > 0, let b = AVAudioPCMBuffer(pcmFormat: a.format, frameCapacity: AVAudioFrameCount(m)), let d = b.floatChannelData?[0] else { return a }
        b.frameLength = AVAudioFrameCount(m); for i in 0..<m { let x = Double(i) * r, j = Int(x), f = Float(x - Double(j)); d[i] = s[j] * (1 - f) + s[min(j + 1, Int(a.frameLength) - 1)] * f }; pietre[id] = b; return b
    }
    func pregateste() { for (n, T) in Self.dese { for k in T { _ = ton(n, k) } }; for n in ["scut", "lovitura", "explozie_mare", "ult_aduna", "nova", "nova_stop", "gaura", "implozie", "ult_gata", "nu", "bonus", "val", "vartej", "salva", "puls", "timp", "dublura", "meteori", "lancea", "fenix", "supernova", "trofeu", "cumpara", "eclipsa", "strabate"] + Corp.allCases.map { "voce_\($0.rawValue)" } + Self.muzici(tema) { _ = ia(n) } }
    func porneste() {
        guard !merge, efecte || muzica, let p = ia("tir") else { return }
        if !legat {
            legat = true; for _ in 0..<10 { let v = AVAudioPlayerNode(); motor.attach(v); motor.connect(v, to: motor.mainMixerNode, format: p.format); voci.append(v) }
            for n in Self.muzici(tema) { let v = AVAudioPlayerNode(); motor.attach(v); motor.connect(v, to: motor.mainMixerNode, format: ia(n)?.format ?? p.format); v.volume = 0; straturi.append(v) }
            let c = NotificationCenter.default
            paznici = [c.addObserver(forName: .AVAudioEngineConfigurationChange, object: motor, queue: .main) { [weak self] _ in Task { @MainActor in self?.merge = false; self?.porneste() } }]
            #if !os(macOS)
            paznici.append(c.addObserver(forName: AVAudioSession.interruptionNotification, object: nil, queue: .main) { [weak self] n in let gata = (n.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt) == AVAudioSession.InterruptionType.ended.rawValue; Task { @MainActor in self?.merge = false; if gata { self?.porneste() } } })
            #endif
        }
        #if !os(macOS)
        try? AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default); try? AVAudioSession.sharedInstance().setActive(true)
        #endif
        guard (try? motor.start()) != nil else { return }; merge = true; voci.forEach { $0.play() }; canta()
    }
    /// Cele patru straturi pornesc în aceeași clipă și rămân sincrone; se schimbă doar volumul lor.
    private func canta() {
        guard merge else { return }; straturi.forEach { $0.stop() }; guard muzica else { return }
        for (i, n) in Self.muzici(tema).enumerated() { guard let b = ia(n) else { return }; straturi[i].scheduleBuffer(b, at: nil, options: .loops); straturi[i].prepare(withFrameCount: 4096) }
        let t = AVAudioTime(hostTime: mach_absolute_time() + AVAudioTime.hostTime(forSeconds: 0.12)); straturi.forEach { $0.play(at: t) }
    }
    func reglaje(efecte e: Bool, muzica m: Bool) { let alta = m != muzica; efecte = e; muzica = m; if !merge { porneste() } else if alta { canta() } }
    func pauza() { guard merge else { return }; merge = false; straturi.forEach { $0.stop() }; motor.pause() }
    /// Oprire completă la ieșirea din joc.
    func opreste() { merge = false; straturi.forEach { $0.stop() }; voci.forEach { $0.stop() }; motor.stop(); paznici.forEach(NotificationCenter.default.removeObserver); paznici = []; pietre = [:]
        #if !os(macOS)
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        #endif
    }
    func canta(_ n: String, _ volum: Float, ton k: Float = 0) {
        guard merge, efecte, motor.isRunning, let b = ton(n, Int(k.rounded())) else { return }
        let t = ProcessInfo.processInfo.systemUptime; if t - (ultima[n] ?? 0) < 0.045 { return }; ultima[n] = t
        let v = voci[urm]; urm = (urm + 1) % voci.count; v.volume = volum; v.scheduleBuffer(b, at: nil, options: .interrupts); if !v.isPlaying { v.play() }
    }
    /// Amestecul muzicii, urmărit lin: `intensitate` 0…1, `sef` când bossul este pe ecran, `stins` în pauză.
    func amesteca(_ d: Double, intensitate i: Double, lupta: Bool, sef: Bool, stins: Bool) {
        guard merge else { return }; if let s = noua, !muzica { schimbaTema(s) }; guard muzica else { return }
        if let s = noua, (vol.max() ?? 0) < 0.02 { schimbaTema(s) }; let q = Float(i), tot: Float = noua != nil ? 0 : stins ? 0.10 : 0.30
        let v: [Float] = lupta ? (sef ? [1, 1, 0.25, 1] : [1, min(1, max(0, q * 1.7 - 0.15)), min(1, max(0, q * 1.8 - 0.55)), 0]) : [0.8, 0, 0.55, 0]
        for k in 0..<4 { let n = vol[k] + (v[k] * tot - vol[k]) * Float(min(1, d * (noua != nil ? 6 : 1.6))); if abs(n - vol[k]) > 0.0005 { vol[k] = n; straturi[k].volume = n } }
    }
}

/// Singurul loc din care vibrează ceasul. Una mai importantă trece peste cea dinainte; restul așteaptă o clipă de liniște.
@MainActor final class Vibrator {
    var pornit = true; private var cand = -9.0, cat = 0
    func bate(_ v: Vibratie) {
        guard pornit else { return }; let t = ProcessInfo.processInfo.systemUptime, liber = t - cand; guard liber > 0.42 || (v.rawValue > cat && liber > 0.10) else { return }; cand = t; cat = v.rawValue
        #if os(watchOS)
        let f: WKHapticType = switch v { case .razant, .moneda: .click; case .lovit: .directionDown; case .boss: .retry; case .lovitura: .directionUp; case .ultimata: .start }
        WKInterfaceDevice.current().play(f)
        #endif
    }
    func clic() {
        guard pornit else { return }
        #if os(watchOS)
        WKInterfaceDevice.current().play(.click)
        #endif
    }
}
