import Foundation
import SwiftUI
import Combine
import Darwin

struct ScanResult: Identifiable {
    let id = UUID()
    let title: String
    let detail: String
    let status: String
    let icon: String
    let color: Color
}

@MainActor
final class SecurityScanner: ObservableObject {
    @Published private(set) var results: [ScanResult] = []
    @Published private(set) var score = 0
    @Published private(set) var hasScanned = false
    @Published private(set) var isScanning = false
    @Published private(set) var summary = "尚未运行检测"
    @Published private(set) var lastScanText = "点击下方按钮开始"

    func prepareIfNeeded() {
        if results.isEmpty {
            results = [
                ScanResult(title: "系统完整性 / 越狱迹象", detail: "尚未检测", status: "待检测", icon: "iphone", color: .cyan),
                ScanResult(title: "应用沙盒隔离", detail: "尚未检测", status: "待检测", icon: "lock.shield", color: .cyan),
                ScanResult(title: "调试器连接状态", detail: "尚未检测", status: "待检测", icon: "ladybug", color: .cyan),
                ScanResult(title: "配置文件与证书", detail: "需要在系统设置中人工核验", status: "需手动检查", icon: "doc.text.magnifyingglass", color: .orange)
            ]
        }
    }

    func runScan() {
        guard !isScanning else { return }
        isScanning = true
        DispatchQueue.global(qos: .userInitiated).async {
            let report = Self.performLocalChecks()
            Task { @MainActor in
                self.results = report.items
                self.score = report.score
                self.summary = report.summary
                self.lastScanText = "检测时间：\(Date.now.formatted(date: .abbreviated, time: .shortened))"
                self.hasScanned = true
                self.isScanning = false
            }
        }
    }

    private struct Report {
        let items: [ScanResult]
        let score: Int
        let summary: String
    }

    nonisolated private static func performLocalChecks() -> Report {
        let jailbreakPaths = [
            "/Applications/Cydia.app",
            "/Library/MobileSubstrate/MobileSubstrate.dylib",
            "/bin/bash",
            "/usr/sbin/sshd",
            "/etc/apt"
        ]
        let found = jailbreakPaths.filter { FileManager.default.fileExists(atPath: $0) }
        let sandboxOK = sandboxWriteCheck()
        let debugger = isDebuggerAttached()

        let jailbreakResult = ScanResult(
            title: "系统完整性 / 越狱迹象",
            detail: found.isEmpty ? "未发现常见越狱路径（非完整证明）" : "发现 \(found.count) 个可疑路径",
            status: found.isEmpty ? "未发现" : "需关注",
            icon: "iphone",
            color: found.isEmpty ? .green : .red
        )
        let sandboxResult = ScanResult(
            title: "应用沙盒隔离",
            detail: sandboxOK ? "应用写入测试仅限自身沙盒" : "沙盒写入测试异常",
            status: sandboxOK ? "正常" : "异常",
            icon: "lock.shield",
            color: sandboxOK ? .green : .red
        )
        let debugResult = ScanResult(
            title: "调试器连接状态",
            detail: debugger ? "检测到调试器连接" : "未检测到调试器连接",
            status: debugger ? "需关注" : "正常",
            icon: "ladybug",
            color: debugger ? .orange : .green
        )
        let manual = ScanResult(
            title: "配置文件与证书",
            detail: "iOS 不向普通 App 开放完整读取权限，请按下方路径检查",
            status: "需手动检查",
            icon: "doc.text.magnifyingglass",
            color: .orange
        )

        var score = 100
        if !found.isEmpty { score -= 55 }
        if !sandboxOK { score -= 25 }
        if debugger { score -= 10 }
        score = max(0, score)
        let summary = score >= 85 ? "未发现明显风险信号" : (score >= 60 ? "发现需要留意的信号" : "发现高风险信号，请进一步核查")
        return Report(items: [jailbreakResult, sandboxResult, debugResult, manual], score: score, summary: summary)
    }

    nonisolated private static func sandboxWriteCheck() -> Bool {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("arg_sandbox_test_\(UUID().uuidString)")
        do {
            try Data("ok".utf8).write(to: url, options: .atomic)
            try FileManager.default.removeItem(at: url)
            return true
        } catch {
            return false
        }
    }

    nonisolated private static func isDebuggerAttached() -> Bool {
        var info = kinfo_proc()
        var size = MemoryLayout<kinfo_proc>.stride
        var mib: [Int32] = [CTL_KERN, KERN_PROC, KERN_PROC_PID, getpid()]
        let result = sysctl(&mib, u_int(mib.count), &info, &size, nil, 0)
        return result == 0 && (info.kp_proc.p_flag & P_TRACED) != 0
    }
}
