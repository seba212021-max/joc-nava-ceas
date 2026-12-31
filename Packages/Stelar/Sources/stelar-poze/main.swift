// Desenează cadre de joc cu SpriteKit adevărat, pe Mac, prin aceeași scenă ca pe ceas.
// stelar-poze <dosar> <scena@secunda> …   Imaginile se compară apoi cu previzualizarea WebGL (scripts/compara.py).
import AppKit
import CoreGraphics
import Foundation
import ImageIO
import Metal
import SpriteKit
import StelarCore
import StelarJoc
import StelarRegie

@MainActor func ruleaza() async throws {
    let a = CommandLine.arguments, out = URL(fileURLWithPath: a[1]); try FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)
    // semnele din SF Symbols numite în date: unul scris greșit ar lăsa un loc gol pe ecran
    let lipsa = (Catalog.comun.realizari.map(\.simbol) + Putere.allCases.map(\.simbol)).filter { NSImage(systemSymbolName: $0, accessibilityDescription: nil) == nil }; if !lipsa.isEmpty { print("SEMNE LIPSĂ: \(lipsa)"); exit(1) }
    let placa = MTLCreateSystemDefaultDevice()!, sir = placa.makeCommandQueue()!, W = 416, H = 496; print("placa: \(placa.name)")
    let arta = Arta(try Arta.citeste()); await arta.pregateste(); let scena = Pictor(arta), r = SKRenderer(device: placa); r.scene = scena
    let d = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .bgra8Unorm, width: W, height: H, mipmapped: false); d.usage = [.renderTarget, .shaderRead]; d.storageMode = .managed;   // pe Mac-urile Intel texturile „shared” nu se pot citi
    let t = placa.makeTexture(descriptor: d)!
    let p = MTLRenderPassDescriptor(); p.colorAttachments[0].texture = t; p.colorAttachments[0].loadAction = .clear; p.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1); p.colorAttachments[0].storeAction = .store
    var ceas = 100.0, goale = 0; func cadru() { ceas += 1.0 / 60; let b = sir.makeCommandBuffer()!; r.update(atTime: ceas); r.render(withViewport: CGRect(x: 0, y: 0, width: W, height: H), commandBuffer: b, renderPassDescriptor: p); let m = b.makeBlitCommandEncoder()!; m.synchronize(resource: t); m.endEncoding(); b.commit(); b.waitUntilCompleted(); if let e = b.error { print("eroare GPU: \(e)") } }
    for _ in 0..<8 { cadru(); Thread.sleep(forTimeInterval: 0.1) }   // încălzirea: SpriteKit compilează shaderele în fundal
    for s in a.dropFirst(2) {
        let q = s.split(separator: "@"), id = Scenariu.nava(String(q[0])); try await arta.incarca(id); let c = Scenariu(String(q[0]), arta.tabel(id)!), n = Int(Double(q[1])! * 60); for k in 0..<n { c.cadru(k); if c.r.sef?.nume != c.r.sefCerut, let f = c.r.sefCerut { try await arta.incarcaSef(f); c.r.sef = arta.sef(f) } }
        if c.r.lumeCeruta > 0 { try await arta.incarcaLume(c.r.lumeCeruta) }
        scena.arata(c.r); for k in 0..<4 { cadru(); if k == 0 { Thread.sleep(forTimeInterval: 0.3) } }
        var o = [UInt8](repeating: 0, count: W * H * 4); t.getBytes(&o, bytesPerRow: W * 4, from: MTLRegionMake2D(0, 0, W, H), mipmapLevel: 0); for i in stride(from: 0, to: o.count, by: 4) { o.swapAt(i, i + 2); o[i + 3] = 255 }
        let i = CGImage(width: W, height: H, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: W * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue), provider: CGDataProvider(data: Data(o) as CFData)!, decode: nil, shouldInterpolate: false, intent: .defaultIntent)!
        let f = CGImageDestinationCreateWithURL(out.appendingPathComponent(s.replacingOccurrences(of: ":", with: "_").replacingOccurrences(of: "/", with: "_") + ".png") as CFURL, "public.png" as CFString, 1, nil)!; CGImageDestinationAddImage(f, i, nil); CGImageDestinationFinalize(f)
        print("\(s): \(scena.masura.desene) desene, \(scena.masura.grupuri) grupuri, \(scena.sarite) sărite"); if Set(o.enumerated().lazy.filter { $0.offset % 4 != 3 }.map(\.element)).count < 8 { print("GOALĂ: \(s)"); goale += 1 }
    }
    if goale > 0 { print("\(goale) imagini goale"); exit(1) }
}
try await ruleaza()
