#if os(iOS)
import StelarCore
import SwiftUI
import UniformTypeIdentifiers

/// Puntea spre ceas, dată de aplicația gazdă.
@MainActor public protocol StelarWatchLink: AnyObject {
    /// Ceasul este împerecheat și are jocul instalat.
    var ready: Bool { get }
    /// Cere ceasului o copie a progresului.
    func request()
    /// Trimite ceasului un progres; el întreabă înainte să îl înlocuiască pe al lui.
    func send(save: Data)
    var onSave: ((Data) -> Void)? { get set }
    var onChange: (() -> Void)? { get set }
}

/// Copiile păstrate pe telefon: ultimele trei, cea mai nouă prima.
struct Raft {
    let dosar: URL
    init() { dosar = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("stelar/copii", isDirectory: true); try? FileManager.default.createDirectory(at: dosar, withIntermediateDirectories: true) }
    var fisiere: [URL] { ((try? FileManager.default.contentsOfDirectory(at: dosar, includingPropertiesForKeys: nil)) ?? []).filter { $0.pathExtension == "stelarsave" }.sorted { $0.lastPathComponent > $1.lastPathComponent } }
    func pune(_ d: Data) {
        if let u = fisiere.first, (try? Data(contentsOf: u)) == d { return }; let f = DateFormatter(); f.locale = Locale(identifier: "en_US_POSIX"); f.dateFormat = "yyyy-MM-dd HH.mm.ss"
        try? d.write(to: dosar.appendingPathComponent("Stellar Crown \(f.string(from: Date())).stelarsave"), options: .atomic); for u in fisiere.dropFirst(3) { try? FileManager.default.removeItem(at: u) }
    }
}

/// Ecranul de pe iPhone: starea ceasului, copia progresului, export și import.
public struct StelarPhoneView: View {
    private let link: (any StelarWatchLink)?, raft = Raft()
    @State private var copii: [URL] = []; @State private var gata = false; @State private var alege = false; @State private var nota: String?; @State private var asteapta = false
    public init(link: (any StelarWatchLink)? = nil) { self.link = link }
    public var body: some View {
        NavigationStack {
            List {
                Section { Label(gata ? "The game is on your watch" : "The game is not on your watch", systemImage: gata ? "checkmark.circle.fill" : "applewatch.slash").foregroundStyle(gata ? .green : .secondary); if !gata { Text("Open the Watch app on your iPhone and install “Stellar Crown” from the list at the bottom. The game is played only on the watch.").font(.footnote) } }
                Section("Progress backup") {
                    Button { asteapta = true; link?.request(); Task { try? await Task.sleep(for: .seconds(20)); if asteapta { asteapta = false; nota = "The watch did not answer. Open the game on the watch and try again." } } } label: { HStack { Text("Back up from the watch"); if asteapta { Spacer(); ProgressView() } } }.disabled(!gata || asteapta)
                    ForEach(copii, id: \.self) { u in let p = (try? Data(contentsOf: u)).flatMap(Depozit.citesteDate); HStack { VStack(alignment: .leading) { Text(u.deletingPathExtension().lastPathComponent); if let p { Text("\(p.steleTotal) stars · \(p.monede) coins").font(.footnote).foregroundStyle(.secondary) } }; Spacer(); ShareLink(item: u) { Image(systemName: "square.and.arrow.up") }.buttonStyle(.borderless).accessibilityLabel("Share or save this backup") } }
                }
                Section { Button("Send progress to the watch…") { alege = true }.disabled(!gata) } footer: { Text("Choose a .stelarsave file. The watch asks before it replaces its own progress.") }
            }.navigationTitle("Stellar Crown")
        }
        .onAppear { citeste(); link?.onChange = { citeste() }; link?.onSave = { d in guard Depozit.citesteDate(d) != nil else { nota = "The backup that arrived is damaged."; return }; raft.pune(d); if asteapta { asteapta = false; nota = "Backup saved." }; citeste() } }
        .onDisappear { link?.onChange = nil; link?.onSave = nil }
        .fileImporter(isPresented: $alege, allowedContentTypes: [UTType(exportedAs: "ro.coroanastelara.salvare"), .data]) { r in
            guard case .success(let u) = r else { return }; let deschis = u.startAccessingSecurityScopedResource(); defer { if deschis { u.stopAccessingSecurityScopedResource() } }
            guard let d = try? Data(contentsOf: u), let p = Depozit.citesteDate(d) else { nota = "This file is not a valid save."; return }; link?.send(save: d); nota = "Sent the progress with \(p.steleTotal) stars. Open the game on the watch and confirm."
        }
        .alert(nota ?? "", isPresented: Binding(get: { nota != nil }, set: { if !$0 { nota = nil } })) { Button("OK", role: .cancel) {} }
    }
    private func citeste() { gata = link?.ready ?? false; copii = raft.fisiere }
}
#endif
