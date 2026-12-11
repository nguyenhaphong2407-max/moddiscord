import SwiftUI
import PhotosUI

struct ContentView: View {
    @EnvironmentObject private var settings: AEBTSettings
    @State private var photoItem: PhotosPickerItem?
    @State private var showInfo = false

    var body: some View {
        ZStack(alignment: .center) {
            Color.black

            DiscordWebView(settings: settings) {
                withAnimation(.spring(response: 0.36, dampingFraction: 0.82)) {
                    settings.menuVisible.toggle()
                }
            }

            if settings.menuVisible {
                Color.black.opacity(0.48)
                    .onTapGesture { closeMenu() }
                    .transition(.opacity)

                ModCenter(
                    photoItem: $photoItem,
                    showInfo: $showInfo,
                    onClose: closeMenu
                )
                .environmentObject(settings)
                .padding(.horizontal, 18)
                .transition(.scale(scale: 0.94).combined(with: .opacity))
                .zIndex(10)
            }

            VStack {
                Spacer()
                HStack {
                    Text("HAPHONG × AEBT")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .tracking(2.2)
                        .foregroundStyle(.white.opacity(0.22))
                    Spacer()
                    Text("TRIPLE TAP · AEBT MENU")
                        .font(.system(size: 8, weight: .semibold, design: .rounded))
                        .tracking(1.1)
                        .foregroundStyle(.white.opacity(0.17))
                }
                .padding(.horizontal, 14)
                .padding(.bottom, 4)
                .allowsHitTesting(false)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black)
        .ignoresSafeArea(.all)
        .preferredColorScheme(.dark)
        .onChange(of: photoItem) { newItem in
            Task {
                guard let data = try? await newItem?.loadTransferable(type: Data.self),
                      let image = UIImage(data: data),
                      let resized = image.resized(maxDimension: 1800),
                      let jpeg = resized.jpegData(compressionQuality: 0.72) else { return }
                try? settings.saveImage(jpeg)
            }
        }
        .alert("AEBT Companion", isPresented: $showInfo) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("This app displays Discord Web inside its own WKWebView and adds local visual styling. It does not modify the installed Discord app or read Discord credentials.")
        }
    }

    private func closeMenu() {
        withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
            settings.menuVisible = false
        }
    }
}

private struct ModCenter: View {
    @EnvironmentObject private var settings: AEBTSettings
    @Binding var photoItem: PhotosPickerItem?
    @Binding var showInfo: Bool
    let onClose: () -> Void
    @State private var selectedTab = 0

