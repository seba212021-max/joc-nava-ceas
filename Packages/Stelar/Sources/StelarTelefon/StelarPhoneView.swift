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
        try? d.write(to: dosar.appendingPathComponent("Coroana \(f.string(from: Date())).stelarsave"), options: .atomic); for u in fisiere.dropFirst(3) { try? FileManager.default.removeItem(at: u) }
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
                Section { Label(gata ? "Ceasul are jocul instalat" : "Nu găsesc jocul pe ceas", systemImage: gata ? "checkmark.circle.fill" : "applewatch.slash").foregroundStyle(gata ? .green : .secondary); if !gata { Text("Deschide aplicația Watch de pe iPhone și instalează „Coroana” din lista de jos. Jocul se joacă doar pe ceas.").font(.footnote) } }
                Section("Copia progresului") {
                    Button { asteapta = true; link?.request(); Task { try? await Task.sleep(for: .seconds(20)); if asteapta { asteapta = false; nota = "Ceasul nu a răspuns. Deschide jocul pe ceas și încearcă din nou." } } } label: { HStack { Text("Ia o copie de pe ceas"); if asteapta { Spacer(); ProgressView() } } }.disabled(!gata || asteapta)
                    ForEach(copii, id: \.self) { u in let p = (try? Data(contentsOf: u)).flatMap(Depozit.citesteDate); HStack { VStack(alignment: .leading) { Text(u.deletingPathExtension().lastPathComponent); if let p { Text("\(p.steleTotal) stele · \(p.monede) monede").font(.footnote).foregroundStyle(.secondary) } }; Spacer(); ShareLink(item: u) { Image(systemName: "square.and.arrow.up") }.buttonStyle(.borderless).accessibilityLabel("Trimite sau salvează copia") } }
                }
                Section { Button("Pune un progres pe ceas…") { alege = true }.disabled(!gata) } footer: { Text("Alege un fișier .stelarsave. Ceasul te întreabă înainte să înlocuiască progresul de pe el.") }
            }.navigationTitle("Coroana Stelară")
        }
        .onAppear { citeste(); link?.onChange = { citeste() }; link?.onSave = { d in guard Depozit.citesteDate(d) != nil else { nota = "Copia primită este stricată."; return }; raft.pune(d); if asteapta { asteapta = false; nota = "Copia a fost salvată." }; citeste() } }
        .onDisappear { link?.onChange = nil; link?.onSave = nil }
        .fileImporter(isPresented: $alege, allowedContentTypes: [UTType(exportedAs: "ro.coroanastelara.salvare"), .data]) { r in
            guard case .success(let u) = r else { return }; let deschis = u.startAccessingSecurityScopedResource(); defer { if deschis { u.stopAccessingSecurityScopedResource() } }
            guard let d = try? Data(contentsOf: u), let p = Depozit.citesteDate(d) else { nota = "Fișierul nu este un progres bun."; return }; link?.send(save: d); nota = "Am trimis progresul cu \(p.steleTotal) stele. Deschide jocul pe ceas și confirmă."
        }
        .alert(nota ?? "", isPresented: Binding(get: { nota != nil }, set: { if !$0 { nota = nil } })) { Button("Bine", role: .cancel) {} }
    }
    private func citeste() { gata = link?.ready ?? false; copii = raft.fisiere }
}
#endif
