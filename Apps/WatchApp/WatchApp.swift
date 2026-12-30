import StelarJoc
import SwiftUI

@main struct WatchAppMain: App {
    /// `-scena nume` pornește o scenă demonstrativă; folosit doar de capturile și testele automate.
    private let scene = UserDefaults.standard.volatileDomain(forName: UserDefaults.argumentDomain)["scena"] as? String
    init() { Bridge.shared.wake() }
    var body: some Scene { WindowGroup { StelarRootView(demo: scene, link: Bridge.shared) } }
}
