import Foundation
import WatchConnectivity
#if os(watchOS)
import StelarJoc
#else
import StelarTelefon
#endif

/// Singurul loc care atinge WCSession. Mesajele jocului au cheia „stelar”, ca să poată împărți sesiunea cu alte jocuri.
@MainActor final class Bridge: NSObject {
    static let shared = Bridge()
    fileprivate let key = "stelar"
    var onRequest: (() -> Void)?
    var onSave: ((Data) -> Void)? { didSet { if let onSave, let d = kept { kept = nil; onSave(d) } } }
    var onChange: (() -> Void)?
    /// Copie sosită cât timp ecranul nu era deschis.
    private var kept: Data?
    func wake() { guard WCSession.isSupported() else { return }; WCSession.default.delegate = self; WCSession.default.activate() }
    fileprivate func post(_ d: Data) {
        let s = WCSession.default; guard s.activationState == .activated else { return }
        for t in s.outstandingFileTransfers where t.file.metadata?[key] != nil { t.cancel() }
        let u = FileManager.default.temporaryDirectory.appendingPathComponent("stelar-trimis.stelarsave"); guard (try? d.write(to: u, options: .atomic)) != nil else { return }; s.transferFile(u, metadata: [key: "salvare"])
    }
    fileprivate func got(_ d: Data) { if let onSave { onSave(d) } else { kept = d } }
    fileprivate func asked() { onRequest?() }
}
extension Bridge: WCSessionDelegate {
    nonisolated func session(_ s: WCSession, activationDidCompleteWith a: WCSessionActivationState, error: Error?) { Task { @MainActor in onChange?() } }
    nonisolated func session(_ s: WCSession, didReceiveMessage m: [String: Any]) { if m["stelar"] as? String == "cere" { Task { @MainActor in asked() } } }
    nonisolated func session(_ s: WCSession, didReceiveUserInfo m: [String: Any] = [:]) { if m["stelar"] as? String == "cere" { Task { @MainActor in asked() } } }
    nonisolated func session(_ s: WCSession, didReceive f: WCSessionFile) { guard f.metadata?["stelar"] as? String == "salvare", let d = try? Data(contentsOf: f.fileURL) else { return }; Task { @MainActor in got(d) } }
    #if os(iOS)
    nonisolated func sessionDidBecomeInactive(_ s: WCSession) {}
    nonisolated func sessionDidDeactivate(_ s: WCSession) { s.activate() }
    nonisolated func sessionWatchStateDidChange(_ s: WCSession) { Task { @MainActor in onChange?() } }
    #endif
}
#if os(watchOS)
extension Bridge: StelarLink { func send(save: Data) { if WCSession.isSupported(), WCSession.default.isCompanionAppInstalled { post(save) } } }
#else
extension Bridge: StelarWatchLink {
    var ready: Bool { WCSession.isSupported() && WCSession.default.activationState == .activated && WCSession.default.isWatchAppInstalled }
    func request() { let s = WCSession.default; if s.isReachable { s.sendMessage([key: "cere"], replyHandler: nil) { _ in s.transferUserInfo(["stelar": "cere"]) } } else { s.transferUserInfo([key: "cere"]) } }
    func send(save: Data) { post(save) }
}
#endif
