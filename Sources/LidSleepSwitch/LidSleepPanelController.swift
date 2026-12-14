import AppKit
import LidSleepCore

/// The single window of the app: shows the current mode and lets the user flip it.
@MainActor
final class LidSleepPanelController: NSObject {
    private let client: PmsetClient
    private let window: NSWindow

    private let iconView = NSImageView()
    private let titleLabel = NSTextField(labelWithString: "")
    private let captionLabel = NSTextField(labelWithString: "")
    private let switchLabel = NSTextField(labelWithString: "")
    private let hintLabel = NSTextField(labelWithString: "")
    private let statusLabel = NSTextField(labelWithString: "")
    private let toggle = NSSwitch()
    private let closeButton = NSButton(title: "", target: nil, action: nil)

    private var isBusy = false
    private var flashTask: Task<Void, Never>?

    init(client: PmsetClient = PmsetClient()) {
        self.client = client
        self.window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 420, height: 300),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        super.init()
        configureWindow()
        buildInterface()
        refreshFromSystem()
    }

    // MARK: - Presentation

    func show() {
        window.center()
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        refreshFromSystem()
    }

    private func configureWindow() {
        window.isReleasedWhenClosed = false
    }

    // MARK: - Interface

    private func buildInterface() {
        guard let contentView = window.contentView else { return }

        iconView.imageScaling = .scaleProportionallyUpOrDown
        iconView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            iconView.widthAnchor.constraint(equalToConstant: 52),
            iconView.heightAnchor.constraint(equalToConstant: 52),
        ])

        titleLabel.font = .systemFont(ofSize: 22, weight: .semibold)
        titleLabel.alignment = .center

        captionLabel.font = .systemFont(ofSize: 12.5)
        captionLabel.textColor = .secondaryLabelColor
        captionLabel.alignment = .center
        captionLabel.maximumNumberOfLines = 2
        captionLabel.lineBreakMode = .byWordWrapping
        captionLabel.translatesAutoresizingMaskIntoConstraints = false
        captionLabel.widthAnchor.constraint(equalToConstant: 330).isActive = true

        toggle.controlSize = .large
        toggle.target = self
        toggle.action = #selector(toggleChanged(_:))
        toggle.setAccessibilityLabel(L10n.string(.accessibilitySwitch))

        switchLabel.font = .systemFont(ofSize: 13.5)
        switchLabel.stringValue = L10n.string(.switchLabel)

        let switchRow = NSStackView(views: [toggle, switchLabel])
        switchRow.orientation = .horizontal
        switchRow.alignment = .centerY
        switchRow.spacing = 10

        statusLabel.font = .systemFont(ofSize: 11.5)
        statusLabel.textColor = .secondaryLabelColor
        statusLabel.alignment = .center
        statusLabel.maximumNumberOfLines = 2
        statusLabel.lineBreakMode = .byWordWrapping
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        statusLabel.widthAnchor.constraint(equalToConstant: 340).isActive = true
        statusLabel.heightAnchor.constraint(equalToConstant: 30).isActive = true

        let separator = NSBox()
        separator.boxType = .separator
        separator.translatesAutoresizingMaskIntoConstraints = false
        separator.widthAnchor.constraint(equalToConstant: 330).isActive = true

        hintLabel.font = .systemFont(ofSize: 11)
        hintLabel.textColor = .tertiaryLabelColor
        hintLabel.stringValue = L10n.string(.hintAuthorization)
        hintLabel.translatesAutoresizingMaskIntoConstraints = false

        closeButton.title = L10n.string(.buttonClose)
        closeButton.bezelStyle = .rounded
        closeButton.target = self
        closeButton.action = #selector(closeWindow(_:))
        closeButton.keyEquivalent = "\u{1b}"  // Esc closes the panel.
        closeButton.translatesAutoresizingMaskIntoConstraints = false

        let stack = NSStackView(views: [
            iconView, titleLabel, captionLabel, separator, switchRow, statusLabel,
        ])
        stack.orientation = .vertical
        stack.alignment = .centerX
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(stack)
        contentView.addSubview(hintLabel)
        contentView.addSubview(closeButton)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 28),
            stack.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            stack.leadingAnchor.constraint(
                greaterThanOrEqualTo: contentView.leadingAnchor, constant: 24),
            hintLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            hintLabel.centerYAnchor.constraint(equalTo: closeButton.centerYAnchor),
            hintLabel.trailingAnchor.constraint(
                lessThanOrEqualTo: closeButton.leadingAnchor, constant: -12),
            closeButton.trailingAnchor.constraint(
                equalTo: contentView.trailingAnchor, constant: -20),
            closeButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -16),
            closeButton.topAnchor.constraint(
                greaterThanOrEqualTo: stack.bottomAnchor, constant: 12),
        ])
    }

    // MARK: - State

    private func refreshFromSystem() {
        switch client.readMode() {
        case .success(let mode):
            apply(mode)
        case .failure:
            applyReadFailure()
        }
    }

    private func apply(_ mode: LidSleepMode) {
        toggle.isEnabled = !isBusy
        toggle.state = mode.isDefault ? .on : .off

        if mode.isDefault {
            titleLabel.stringValue = L10n.string(.modeDefaultTitle)
            captionLabel.stringValue = L10n.string(.modeDefaultCaption)
            iconView.image = NSImage(
                systemSymbolName: "moon.zzz.fill",
                accessibilityDescription: L10n.string(.modeDefaultTitle)
            )
            iconView.contentTintColor = .systemIndigo
            window.title = L10n.string(.windowTitleDefault)
        } else {
            titleLabel.stringValue = L10n.string(.modeAwakeTitle)
            captionLabel.stringValue = L10n.string(.modeAwakeCaption)
            iconView.image = NSImage(
                systemSymbolName: "laptopcomputer",
                accessibilityDescription: L10n.string(.modeAwakeTitle)
            )
            iconView.contentTintColor = .systemOrange
            window.title = L10n.string(.windowTitleAwake)
        }
    }

    private func applyReadFailure() {
        toggle.isEnabled = false
        titleLabel.stringValue = L10n.string(.errorReadFailedTitle)
        captionLabel.stringValue = L10n.string(.errorReadFailedBody)
        iconView.image = NSImage(
            systemSymbolName: "exclamationmark.triangle.fill",
            accessibilityDescription: nil
        )
        iconView.contentTintColor = .systemRed
        window.title = L10n.string(.appName)
    }

    // MARK: - Interaction

    @objc private func toggleChanged(_ sender: NSSwitch) {
        guard !isBusy else { return }
        let targetMode: LidSleepMode =
            sender.state == .off ? .stayAwakeWithLidClosed : .sleepOnLidClose

        setBusy(true, status: L10n.string(.statusWaiting))

        let client = self.client
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let result = client.apply(targetMode)
            guard let self else { return }
            Task { @MainActor in
                self.finish(result, targetMode: targetMode)
            }
        }
    }

    private func finish(_ result: Result<Void, LidSwitchError>, targetMode: LidSleepMode) {
        setBusy(false)
        refreshFromSystem()

        switch result {
        case .success:
            flash(
                targetMode.isDefault
                    ? L10n.string(.statusSwitchedDefault)
                    : L10n.string(.statusSwitchedAwake),
                color: .systemGreen
            )
        case .failure(.authorizationCancelled):
            flash(L10n.string(.statusCancelled), color: .secondaryLabelColor)
        case .failure(let error):
            showStatus(message(for: error), color: .systemRed)
        }
    }

    private func message(for error: LidSwitchError) -> String {
        switch error {
        case .authorizationCancelled:
            return L10n.string(.statusCancelled)
        case .stateUnreadable:
            return L10n.string(.errorReadFailedBody)
        case .processLaunchFailed(_, let message), .commandFailed(_, let message):
            return message.isEmpty ? CLI.usage : message
        }
    }

    private func setBusy(_ busy: Bool, status: String? = nil) {
        isBusy = busy
        toggle.isEnabled = !busy
        if let status {
            showStatus(status, color: .secondaryLabelColor)
        }
    }

    private func showStatus(_ text: String, color: NSColor) {
        flashTask?.cancel()
        statusLabel.stringValue = text
        statusLabel.textColor = color
    }

    private func flash(_ text: String, color: NSColor, seconds: Double = 6) {
        showStatus(text, color: color)
        flashTask = Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(seconds))
            guard !Task.isCancelled else { return }
            self?.statusLabel.stringValue = ""
        }
    }

    @objc private func closeWindow(_ sender: Any?) {
        window.performClose(nil)
    }
}