    var body: some View {
        VStack(spacing: 0) {
            header
            HStack(spacing: 8) {
                tabButton("Appearance", icon: "paintpalette.fill", index: 0)
                tabButton("Dynamic", icon: "sparkles", index: 1)
                tabButton("About", icon: "info.circle.fill", index: 2)
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)
            Divider().overlay(.white.opacity(0.08)).padding(.top, 14)
            ScrollView(showsIndicators: false) {
                Group {
                    switch selectedTab {
                    case 0: appearanceTab
                    case 1: dynamicTab
                    default: aboutTab
                    }
                }
                .padding(16)
            }
        }
        .frame(maxWidth: 430)
        .frame(maxHeight: 610)
        .background {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(Color(red: 0.055, green: 0.045, blue: 0.085).opacity(0.97))
                .overlay(RoundedRectangle(cornerRadius: 26).stroke(.white.opacity(0.12), lineWidth: 1))
                .shadow(color: settings.accentColor.opacity(0.25), radius: 35, y: 15)
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 13).fill(settings.accentColor.gradient).frame(width: 43, height: 43)
                Image(systemName: "bolt.fill").font(.system(size: 19, weight: .black)).foregroundStyle(.white)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text("AEBT MOD CENTER").font(.system(size: 13, weight: .black, design: .rounded)).tracking(1.2).foregroundStyle(.white)
                Text("DISCORD WEB · LOCAL CUSTOMIZATION").font(.system(size: 8, weight: .bold)).tracking(1).foregroundStyle(.white.opacity(0.42))
            }
            Spacer()
            Button(action: onClose) {
                Image(systemName: "xmark").font(.system(size: 12, weight: .bold)).foregroundStyle(.white.opacity(0.8))
                    .frame(width: 34, height: 34).background(.white.opacity(0.08), in: Circle())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 17).padding(.top, 17)
    }

    private var appearanceTab: some View {
        VStack(alignment: .leading, spacing: 18) {
            sectionTitle("THEME PRESETS", subtitle: "Chọn phong cách màu cho Discord Web")
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 9) {
                ForEach(AEBTTheme.allCases) { theme in
                    Button { settings.setTheme(theme) } label: {
                        VStack(spacing: 7) {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(themeColor(theme).gradient)
                                .frame(height: 38)
                                .overlay(alignment: .topTrailing) {
                                    if settings.selectedTheme == theme { Image(systemName: "checkmark.circle.fill").foregroundStyle(.white).padding(5) }
                                }
                            Text(theme.rawValue).font(.system(size: 10, weight: .semibold)).foregroundStyle(.white.opacity(0.82))
                        }
                        .padding(7)
                        .background(settings.selectedTheme == theme ? settings.accentColor.opacity(0.15) : .white.opacity(0.045), in: RoundedRectangle(cornerRadius: 13))
                        .overlay(RoundedRectangle(cornerRadius: 13).stroke(settings.selectedTheme == theme ? settings.accentColor.opacity(0.75) : .white.opacity(0.06), lineWidth: 1))
                    }.buttonStyle(.plain)
                }
            }
            sectionTitle("CUSTOM COLORS", subtitle: "Tự chọn nền và màu nhấn")
            colorRow("Background", color: $settings.backgroundColor)
            colorRow("Accent", color: $settings.accentColor)
            sectionTitle("BACKGROUND IMAGE", subtitle: "Ảnh được lưu cục bộ trên iPhone")
            HStack(spacing: 9) {
                PhotosPicker(selection: $photoItem, matching: .images) {
                    Label("Choose Image", systemImage: "photo.on.rectangle.angled")
                        .font(.system(size: 11, weight: .bold)).frame(maxWidth: .infinity).padding(12)
                        .background(settings.accentColor.opacity(0.2), in: RoundedRectangle(cornerRadius: 12))
                }
                Button { settings.clearImage() } label: {
                    Label("Remove", systemImage: "trash")
                        .font(.system(size: 11, weight: .bold)).padding(12)
                        .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 12))
                }
            }
            .buttonStyle(.plain).foregroundStyle(.white)
            if settings.backgroundImageData != nil {
                Label("Custom background loaded", systemImage: "checkmark.circle.fill").font(.system(size: 10, weight: .semibold)).foregroundStyle(.green)
            }
            toggleRow("Rounded UI", detail: "Bo góc server, channel, popout", isOn: $settings.roundedUI)
            toggleRow("Soft panels", detail: "Lớp nền trong mờ nhẹ", isOn: $settings.softPanels)
        }
    }

    private var dynamicTab: some View {
        VStack(alignment: .leading, spacing: 18) {
            sectionTitle("DYNAMIC EFFECTS", subtitle: "Hiệu ứng hover trong Discord Web")
            toggleRow("Dynamic Hover", detail: "Glow và chuyển động nhẹ khi rê chuột", isOn: $settings.dynamicHover)
            toggleRow("Rounded UI", detail: "Bo góc các vùng giao diện được chọn", isOn: $settings.roundedUI)
            toggleRow("Soft Panels", detail: "Làm mềm nền các panel", isOn: $settings.softPanels)
            infoCard("Gesture", value: "Triple tap anywhere to open / close this panel")
            infoCard("Reload styling", value: "Cài đặt được áp dụng tự động khi trang Discord đã tải")
        }
    }

    private var aboutTab: some View {
        VStack(alignment: .leading, spacing: 15) {
            sectionTitle("HAPHONG × AEBT", subtitle: "Discord style companion for iPhone")
            infoCard("Version", value: "AEBT iOS Companion 1.0")
            infoCard("Discord", value: "Loads the official discord.com/app website")
            infoCard("Privacy", value: "No token extraction, no password collection, no arbitrary script runner.")
            Link(destination: URL(string: "https://discord.gg/g4HUmfF9V3")!) {
                Label("Join AEBT Community", systemImage: "person.3.fill")
                    .font(.system(size: 12, weight: .bold)).foregroundStyle(.white)
                    .frame(maxWidth: .infinity).padding(13)
                    .background(settings.accentColor.gradient, in: RoundedRectangle(cornerRadius: 13))
            }
            Button { showInfo = true } label: {
                Label("About this app", systemImage: "info.circle")
                    .font(.system(size: 11, weight: .semibold)).foregroundStyle(.white.opacity(0.75))
            }.buttonStyle(.plain)
        }
    }

    private func tabButton(_ title: String, icon: String, index: Int) -> some View {
        Button { withAnimation(.easeOut(duration: 0.18)) { selectedTab = index } } label: {
            Label(title, systemImage: icon).font(.system(size: 10, weight: .bold))
                .foregroundStyle(selectedTab == index ? .white : .white.opacity(0.5))
                .frame(maxWidth: .infinity).padding(.vertical, 10)
                .background(selectedTab == index ? settings.accentColor.opacity(0.23) : .white.opacity(0.045), in: RoundedRectangle(cornerRadius: 11))
        }.buttonStyle(.plain)
    }

    private func sectionTitle(_ title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.system(size: 10, weight: .black)).tracking(1.4).foregroundStyle(settings.accentColor)
            Text(subtitle).font(.system(size: 10)).foregroundStyle(.white.opacity(0.45))
        }.padding(.top, 2)
    }

    private func colorRow(_ title: String, color: Binding<Color>) -> some View {
        HStack {
            Text(title).font(.system(size: 12, weight: .semibold)).foregroundStyle(.white.opacity(0.85))
            Spacer()
            ColorPicker("", selection: color, supportsOpacity: false).labelsHidden()
        }
        .padding(11).background(.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 12))
    }

    private func toggleRow(_ title: String, detail: String, isOn: Binding<Bool>) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.system(size: 12, weight: .bold)).foregroundStyle(.white)
                Text(detail).font(.system(size: 9)).foregroundStyle(.white.opacity(0.43))
            }
            Spacer()
            Toggle(title, isOn: isOn).labelsHidden().tint(settings.accentColor)
        }
        .padding(12).background(.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 13))
    }

    private func infoCard(_ title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title.uppercased()).font(.system(size: 9, weight: .black)).tracking(1).foregroundStyle(settings.accentColor)
            Text(value).font(.system(size: 11)).foregroundStyle(.white.opacity(0.72))
        }
        .frame(maxWidth: .infinity, alignment: .leading).padding(13)
        .background(.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 13))
    }

    private func themeColor(_ theme: AEBTTheme) -> Color {
        switch theme {
        case .aurora: return Color(hex: "B56CFF") ?? .purple
        case .midnight: return Color(hex: "65D9FF") ?? .cyan
        case .rose: return Color(hex: "FF73C8") ?? .pink
        case .crimson: return Color(hex: "FF5D72") ?? .red
        case .emerald: return Color(hex: "4CE0A1") ?? .green
        case .graphite: return Color(hex: "B6BEC9") ?? .gray
        }
    }
}

private extension UIImage {
    func resized(maxDimension: CGFloat) -> UIImage? {
        let longest = max(size.width, size.height)
        guard longest > maxDimension else { return self }
        let scale = maxDimension / longest
        let newSize = CGSize(width: size.width * scale, height: size.height * scale)
        let renderer = UIGraphicsImageRenderer(size: newSize)
        return renderer.image { _ in draw(in: CGRect(origin: .zero, size: newSize)) }
    }
}
