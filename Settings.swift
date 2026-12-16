import AppKit
import ServiceManagement
import SwiftUI

/// Island ichidagi sozlamalar sahifasi (⚙ tugmasi). Menu bar belgisi o'rnini bosadi.
struct IslandSettings: View {
    @ObservedObject var player: Player
    @ObservedObject var island: Island
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled

    private var version: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Color.clear.frame(height: island.notch.height - 10)

            HStack(spacing: 8) {
                Button { island.page = .player } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.white.opacity(0.7))
                        .frame(width: 24, height: 24)
                        .background(.white.opacity(0.08), in: Circle())
                        .contentShape(Circle())
                }
                .buttonStyle(PressStyle())
                Text("Sozlamalar")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white)
                Spacer()
                Text("NowBar \(version)")
                    .font(.system(size: 11))
                    .foregroundStyle(.white.opacity(0.35))
            }

            row("Rang") {
                HStack(spacing: 4) {
                    choice("Albomga mos", selected: player.useAlbumColor) { player.useAlbumColor = true }
                    choice("Yashil", selected: !player.useAlbumColor) { player.useAlbumColor = false }
                }
            }

            row("Kompyuter yonganda ishga tushsin") {
                Toggle("", isOn: $launchAtLogin)
                    .labelsHidden()
                    .toggleStyle(.switch)
                    .controlSize(.mini)
                    .tint(player.accent)
                    .onChange(of: launchAtLogin) { _, on in
                        try? on ? SMAppService.mainApp.register() : SMAppService.mainApp.unregister()
                    }
            }

            HStack(spacing: 8) {
                action("Yangilanish", "arrow.triangle.2.circlepath") { island.checkForUpdates() }
                action("Qo'llanma", "questionmark.circle") { island.showGuide() }
                Spacer()
                action("Chiqish", "power") { NSApp.terminate(nil) }
            }
        }
        .padding(.horizontal, Island.pad)
        .padding(.bottom, 14)
        .frame(width: island.expandedSize.width)
    }

    private func row<Content: View>(_ title: String, @ViewBuilder _ content: () -> Content) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 12.5))
                .foregroundStyle(.white.opacity(0.8))
            Spacer()
            content()
        }
        .frame(height: 24)
    }

    private func choice(_ title: String, selected: Bool, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 11.5, weight: selected ? .semibold : .regular))
                .foregroundStyle(selected ? .black : .white.opacity(0.7))
                .padding(.horizontal, 10)
                .frame(height: 22)
                .background(selected ? AnyShapeStyle(player.accent) : AnyShapeStyle(.white.opacity(0.08)), in: Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(PressStyle())
    }

    private func action(_ title: String, _ symbol: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: symbol)
                .font(.system(size: 11.5, weight: .medium))
                .foregroundStyle(.white.opacity(0.85))
                .padding(.horizontal, 11)
                .frame(height: 26)
                .background(.white.opacity(0.08), in: Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(PressStyle())
    }
}
