#if os(watchOS)
import SpriteKit
import StelarCore
import StelarRegie
import SwiftUI

/// Singurul punct de intrare al jocului. `onExit` apare ca buton de ieșire când jocul stă într-o colecție.
/// `demo` pornește o scenă pentru capturi și teste, într-un dosar temporar, fără să atingă salvarea. `link` este puntea spre iPhone.
public struct StelarRootView: View {
    private let onExit: (() -> Void)?, demo: String?, link: (any StelarLink)?
    @State private var joc: Joc?
    @FocusState private var focus: Bool
    @Environment(\.scenePhase) private var faza
    public init(onExit: (() -> Void)? = nil, demo: String? = nil, link: (any StelarLink)? = nil) { self.onExit = onExit; self.demo = demo; self.link = link }

    public var body: some View {
        GeometryReader { g in
            ZStack {
                Color.black
                if let joc { continut(joc, min(g.size.width / Ecran.w, g.size.height / Ecran.h), g.size) }
            }
        }
        .ignoresSafeArea()
        .focusable().focused($focus)
        .digitalCrownRotation(Binding(get: { joc?.valoare ?? 0 }, set: { joc?.coroana($0) }), from: -Coroana.capat, through: Coroana.capat, sensitivity: .low, isContinuous: true, isHapticFeedbackEnabled: false)
        .digitalCrownAccessory(.hidden)
        .onAppear { if joc == nil { let j = Joc(demo: demo, link: link); joc = j; Task { await j.porneste(); focus = true } }; focus = true }
        .onDisappear { joc?.opreste(); joc = nil }
        .onChange(of: faza) { _, f in joc?.activ(f == .active); if f == .active { focus = true } }
        .onChange(of: joc?.ecran) { focus = true }
    }

    @ViewBuilder private func continut(_ j: Joc, _ k: Double, _ s: CGSize) -> some View {
        if let scena = j.scena {
            SpriteView(scena: scena, oprit: faza != .active).gesture(Degetul(k: k) { j.atinge($0) }).accessibilityElement().accessibilityLabel("Battle").accessibilityValue(j.stare).accessibilityIdentifier("scena")
        }
        Straturi(j: j, onExit: onExit).environment(\.locale, Locale(identifier: "en_US")).frame(width: Ecran.w, height: Ecran.h).scaleEffect(k).frame(width: s.width, height: s.height)
    }
}
private extension SpriteView { init(scena: SKScene, oprit: Bool) { self.init(scene: scena, isPaused: oprit, preferredFramesPerSecond: 60) } }

/// Răspunde când degetul atinge ecranul, nu când se ridică.
private struct Degetul: Gesture {
    let k: Double, atinge: (CGPoint) -> Void
    @GestureState private var jos = false
    var body: some Gesture { DragGesture(minimumDistance: 0).updating($jos) { v, s, _ in if !s { s = true; let p = CGPoint(x: v.startLocation.x / k, y: v.startLocation.y / k); MainActor.assumeIsolated { atinge(p) } } } }
}
#endif
