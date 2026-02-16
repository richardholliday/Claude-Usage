import SwiftUI
import AppKit

@main
struct ClaudeUsageApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem?
    private var popover: NSPopover?
    private let viewModel = UsageViewModel()
    private var updateTimer: Timer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        setupStatusItem()
        setupPopover()
        updateStatusItemTitle()

        // Poll the viewModel state for status bar updates (lightweight — just reads two ints)
        updateTimer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.updateStatusItemTitle()
            }
        }
    }

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem?.button {
            button.action = #selector(togglePopover)
            button.target = self
        }
    }

    private func setupPopover() {
        let popover = NSPopover()
        popover.contentSize = NSSize(width: 360, height: 500)
        popover.behavior = .transient
        popover.animates = true
        popover.contentViewController = NSHostingController(
            rootView: PopoverContentView(viewModel: viewModel)
        )
        self.popover = popover
    }

    private func updateStatusItemTitle() {
        guard let button = statusItem?.button else { return }

        let pct = viewModel.highestPercentage
        let level = viewModel.worstWarningLevel

        let attributedString = NSMutableAttributedString()

        let symbolConfig = NSImage.SymbolConfiguration(pointSize: 12, weight: .medium)
        if let icon = NSImage(systemSymbolName: "sparkle", accessibilityDescription: "Claude Usage")?
            .withSymbolConfiguration(symbolConfig) {
            let iconAttachment = NSTextAttachment()
            iconAttachment.image = icon
            attributedString.append(NSAttributedString(attachment: iconAttachment))
            attributedString.append(NSAttributedString(string: " "))
        }

        let text = "\(pct)%"
        let color: NSColor
        switch level {
        case .normal: color = .systemGreen
        case .elevated: color = .systemYellow
        case .high: color = .systemOrange
        case .exceeded: color = .systemRed
        }

        let textAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: color,
            .font: NSFont.monospacedDigitSystemFont(ofSize: 12, weight: .medium),
        ]
        attributedString.append(NSAttributedString(string: text, attributes: textAttributes))

        button.attributedTitle = attributedString
    }

    @objc private func togglePopover() {
        guard let popover = popover, let button = statusItem?.button else { return }
        if popover.isShown {
            popover.performClose(nil)
        } else {
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            popover.contentViewController?.view.window?.makeKey()
        }
    }
}
