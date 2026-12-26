import SwiftUI

struct ContentView: View {
    @StateObject private var scanner = SecurityScanner()

    var body: some View {
        ZStack {
            Color(red: 0.025, green: 0.045, blue: 0.085).ignoresSafeArea()
            ScrollView {
                VStack(spacing: 22) {
                    header
                    scoreCard
                    Button {
                        scanner.runScan()
                    } label: {
                        HStack(spacing: 10) {
                            if scanner.isScanning {
                                ProgressView().tint(.black)
                            } else {
                                Image(systemName: "waveform.path.ecg")
                            }
                            Text(scanner.isScanning ? "正在检测…" : "开始安全检测")
                                .fontWeight(.bold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 17)
                        .foregroundStyle(Color.black)
                        .background(Color.cyan, in: RoundedRectangle(cornerRadius: 16))
                    }
                    .disabled(scanner.isScanning)

                    VStack(alignment: .leading, spacing: 12) {
                        sectionTitle("检测项目", subtitle: "仅检查 iOS 公开 API 允许访问的信息")
                        ForEach(scanner.results) { result in
                            ResultRow(result: result)
                        }
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        sectionTitle("需要手动确认", subtitle: "iOS 不允许普通 App 全面读取以下信息")
                        ManualCheckRow(icon: "person.text.rectangle", title: "配置描述文件", detail: "前往 设置 → 通用 → VPN 与设备管理")
                        ManualCheckRow(icon: "checkmark.seal", title: "证书信任设置", detail: "前往 设置 → 通用 → 关于本机 → 证书信任设置")
                        ManualCheckRow(icon: "app.badge", title: "已安装的其他 App", detail: "iOS 不向普通 App 开放完整应用清单")
                    }

                    Text("隐私说明：检测在本机完成，不上传设备信息。此工具不能替代 Apple 系统安全机制或专业取证。")
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.48))
                        .multilineTextAlignment(.center)
                        .padding(.top, 4)
                }
                .padding(20)
            }
        }
        .onAppear { scanner.prepareIfNeeded() }
    }

    private var header: some View {
        HStack {
            ZStack {
                RoundedRectangle(cornerRadius: 13).fill(Color.cyan.opacity(0.14))
                    .frame(width: 46, height: 46)
                Image(systemName: "shield.lefthalf.filled")
                    .font(.system(size: 23, weight: .semibold))
                    .foregroundStyle(.cyan)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text("APPLE RISK GUARD")
                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                    .tracking(1.5)
                    .foregroundStyle(.white)
                Text("iPhone 安全检测中心")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.55))
            }
            Spacer()
            Text("本机检测")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.green)
                .padding(.horizontal, 10).padding(.vertical, 6)
                .background(.green.opacity(0.12), in: Capsule())
        }
    }

    private var scoreCard: some View {
        VStack(spacing: 12) {
            Text("设备安全评估")
                .font(.headline)
                .foregroundStyle(.white.opacity(0.8))
            ZStack {
                Circle().stroke(.white.opacity(0.08), lineWidth: 12)
                Circle()
                    .trim(from: 0, to: CGFloat(scanner.score) / 100)
                    .stroke(scoreColor, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                VStack(spacing: 2) {
                    Text(scanner.hasScanned ? "\(scanner.score)" : "—")
                        .font(.system(size: 43, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Text(scanner.hasScanned ? "安全评分" : "等待检测")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.55))
                }
            }
            .frame(width: 150, height: 150)
            Text(scanner.summary)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(scoreColor)
            Text(scanner.lastScanText)
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.42))
        }
        .frame(maxWidth: .infinity)
        .padding(22)
        .background(
            LinearGradient(colors: [Color(red: 0.06, green: 0.13, blue: 0.22), Color(red: 0.035, green: 0.075, blue: 0.13)], startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 24)
        )
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(.cyan.opacity(0.18), lineWidth: 1))
    }

    private var scoreColor: Color {
        guard scanner.hasScanned else { return .cyan }
        return scanner.score >= 85 ? .green : (scanner.score >= 60 ? .orange : .red)
    }

    private func sectionTitle(_ title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.headline).foregroundStyle(.white)
            Text(subtitle).font(.caption).foregroundStyle(.white.opacity(0.48))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct ResultRow: View {
    let result: ScanResult
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: result.icon)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(result.color)
                .frame(width: 38, height: 38)
                .background(result.color.opacity(0.12), in: RoundedRectangle(cornerRadius: 11))
            VStack(alignment: .leading, spacing: 3) {
                Text(result.title).font(.subheadline.weight(.semibold)).foregroundStyle(.white)
                Text(result.detail).font(.caption).foregroundStyle(.white.opacity(0.5))
            }
            Spacer(minLength: 4)
            Text(result.status)
                .font(.caption2.weight(.bold))
                .foregroundStyle(result.color)
                .padding(.horizontal, 9).padding(.vertical, 6)
                .background(result.color.opacity(0.12), in: Capsule())
        }
        .padding(13)
        .background(.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 15))
    }
}

private struct ManualCheckRow: View {
    let icon: String
    let title: String
    let detail: String
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon).foregroundStyle(.cyan).frame(width: 25)
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.subheadline.weight(.medium)).foregroundStyle(.white)
                Text(detail).font(.caption).foregroundStyle(.white.opacity(0.5))
            }
            Spacer()
            Image(systemName: "arrow.up.right").font(.caption).foregroundStyle(.white.opacity(0.35))
        }
        .padding(14)
        .background(.white.opacity(0.035), in: RoundedRectangle(cornerRadius: 14))
    }
}
