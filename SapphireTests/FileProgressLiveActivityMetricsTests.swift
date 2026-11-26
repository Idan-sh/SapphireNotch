//
//  FileProgressLiveActivityMetricsTests.swift
//  Sapphire
//

import AppKit
import SwiftUI
import Testing
@testable import Sapphire

struct FileProgressLiveActivityMetricsTests {
    @Test func statusTextCannotResizeTheDownloadIsland() {
        let regions = NotchActivityRegions(
            leading: AnyView(EmptyView()),
            trailing: AnyView(EmptyView()),
            bottom: nil,
            identity: AnyHashable("file"),
            bottomKind: "",
            bottomLeading: false,
            key: .init(content: .none, base: nil),
            horizontalPadding: 13,
            centerGap: 180,
            bandHeight: 32,
            lockedLeadingWidth: FileProgressLiveActivityMetrics.iconSide,
            lockedTrailingWidth: FileProgressLiveActivityMetrics.trailingWidth,
            onSizeChange: { _ in }
        )
        let kilobytes = regions.measuredSize(leadingWidth: 22, trailingWidth: 190)
        let megabytes = regions.measuredSize(leadingWidth: 80, trailingWidth: 640)
        #expect(kilobytes == megabytes)
        let half = FileProgressLiveActivityMetrics.trailingWidth
        #expect(kilobytes.width == ceil(half * 2 + 180 + 13 * 2))
    }

    @Test @MainActor func downloadStatusKeepsTheFixedRowWidth() {
        let speeds: [Double] = [999_000, 1_000_000, 1_200_000, 12_400_000]
        let names = ["a.dmg", String(repeating: "Very Long Download Name ", count: 4) + ".dmg"]
        var widths: [CGFloat] = []
        for name in names {
            for speed in speeds {
                let task = FileTransferTask(
                    fileURL: URL(fileURLWithPath: "/tmp/\(name)"),
                    fileName: name,
                    destinationURL: URL(fileURLWithPath: "/tmp/\(name)"),
                    currentSize: 4_000_000,
                    totalSize: 10_000_000,
                    speed: speed,
                    sourceType: .browserDownload,
                    app: .chrome,
                    timeRemaining: 90
                )
                let host = NSHostingView(rootView: AnyView(FileProgressLiveActivityView.right(for: .universalTransfer(task)).fixedSize()))
                widths.append((host.fittingSize.width * 100).rounded() / 100)
            }
        }
        #expect(Set(widths) == [FileProgressLiveActivityMetrics.trailingWidth])
    }

    @Test @MainActor func lockedDownloadHostKeepsItsWidthWhenTheStatusGrows() {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 900, height: 200),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        let container = NSView(frame: NSRect(x: 0, y: 0, width: 900, height: 200))
        window.contentView = container
        let host = NotchHostedContentView(
            rootView: AnyView(Text(verbatim: "999 KB/s").fixedSize()),
            sizing: .fitting
        )
        container.addSubview(host)
        host.lockWidth(FileProgressLiveActivityMetrics.trailingWidth)
        window.layoutIfNeeded()
        host.setRootView(AnyView(Text(verbatim: String(repeating: "100% · 1,023 KB/s · 99 h 59 min left", count: 4)).fixedSize()))
        window.layoutIfNeeded()
        #expect(host.frame.width == FileProgressLiveActivityMetrics.trailingWidth)
    }
}
