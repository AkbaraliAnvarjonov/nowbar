import AppKit
import SwiftUI

/// `NowBar --render-assets <papka>`: ilova ikonkasi va sayt rasmlarini namunaviy ma'lumot bilan PNG qilib chizadi.
/// scripts/render-assets.sh chaqiradi; natija repo'ga qo'shiladi.
enum AssetRenderer {
    @MainActor
    static func run(to dir: URL) {
        Equalizer.staticMode = true
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)

        save(AppIconView(), scale: 1, to: dir.appendingPathComponent("icon-1024.png"))

        let player = Player()
        player.showDemo()
        // Saytga collapsed va expanded ketadi; settings va idle dizaynni tekshirish uchun.
        let states: [(name: String, expanded: Bool, hasTrack: Bool, page: Island.Page)] = [
            ("collapsed", false, true, .player),
            ("expanded", true, true, .player),
            ("settings", true, true, .settings),
            ("idle", true, false, .player),
        ]
        for state in states {
            let island = Island()
            island.hasTrack = state.hasTrack
            island.page = state.page
            island.visible = true
            island.expanded = state.expanded
            let height = state.expanded ? island.expandedSize.height + 70 : 120
            let shot = DemoStage(player: player, island: island, animated: false)
                .frame(width: 560, height: height)
            save(shot, scale: 2, to: dir.appendingPathComponent("island-\(state.name).png"))
        }
    }

    @MainActor
    private static func save<V: View>(_ view: V, scale: CGFloat, to url: URL) {
        let renderer = ImageRenderer(content: view)
        renderer.scale = scale
        guard let cg = renderer.cgImage,
              let png = NSBitmapImageRep(cgImage: cg).representation(using: .png, properties: [:]) else {
            print("Chizib bo'lmadi: \(url.lastPathComponent)")
            return
        }
        try? png.write(to: url)
        print("Saqlandi: \(url.lastPathComponent)")
    }
}

/// Ilova ikonkasi: qorong'i squircle ichida island (muqova + ekvalayzer). 1024x1024, Apple'ning 824px grid'i bilan.
struct AppIconView: View {
    private let warm = [Color(red: 0.98, green: 0.36, blue: 0.45), Color(red: 1.0, green: 0.74, blue: 0.42)]

    var body: some View {
        let squircle = RoundedRectangle(cornerRadius: 185, style: .continuous)
        ZStack {
            squircle.fill(LinearGradient(colors: [Color(red: 0.17, green: 0.15, blue: 0.24),
                                                  Color(red: 0.05, green: 0.05, blue: 0.08)],
                                         startPoint: .top, endPoint: .bottom))
            RadialGradient(colors: [warm[0].opacity(0.45), .clear], center: .center, startRadius: 0, endRadius: 400)
                .clipShape(squircle)
            squircle.strokeBorder(.white.opacity(0.08), lineWidth: 3)

            Capsule()
                .fill(.black)
                .frame(width: 620, height: 220)
                .overlay {
                    HStack {
                        RoundedRectangle(cornerRadius: 36, style: .continuous)
                            .fill(LinearGradient(colors: warm, startPoint: .topLeading, endPoint: .bottomTrailing))
                            .frame(width: 136, height: 136)
                        Spacer()
                        HStack(spacing: 20) {
                            ForEach(Array([0.5, 1.0, 0.38, 0.78].enumerated()), id: \.offset) { _, level in
                                Capsule()
                                    .fill(LinearGradient(colors: [warm[1], warm[0]], startPoint: .top, endPoint: .bottom))
                                    .frame(width: 28, height: 136 * level)
                            }
                        }
                    }
                    .padding(.horizontal, 44)
                }
                .shadow(color: .black.opacity(0.55), radius: 30, y: 18)
        }
        .frame(width: 824, height: 824)
        .frame(width: 1024, height: 1024)
    }
}
