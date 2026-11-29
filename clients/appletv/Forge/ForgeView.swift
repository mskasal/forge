import SwiftUI

private enum ForgeTab: String, CaseIterable {
    case inspect, printers

    var label: String {
        switch self {
        case .inspect: "Inspect"
        case .printers: "Printers"
        }
    }

    var iconName: String {
        switch self {
        case .inspect: "cube.transparent"
        case .printers: "printer.fill"
        }
    }
}

struct ForgeView: View {
    @Environment(ForgeStore.self) private var forge
    @AppStorage("forgeLight") private var presetName = LightPreset.studio.rawValue
    @AppStorage("forgeTheme") private var themeName = InstrumentTheme.dark.rawValue
    @AppStorage("forgeShowsGrid") private var showsGrid = true
    @State private var activeTab: ForgeTab = .inspect
    @State private var orbit = OrbitState()
    @State private var viewMode: ViewMode = .assembly
    @State private var isPlaying = false
    @State private var playbackSpeed: PlaybackSpeed = .normal
    @State private var asmProgress: Float = 1
    @State private var mechanismValues: [String: Double] = [:]
    @State private var runningMechanismId: String?
    @State private var inspecting = false
    @State private var revisionText = ""
    @State private var revisionBanner: String?
    @State private var confirmPrint = false
    @State private var result: (ok: Bool, message: String)?

    private var preset: LightPreset { LightPreset(rawValue: presetName) ?? .studio }
    private var theme: InstrumentTheme { InstrumentTheme(rawValue: themeName) ?? .dark }
    private var isTestingMechanism: Bool { runningMechanismId != nil }

    var body: some View {
        ScrollView(.vertical) {
            VStack(alignment: .leading, spacing: 28) {
                header

                if forge.needsSetup {
                    SetupCard()
                } else {
                    if let error = forge.error {
                        Label(error, systemImage: "wifi.exclamationmark")
                            .font(.callout)
                            .foregroundStyle(.red)
                    }

                    switch activeTab {
                    case .inspect:
                        viewerCard
                        libraryCard
                    case .printers:
                        HStack(alignment: .top, spacing: 28) {
                            printerCard
                            printCard
                        }
                        .frame(maxWidth: .infinity, alignment: .topLeading)
                    }
                }
            }
            .padding(.horizontal, 60)
            .padding(.vertical, 36)
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
        .onChange(of: forge.selectedProject) {
            orbit = OrbitState()
            viewMode = .assembly
            isPlaying = false
            asmProgress = 1
            runningMechanismId = nil
            mechanismValues = [:]
        }
        .onChange(of: forge.assembly) { _, newAssembly in
            runningMechanismId = nil
            if let controls = newAssembly?.controls {
                mechanismValues = Dictionary(uniqueKeysWithValues: controls.map { ($0.id, $0.defaultValue) })
            } else {
                mechanismValues = [:]
            }
        }
        .onChange(of: viewMode) { _, newMode in
            if newMode == .plate {
                isPlaying = false
                stopRunningMechanism()
            }
        }
        .task(id: isPlaying) {
            guard isPlaying else { return }
            while !Task.isCancelled && isPlaying {
                let steps = max(1, forge.assembly?.steps.filter(\.isAnimated).count ?? 1)
                let duration = max(2.4, Float(steps) * 1.4)
                asmProgress += (1.0 / 60.0) * playbackSpeed.rawValue / duration
                if asmProgress >= 1 { asmProgress = 0 }
                try? await Task.sleep(for: .milliseconds(16))
            }
        }
        .task(id: runningMechanismId) {
            guard let id = runningMechanismId,
                  let control = controls.first(where: { $0.id == id }) else { return }
            await animateMechanism(control)
        }
        .fullScreenCover(isPresented: $inspecting) {
            InspectView(
                file: forge.modelFile,
                title: inspectTitle,
                assembly: forge.assembly,
                orbit: $orbit,
                presetName: $presetName,
                themeName: $themeName,
                showsGrid: $showsGrid,
                viewMode: $viewMode,
                isPlaying: $isPlaying,
                speed: $playbackSpeed,
                progress: $asmProgress,
                mechanismValues: mechanismValues,
                runningMechanismId: runningMechanismId,
                activeMechanismReadout: isTestingMechanism ? activeControlReadout : nil,
                stepCounter: activeStepCounter,
                onTogglePlate: togglePlateMode,
                onTogglePlay: togglePlayback,
                onTriggerMechanism: triggerMechanism
            )
            .environment(forge)
        }
        .confirmationDialog(confirmTitle, isPresented: $confirmPrint, titleVisibility: .visible) {
            Button("Start print") { Task { result = await forge.startPrint() } }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text(confirmMessage)
        }
        .alert(result?.ok == true ? "Print started" : "Print failed",
               isPresented: Binding(get: { result != nil }, set: { if !$0 { result = nil } })) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(result?.message ?? "")
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(alignment: .center, spacing: 20) {
            Text("Forge").font(.largeTitle.bold())
            if !forge.needsSetup {
                HStack(spacing: 12) {
                    ForEach(ForgeTab.allCases, id: \.self) { tab in
                        Button {
                            activeTab = tab
                        } label: {
                            Label(tab.label, systemImage: tab.iconName)
                        }
                        .fixedSize(horizontal: true, vertical: false)
                        .buttonStyle(ChipStyle(isSelected: activeTab == tab, theme: theme))
                    }
                }
                .focusSection()
            }
            healthPill
            Spacer(minLength: 16)
            if !forge.needsSetup {
                Button("Hub settings") { forge.resetConnection() }
                    .fixedSize(horizontal: true, vertical: false)
                    .buttonStyle(ChipStyle(theme: theme))
            }
        }
    }

    private var healthPill: some View {
        let (text, color): (String, Color) = switch forge.health {
        case .idle: ("Printer ready", .green)
        case .printing: ("Printing", .orange)
        case .attention: ("Attention", .red)
        case .previewOnly: ("Preview only", .blue)
        case .unreachable: ("Unreachable", .gray)
        case .unknown: ("Connecting", .gray)
        }
        return Label(text, systemImage: "circle.fill")
            .font(.callout.bold())
            .foregroundStyle(color)
            .padding(.horizontal, 18)
            .padding(.vertical, 8)
            .background(color.opacity(0.16), in: .capsule)
    }

    // MARK: - Top Hero: Full-Width 3D Viewer

    private var viewerCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            if let meta = forge.selectedMeta {
                HStack(alignment: .center, spacing: 14) {
                    Rectangle()
                        .fill(theme.accentColor)
                        .frame(width: 4, height: 24)
                        .clipShape(.capsule)
                    Text(meta.project)
                        .font(.title3.bold())
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                        .truncationMode(.tail)
                    Text("v\(meta.version)")
                        .font(.system(.callout, design: .monospaced, weight: .semibold))
                        .monospacedDigit()
                        .foregroundStyle(theme.accentColor)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(theme.accentColor.opacity(0.14), in: .rect(cornerRadius: 8))
                    if let note = meta.note, !note.isEmpty {
                        Text("·")
                            .foregroundStyle(.secondary)
                        Text(note)
                            .font(.callout)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .truncationMode(.tail)
                    }
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 4)
            }

            Button { inspecting = forge.modelFile != nil } label: {
                ZStack {
                    theme.viewportBackground
                    if !inspecting {
                        ForgeModelView(
                            file: forge.modelFile,
                            orbit: orbit,
                            preset: preset,
                            theme: theme,
                            assembly: forge.assembly,
                            viewMode: viewMode,
                            isPlaying: isPlaying,
                            speed: playbackSpeed,
                            progress: asmProgress,
                            mechanismValues: mechanismValues,
                            showsGrid: showsGrid
                        )
                    }
                    if forge.modelFile == nil {
                        if forge.isLoadingModel {
                            ProgressView("Downloading model…")
                                .foregroundStyle(theme.secondaryText)
                        } else if !forge.hasLoaded {
                            ProgressView("Connecting…")
                                .foregroundStyle(theme.secondaryText)
                        } else if forge.projects.isEmpty {
                            Label("No projects yet", systemImage: "cube.transparent")
                                .foregroundStyle(theme.secondaryText)
                        } else {
                            Label("No USDZ preview in this version", systemImage: "cube.transparent")
                                .foregroundStyle(theme.secondaryText)
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 580)
                .overlay(alignment: .bottomTrailing) {
                    if forge.modelFile != nil {
                        Label("Full screen", systemImage: "arrow.up.left.and.arrow.down.right")
                            .font(.caption.bold())
                            .foregroundStyle(theme.primaryText)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(theme.overlaySurface, in: .capsule)
                            .overlay {
                                Capsule().strokeBorder(theme.borderColor, lineWidth: 1)
                            }
                            .padding(20)
                    }
                }
            }
            .buttonStyle(ViewerButtonStyle(theme: theme))

            HStack(spacing: 12) {
                if let asm = forge.assembly, asm.hasPlate || asm.hasAnimation || asm.hasControls {
                    if asm.hasPlate {
                        Button(viewMode.label) { togglePlateMode() }
                            .fixedSize(horizontal: true, vertical: false)
                            .buttonStyle(ChipStyle(isSelected: viewMode == .plate, theme: theme))
                    }
                    if asm.hasAnimation {
                        Button { togglePlayback() } label: {
                            Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                                .frame(width: 20)
                        }
                        .fixedSize(horizontal: true, vertical: false)
                        .buttonStyle(ChipStyle(isSelected: isPlaying, theme: theme))
                        Button(playbackSpeed.label) { playbackSpeed = playbackSpeed.next }
                            .fixedSize(horizontal: true, vertical: false)
                            .buttonStyle(ChipStyle(theme: theme))
                    }
                    ForEach(controls) { control in
                        MechanismButton(
                            control: control,
                            isRunning: runningMechanismId == control.id,
                            theme: theme
                        ) {
                            triggerMechanism(control)
                        }
                    }
                }
                Spacer(minLength: 12)
                Button { presetName = preset.next.rawValue } label: {
                    Label(preset.label, systemImage: "sun.max")
                }
                .fixedSize(horizontal: true, vertical: false)
                .buttonStyle(ChipStyle(theme: theme))
                Button { themeName = theme.next.rawValue } label: {
                    Label(theme.label, systemImage: theme.iconName)
                }
                .fixedSize(horizontal: true, vertical: false)
                .buttonStyle(ChipStyle(isSelected: theme != .dark, theme: theme))
                Button { showsGrid.toggle() } label: { Image(systemName: "grid") }
                    .fixedSize(horizontal: true, vertical: false)
                    .buttonStyle(ChipStyle(isSelected: showsGrid, theme: theme))
            }
            .focusSection()

            if shouldShowAnatomyCard {
                anatomyInfoCard
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
    }

    private var anatomyInfoCard: some View {
        let readouts = forge.assembly?.readouts ?? []
        return VStack(alignment: .leading, spacing: 0) {
            Rectangle()
                .fill(theme.accentColor)
                .frame(height: 3)

            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .center, spacing: 12) {
                    Text(isTestingMechanism ? "MECHANISM" : "ANATOMY")
                        .font(.system(.caption2, design: .monospaced, weight: .semibold))
                        .tracking(1.6)
                        .foregroundStyle(theme.accentColor)
                    Spacer(minLength: 12)
                    if let counter = activeStepCounter {
                        Text(counter)
                            .font(.system(.caption2, design: .monospaced, weight: .semibold))
                            .monospacedDigit()
                            .tracking(1.2)
                            .foregroundStyle(theme.secondaryText)
                    }
                }

                HStack(alignment: .center, spacing: 12) {
                    Text(activeStep?.displayName ?? "Anatomy")
                        .font(.headline)
                        .foregroundStyle(theme.primaryText)
                        .lineLimit(1)
                        .truncationMode(.tail)
                    if let badge = activeStepBadge {
                        Text(badge)
                            .font(.system(.caption, design: .monospaced, weight: .semibold))
                            .monospacedDigit()
                            .foregroundStyle(theme.fitBadgeColor)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 4)
                            .background(theme.fitBadgeColor.opacity(0.15), in: .rect(cornerRadius: 8))
                            .overlay {
                                RoundedRectangle(cornerRadius: 8)
                                    .strokeBorder(theme.fitBadgeColor.opacity(0.35), lineWidth: 1)
                            }
                    }
                    Spacer(minLength: 12)
                    if let readout = activeControlReadout, isTestingMechanism || !controls.isEmpty {
                        HStack(spacing: 8) {
                            Text("MECHANISM")
                                .font(.system(.caption2, design: .monospaced, weight: .semibold))
                                .tracking(1.2)
                                .foregroundStyle(isTestingMechanism ? theme.accentColor : theme.secondaryText)
                            Text(readout)
                                .font(.system(.callout, design: .monospaced, weight: .semibold))
                                .monospacedDigit()
                                .foregroundStyle(isTestingMechanism ? theme.accentColor : theme.primaryText)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .background(
                            isTestingMechanism ? theme.accentColor.opacity(0.15) : theme.badgeBackground,
                            in: .rect(cornerRadius: 10)
                        )
                        .overlay {
                            RoundedRectangle(cornerRadius: 10)
                                .strokeBorder(
                                    isTestingMechanism ? theme.accentColor.opacity(0.45) : theme.borderColor,
                                    lineWidth: 1
                                )
                        }
                    }
                }

                if let note = activeMechanismOrStepNote {
                    Text(note)
                        .font(.callout)
                        .foregroundStyle(theme.secondaryText)
                        .lineLimit(3)
                }

                if !readouts.isEmpty {
                    Rectangle()
                        .fill(theme.borderColor)
                        .frame(height: 1)
                    VStack(alignment: .leading, spacing: 10) {
                        Text("READOUTS")
                            .font(.system(.caption2, design: .monospaced, weight: .semibold))
                            .tracking(1.6)
                            .foregroundStyle(theme.secondaryText)
                        HStack(alignment: .top, spacing: 28) {
                            ForEach(readouts) { item in
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(item.label.uppercased())
                                        .font(.system(.caption2, design: .monospaced, weight: .medium))
                                        .tracking(1.0)
                                        .foregroundStyle(theme.secondaryText)
                                    Text(item.value)
                                        .font(.system(.callout, design: .monospaced, weight: .bold))
                                        .monospacedDigit()
                                        .foregroundStyle(theme.primaryText)
                                    if let detail = item.detail, !detail.isEmpty {
                                        Text(detail)
                                            .font(.caption2)
                                            .foregroundStyle(theme.secondaryText)
                                            .lineLimit(1)
                                    }
                                }
                            }
                            Spacer(minLength: 0)
                        }
                    }
                }
            }
            .padding(22)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.cardSurface)
        .clipShape(.rect(cornerRadius: 20))
        .overlay {
            RoundedRectangle(cornerRadius: 20)
                .strokeBorder(theme.borderColor, lineWidth: 1)
        }
    }

    private var printerCard: some View {
        let status = forge.printer
        return VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text(status?.displayName ?? "Printer")
                    .font(.headline)
                    .lineLimit(1)
                    .truncationMode(.tail)
                Spacer()
                Text(status?.state?.rawValue.capitalized ?? (forge.printers.isEmpty ? "None" : "—"))
                    .font(.headline)
                    .foregroundStyle(status?.state?.isBusy == true ? .orange : .green)
            }

            if forge.printers.count > 1 {
                HStack(spacing: 10) {
                    ForEach(forge.printers) { p in
                        Button(p.displayName) { forge.selectPrinter(p.id) }
                            .buttonStyle(ChipStyle(isSelected: p.id == forge.selectedPrinterId, theme: theme))
                    }
                }
            }

            if let status, status.state?.isBusy == true {
                HStack(alignment: .firstTextBaseline) {
                    Text("\(status.percent ?? 0)%")
                        .font(.system(size: 52, weight: .semibold, design: .rounded))
                        .foregroundStyle(.orange)
                    Spacer()
                    if let mins = status.remainingMinutes {
                        Text("\(mins) min left").font(.title3).foregroundStyle(.secondary)
                    }
                }
                ProgressView(value: Double(status.percent ?? 0), total: 100).tint(.orange)
            } else if let error = forge.printerError {
                Label(error, systemImage: "exclamationmark.triangle")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            VStack(spacing: 10) {
                factRow("Nozzle", tempText(status?.nozzleTemp, target: status?.nozzleTarget))
                Divider()
                factRow("Bed", tempText(status?.bedTemp, target: status?.bedTarget))
            }
        }
        .padding(26)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .background(.regularMaterial, in: .rect(cornerRadius: 24))
    }

    private var printCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Print").font(.headline)

            if let meta = forge.selectedMeta {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(alignment: .center, spacing: 12) {
                        Rectangle()
                            .fill(theme.accentColor)
                            .frame(width: 4, height: 24)
                            .clipShape(.capsule)
                        Text(meta.project)
                            .font(.title3.bold())
                            .foregroundStyle(.primary)
                            .lineLimit(1)
                            .truncationMode(.tail)
                        Text("v\(meta.version)")
                            .font(.system(.callout, design: .monospaced, weight: .semibold))
                            .monospacedDigit()
                            .foregroundStyle(theme.accentColor)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 3)
                            .background(theme.accentColor.opacity(0.16), in: .rect(cornerRadius: 8))
                        Spacer(minLength: 0)
                    }
                    if let note = meta.note, !note.isEmpty {
                        Text(note)
                            .font(.callout)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .truncationMode(.tail)
                            .padding(.leading, 16)
                    }
                }
                .padding(.vertical, 10)
                .padding(.horizontal, 14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(theme.accentColor.opacity(0.08), in: .rect(cornerRadius: 14))
                .overlay {
                    RoundedRectangle(cornerRadius: 14)
                        .strokeBorder(theme.accentColor.opacity(0.28), lineWidth: 1)
                }
            } else {
                Text("No model selected")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }

            VStack(spacing: 10) {
                factRow("Duration", forge.summary?.minutes.map { "~\($0) min" } ?? "—")
                Divider()
                factRow("Filament", forge.summary?.grams.map { "\($0.formatted(.number.precision(.fractionLength(0...1)))) g" } ?? "—")
                Divider()
                factRow("Plate", forge.summary?.bedType ?? "—")
                Divider()
                factRow("Print code", forge.printCode ?? "—", accent: forge.printCode != nil)
            }

            Button { confirmPrint = true } label: {
                Label(forge.isSubmittingPrint ? "Sending…" : "Print…", systemImage: "printer.fill")
                    .frame(maxWidth: .infinity)
            }
            .disabled(!forge.canPrint)

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Label("Voice revision", systemImage: "mic.fill")
                        .font(.caption.bold())
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(forge.sessionConnected ? "Chat listening" : "Queues on Hub")
                        .font(.caption2.bold())
                        .foregroundStyle(forge.sessionConnected ? .green : .secondary)
                }
                TextField("Hold Siri & speak to revise…", text: $revisionText)
                    .disabled(forge.selectedProject == nil || forge.isSubmittingRevision)
                    .onSubmit {
                        let prompt = revisionText.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !prompt.isEmpty else { return }
                        Task {
                            let res = await forge.submitRevision(prompt: prompt)
                            revisionBanner = res.message
                            if res.ok { revisionText = "" }
                        }
                    }
            }

            if let latestRev = forge.revisions.first {
                Label(
                    "\(latestRev.status.capitalized): \(latestRev.prompt)",
                    systemImage: forge.sessionConnected ? "bolt.horizontal.circle.fill" : "clock"
                )
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            } else if let banner = revisionBanner {
                Text(banner).font(.caption).foregroundStyle(.secondary).lineLimit(2)
            }

            if let blocker = forge.printBlocker {
                Label(blocker, systemImage: "lock.fill")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else if forge.printCode != nil {
                Text("Give this single-use code to your AI agent or press Print above.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(26)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .background(.regularMaterial, in: .rect(cornerRadius: 24))
    }

    // MARK: - Unified Bottom Library (Projects → Versions in One Card)

    @ViewBuilder
    private var libraryCard: some View {
        if !forge.projects.isEmpty {
            HStack(alignment: .top, spacing: 0) {
                // Left pane: Projects list
                VStack(alignment: .leading, spacing: 14) {
                    paneHeader("Projects", count: forge.projects.count)
                    ScrollView(.vertical, showsIndicators: false) {
                        LazyVStack(spacing: 8) {
                            ForEach(forge.projects) { p in
                                let selected = p.name == forge.selectedProject
                                Button {
                                    Task { await forge.select(project: p.name) }
                                } label: {
                                    HStack(spacing: 12) {
                                        Text(p.name)
                                            .font(.callout.weight(selected ? .semibold : .regular))
                                            .lineLimit(1)
                                            .truncationMode(.tail)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                        if let latest = p.latest {
                                            Text("v\(latest)")
                                                .font(.system(.caption, design: .monospaced, weight: .semibold))
                                                .monospacedDigit()
                                                .padding(.horizontal, 10)
                                                .padding(.vertical, 4)
                                                .background(.quaternary, in: .capsule)
                                        }
                                    }
                                    .padding(.horizontal, 18)
                                    .padding(.vertical, 14)
                                }
                                .buttonStyle(ListRowStyle(isSelected: selected, theme: theme))
                            }
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                    }
                }
                .padding(22)
                .frame(width: 500)
                .focusSection()

                Divider()
                    .padding(.vertical, 20)

                // Right pane: Selected project's versions
                VStack(alignment: .leading, spacing: 14) {
                    paneHeader(
                        forge.selectedProject.map { "\($0) — Versions" } ?? "Versions",
                        count: forge.versions.count
                    )
                    if forge.versions.isEmpty {
                        Spacer(minLength: 0)
                        Text("No versions yet")
                            .font(.callout)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, alignment: .center)
                        Spacer(minLength: 0)
                    } else {
                        ScrollView(.vertical, showsIndicators: false) {
                            LazyVStack(spacing: 8) {
                                ForEach(Array(forge.versions.enumerated()), id: \.element.id) { index, v in
                                    let selected = v.version == forge.selectedVersion
                                    Button {
                                        Task { await forge.select(version: v.version) }
                                    } label: {
                                        HStack(spacing: 16) {
                                            Text("v\(v.version)")
                                                .font(.system(.callout, design: .monospaced, weight: .bold))
                                                .monospacedDigit()
                                                .frame(width: 68, alignment: .leading)
                                            if index == 0 {
                                                Text("Latest")
                                                    .font(.caption2.weight(.semibold))
                                                    .padding(.horizontal, 9)
                                                    .padding(.vertical, 3)
                                                    .background(.quaternary, in: .capsule)
                                            }
                                            Text(v.note?.isEmpty == false ? v.note! : "No note")
                                                .font(.callout)
                                                .opacity(0.85)
                                                .lineLimit(1)
                                                .truncationMode(.tail)
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                            if v.hasPrintFile {
                                                Image(systemName: "printer.fill")
                                                    .font(.callout)
                                                    .opacity(0.75)
                                            }
                                        }
                                        .padding(.horizontal, 18)
                                        .padding(.vertical, 14)
                                    }
                                    .buttonStyle(ListRowStyle(isSelected: selected, theme: theme))
                                }
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                        }
                    }
                }
                .padding(22)
                .frame(maxWidth: .infinity)
                .focusSection()
            }
            .frame(maxWidth: .infinity)
            .frame(height: 460)
            .background(.regularMaterial, in: .rect(cornerRadius: 24))
        }
    }

    private func paneHeader(_ title: String, count: Int) -> some View {
        HStack(spacing: 12) {
            Text(title)
                .font(.headline)
                .lineLimit(1)
                .truncationMode(.tail)
            Spacer(minLength: 8)
            if count > 0 {
                Text("\(count)")
                    .font(.caption.monospacedDigit().weight(.semibold))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.white.opacity(0.08), in: .capsule)
            }
        }
        .padding(.horizontal, 10)
    }

    // MARK: - Helpers

    private func factRow(_ title: String, _ value: String, accent: Bool = false) -> some View {
        HStack {
            Text(title).foregroundStyle(.secondary)
            Spacer(minLength: 8)
            Text(value)
                .font(.system(.callout, design: .monospaced, weight: accent ? .bold : .regular))
                .monospacedDigit()
                .foregroundStyle(accent ? theme.accentColor : Color.primary)
                .lineLimit(1)
                .truncationMode(.tail)
        }
        .font(.callout)
    }

    private func tempText(_ current: Double?, target: Double?) -> String {
        guard let current else { return "—" }
        let base = "\(Int(current.rounded())) °C"
        guard let target, target > 0 else { return base }
        return "\(base) → \(Int(target.rounded())) °C"
    }

    private var controls: [MechanismControl] {
        forge.assembly?.controls ?? []
    }

    private var activeControl: MechanismControl? {
        if let id = runningMechanismId,
           let running = controls.first(where: { $0.id == id }) {
            return running
        }
        return controls.first
    }

    private var activeControlReadout: String? {
        guard let control = activeControl else { return nil }
        let value = mechanismValues[control.id] ?? control.defaultValue
        return "\(control.label) · \(control.formattedValue(value))"
    }

    private func togglePlateMode() {
        viewMode = viewMode == .assembly ? .plate : .assembly
        if viewMode == .plate {
            isPlaying = false
            stopRunningMechanism()
        }
    }

    private func togglePlayback() {
        if viewMode == .plate { viewMode = .assembly }
        stopRunningMechanism()
        if !isPlaying && asmProgress >= 0.99 { asmProgress = 0 }
        isPlaying.toggle()
    }

    private func stopRunningMechanism() {
        if let prevId = runningMechanismId,
           let prevControl = controls.first(where: { $0.id == prevId }) {
            mechanismValues[prevId] = prevControl.defaultValue
        }
        runningMechanismId = nil
    }

    private func triggerMechanism(_ control: MechanismControl) {
        if runningMechanismId == control.id {
            runningMechanismId = nil
            mechanismValues[control.id] = control.defaultValue
        } else {
            stopRunningMechanism()
            viewMode = .assembly
            isPlaying = false
            asmProgress = 1
            runningMechanismId = control.id
        }
    }

    private var activeStep: AssemblyStep? {
        guard let asm = forge.assembly else { return nil }
        let sorted = asm.steps.sorted { $0.step < $1.step }
        let animSteps = sorted.filter(\.isAnimated)
        if !animSteps.isEmpty && asmProgress < 0.999 {
            let idx = min(animSteps.count - 1, max(0, Int(asmProgress * Float(animSteps.count))))
            return animSteps[idx]
        }
        return sorted.first { ($0.note?.isEmpty == false) || ($0.fitBadge?.isEmpty == false) }
    }

    private var activeStepCounter: String? {
        guard let asm = forge.assembly else { return nil }
        let sorted = asm.steps.sorted { $0.step < $1.step }
        let animSteps = sorted.filter(\.isAnimated)
        let steps = animSteps.isEmpty ? sorted : animSteps
        guard !steps.isEmpty else { return nil }
        let current: Int
        if !animSteps.isEmpty && asmProgress < 0.999 {
            current = min(animSteps.count, max(1, Int(asmProgress * Float(animSteps.count)) + 1))
        } else if let step = activeStep, let idx = steps.firstIndex(where: { $0.id == step.id }) {
            current = idx + 1
        } else {
            current = steps.count
        }
        return String(format: "STEP %02d / %02d", current, steps.count)
    }

    private var activeStepNote: String? {
        guard let note = activeStep?.note, !note.isEmpty else { return nil }
        return note
    }

    private var activeStepBadge: String? {
        guard let badge = activeStep?.fitBadge, !badge.isEmpty else { return nil }
        return badge
    }

    private var activeMechanismOrStepNote: String? {
        if isTestingMechanism, let note = activeControl?.note, !note.isEmpty {
            return note
        }
        return activeStepNote
    }

    private var shouldShowAnatomyCard: Bool {
        guard viewMode == .assembly else { return false }
        let hasReadouts = !(forge.assembly?.readouts?.isEmpty ?? true)
        return activeStepNote != nil || activeStepBadge != nil || hasReadouts || isTestingMechanism
    }

    @MainActor
    private func animateMechanism(_ control: MechanismControl) async {
        func isStillActive() -> Bool {
            !Task.isCancelled && runningMechanismId == control.id
        }

        func glide(from start: Double, to end: Double, duration: Double) async -> Bool {
            guard abs(end - start) > 1e-6 else {
                mechanismValues[control.id] = end
                return isStillActive()
            }
            let frames = max(1, Int((duration * 60).rounded()))
            for frame in 1...frames {
                guard isStillActive() else { return false }
                let t = Double(frame) / Double(frames)
                let eased = t < 0.5 ? 4 * t * t * t : 1 - pow(-2 * t + 2, 3) / 2
                mechanismValues[control.id] = start + (end - start) * eased
                try? await Task.sleep(for: .milliseconds(16))
            }
            mechanismValues[control.id] = end
            return isStillActive()
        }

        let start = mechanismValues[control.id] ?? control.defaultValue
        if await glide(from: start, to: control.min, duration: 0.35),
           await glide(from: control.min, to: control.max, duration: 1.6) {
            try? await Task.sleep(for: .milliseconds(350))
            if isStillActive() {
                _ = await glide(from: control.max, to: control.defaultValue, duration: 1.4)
            }
        }
        mechanismValues[control.id] = control.defaultValue
        if runningMechanismId == control.id {
            runningMechanismId = nil
        }
    }

    private var inspectTitle: String {
        forge.selectedMeta.map { "\($0.project) · v\($0.version)" } ?? "Forge"
    }

    private var confirmTitle: String {
        forge.selectedMeta.map { "Print \($0.project) v\($0.version)?" } ?? "Start print?"
    }

    private var confirmMessage: String {
        let target = forge.printer?.displayName ?? "printer"
        return "Target: \(target). Ensure the build plate is empty, clean, and matches the sliced plate."
    }
}

private struct MechanismButton: View {
    let control: MechanismControl
    let isRunning: Bool
    let theme: InstrumentTheme
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(
                    systemName: isRunning
                        ? "stop.fill"
                        : (control.kind == "slide"
                            ? "arrow.left.and.right"
                            : "arrow.trianglehead.2.clockwise.rotate.90")
                )
                .frame(width: 20)
                Text(control.label)
            }
        }
        .fixedSize(horizontal: true, vertical: false)
        .buttonStyle(ChipStyle(isSelected: isRunning, theme: theme))
    }
}

private struct InspectView: View {
    let file: URL?
    let title: String
    let assembly: AssemblySpec?
    @Binding var orbit: OrbitState
    @Binding var presetName: String
    @Binding var themeName: String
    @Binding var showsGrid: Bool
    @Binding var viewMode: ViewMode
    @Binding var isPlaying: Bool
    @Binding var speed: PlaybackSpeed
    @Binding var progress: Float
    let mechanismValues: [String: Double]
    let runningMechanismId: String?
    let activeMechanismReadout: String?
    let stepCounter: String?
    let onTogglePlate: () -> Void
    let onTogglePlay: () -> Void
    let onTriggerMechanism: (MechanismControl) -> Void

    @State private var view = OrbitState()
    @Environment(\.dismiss) private var dismiss
    @State private var touch = RemoteTouch()
    @FocusState private var isCanvasFocused: Bool
    @FocusState private var isDrawerPrimaryFocused: Bool
    @State private var showControls = false

    private var preset: LightPreset { LightPreset(rawValue: presetName) ?? .studio }
    private var theme: InstrumentTheme { InstrumentTheme(rawValue: themeName) ?? .dark }
    private var controls: [MechanismControl] { assembly?.controls ?? [] }

    private var statusLine: String {
        var parts = [viewMode.label]
        if let stepCounter, viewMode == .assembly { parts.append(stepCounter) }
        parts.append(speed.label)
        parts.append("Light: \(preset.label)")
        parts.append(theme.label)
        return parts.joined(separator: " · ")
    }

    private func openControls() {
        withAnimation(.easeOut(duration: 0.2)) {
            showControls = true
        }
        isCanvasFocused = false
        isDrawerPrimaryFocused = true
    }

    private func closeControls() {
        withAnimation(.easeOut(duration: 0.2)) {
            showControls = false
        }
        isDrawerPrimaryFocused = false
        isCanvasFocused = true
    }

    var body: some View {
        ZStack {
            theme.viewportBackground.ignoresSafeArea()
            ForgeModelView(
                file: file,
                orbit: view,
                preset: preset,
                theme: theme,
                assembly: assembly,
                viewMode: viewMode,
                isPlaying: isPlaying,
                speed: speed,
                progress: progress,
                mechanismValues: mechanismValues,
                showsGrid: showsGrid,
                labelInset: 24
            )
            .ignoresSafeArea()

            if !showControls {
                Color.clear
                    .contentShape(Rectangle())
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .focusable()
                    .focused($isCanvasFocused)
            }
        }
        .overlay(alignment: .topLeading) {
            HStack(spacing: 0) {
                Rectangle()
                    .fill(theme.accentColor)
                    .frame(width: 4)
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.callout.bold())
                        .foregroundStyle(theme.primaryText)
                    Text(statusLine)
                        .font(.system(.caption2, design: .monospaced, weight: .medium))
                        .monospacedDigit()
                        .foregroundStyle(theme.secondaryText)
                    if let readout = activeMechanismReadout {
                        Text(readout)
                            .font(.system(.caption, design: .monospaced, weight: .semibold))
                            .monospacedDigit()
                            .foregroundStyle(theme.accentColor)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
            }
            .fixedSize(horizontal: true, vertical: true)
            .background(theme.overlaySurface)
            .clipShape(.rect(cornerRadius: 14))
            .overlay {
                RoundedRectangle(cornerRadius: 14)
                    .strokeBorder(theme.borderColor, lineWidth: 1)
            }
            .padding(.top, 24)
            .padding(.leading, 40)
            .allowsHitTesting(false)
        }
        .overlay(alignment: .topTrailing) {
            if !showControls {
                Button { openControls() } label: {
                    Label("Controls", systemImage: "slider.horizontal.3")
                }
                .fixedSize(horizontal: true, vertical: false)
                .buttonStyle(ChipStyle(theme: theme))
                .padding(.top, 24)
                .padding(.trailing, 40)
            }
        }
        .overlay(alignment: .bottomTrailing) {
            if !showControls {
                Text("Swipe: orbit · Click: controls · Menu: close")
                    .font(.system(.caption2, design: .monospaced, weight: .medium))
                    .foregroundStyle(theme.secondaryText)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(theme.overlaySurface, in: .capsule)
                    .overlay {
                        Capsule().strokeBorder(theme.borderColor, lineWidth: 1)
                    }
                    .padding(.bottom, 24)
                    .padding(.trailing, 40)
                    .allowsHitTesting(false)
            }
        }
        .overlay(alignment: .trailing) {
            if showControls {
                controlsDrawer
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            }
        }
        .onAppear {
            view = orbit
            isCanvasFocused = true
            touch.onDrag = { step in
                guard isCanvasFocused && !showControls else { return }
                view.rotate(dx: step.x * 1.6, dy: -step.y * 1.2)
            }
            touch.onClick = { zone in
                guard isCanvasFocused && !showControls else { return }
                switch zone {
                case .center:
                    openControls()
                case .up:
                    withAnimation(.easeInOut(duration: 0.3)) { view.zoom(by: 0.75) }
                case .down:
                    withAnimation(.easeInOut(duration: 0.3)) { view.zoom(by: 1 / 0.75) }
                case .left:
                    withAnimation(.easeInOut(duration: 0.3)) { view.rotate(dx: -.pi / 4, dy: 0) }
                case .right:
                    withAnimation(.easeInOut(duration: 0.3)) { view.rotate(dx: .pi / 4, dy: 0) }
                }
            }
            touch.start()
        }
        .onDisappear { touch.stop(); orbit = view }
        .onPlayPauseCommand {
            if assembly?.hasAnimation == true {
                onTogglePlay()
            } else {
                presetName = preset.next.rawValue
            }
        }
        .onExitCommand {
            if showControls {
                closeControls()
            } else {
                dismiss()
            }
        }
    }

    private func drawerSectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.system(.caption2, design: .monospaced, weight: .semibold))
            .tracking(1.6)
            .foregroundStyle(theme.secondaryText)
            .padding(.horizontal, 4)
    }

    private var controlsDrawer: some View {
        VStack(alignment: .leading, spacing: 0) {
            Rectangle()
                .fill(theme.accentColor)
                .frame(height: 3)

            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    if let asm = assembly, asm.hasPlate {
                        VStack(alignment: .leading, spacing: 8) {
                            drawerSectionHeader("MODE")
                            Button { onTogglePlate() } label: {
                                HStack(spacing: 8) {
                                    Label(
                                        viewMode.label,
                                        systemImage: viewMode == .plate ? "square.grid.2x2" : "cube.transparent"
                                    )
                                    .lineLimit(1)
                                    Spacer(minLength: 8)
                                    Text(viewMode == .plate ? "Plate" : "3D")
                                        .font(.system(.caption, design: .monospaced, weight: .semibold))
                                        .opacity(0.75)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .buttonStyle(DrawerButtonStyle(isSelected: viewMode == .plate, theme: theme))
                        }
                    }

                    if let asm = assembly, asm.hasAnimation {
                        VStack(alignment: .leading, spacing: 8) {
                            drawerSectionHeader("PLAYBACK")
                            Button { onTogglePlay() } label: {
                                HStack(spacing: 8) {
                                    Label(
                                        isPlaying ? "Pause" : "Play",
                                        systemImage: isPlaying ? "pause.fill" : "play.fill"
                                    )
                                    .lineLimit(1)
                                    Spacer(minLength: 8)
                                    if let stepCounter {
                                        Text(stepCounter)
                                            .font(.system(.caption2, design: .monospaced, weight: .semibold))
                                            .monospacedDigit()
                                            .opacity(0.75)
                                    }
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .buttonStyle(DrawerButtonStyle(isSelected: isPlaying, theme: theme))

                            Button { speed = speed.next } label: {
                                HStack(spacing: 8) {
                                    Label("Speed", systemImage: "gauge.with.needle")
                                        .lineLimit(1)
                                    Spacer(minLength: 8)
                                    Text(speed.label)
                                        .font(.system(.callout, design: .monospaced, weight: .semibold))
                                        .monospacedDigit()
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .buttonStyle(DrawerButtonStyle(theme: theme))
                        }
                    }

                    if !controls.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            drawerSectionHeader("MECHANISMS")
                            ForEach(controls) { control in
                                let val = mechanismValues[control.id] ?? control.defaultValue
                                let isRunning = runningMechanismId == control.id
                                Button { onTriggerMechanism(control) } label: {
                                    HStack(spacing: 8) {
                                        Label(
                                            control.label,
                                            systemImage: isRunning
                                                ? "stop.fill"
                                                : (control.kind == "slide"
                                                    ? "arrow.left.and.right"
                                                    : "arrow.trianglehead.2.clockwise.rotate.90")
                                        )
                                        .lineLimit(1)
                                        .truncationMode(.tail)
                                        Spacer(minLength: 8)
                                        Text(control.formattedValue(val))
                                            .font(.system(.callout, design: .monospaced, weight: .semibold))
                                            .monospacedDigit()
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                }
                                .buttonStyle(DrawerButtonStyle(isSelected: isRunning, theme: theme))
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        drawerSectionHeader("VIEW")
                        Button { presetName = preset.next.rawValue } label: {
                            HStack(spacing: 8) {
                                Label("Lighting", systemImage: "sun.max")
                                    .lineLimit(1)
                                Spacer(minLength: 8)
                                Text(preset.label)
                                    .font(.system(.callout, design: .monospaced, weight: .medium))
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .buttonStyle(DrawerButtonStyle(theme: theme))
                        .focused($isDrawerPrimaryFocused)

                        Button { themeName = theme.next.rawValue } label: {
                            HStack(spacing: 8) {
                                Label("Theme", systemImage: theme.iconName)
                                    .lineLimit(1)
                                Spacer(minLength: 8)
                                Text(theme.label)
                                    .font(.system(.callout, design: .monospaced, weight: .medium))
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .buttonStyle(DrawerButtonStyle(isSelected: theme != .dark, theme: theme))

                        Button { showsGrid.toggle() } label: {
                            HStack(spacing: 8) {
                                Label("Grid", systemImage: "grid")
                                    .lineLimit(1)
                                Spacer(minLength: 8)
                                Text(showsGrid ? "On" : "Off")
                                    .font(.system(.callout, design: .monospaced, weight: .medium))
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .buttonStyle(DrawerButtonStyle(isSelected: showsGrid, theme: theme))

                        Button {
                            withAnimation(.easeInOut(duration: 0.3)) { view = OrbitState() }
                        } label: {
                            HStack(spacing: 8) {
                                Label("Reset View", systemImage: "scope")
                                    .lineLimit(1)
                                Spacer(minLength: 8)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .buttonStyle(DrawerButtonStyle(theme: theme))
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 18)
            }

            Rectangle()
                .fill(theme.borderColor)
                .frame(height: 1)

            VStack(spacing: 8) {
                Button { closeControls() } label: {
                    HStack(spacing: 8) {
                        Label("Hide Controls", systemImage: "chevron.right.to.line")
                            .lineLimit(1)
                        Spacer(minLength: 8)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .buttonStyle(DrawerButtonStyle(theme: theme))

                Button { dismiss() } label: {
                    HStack(spacing: 8) {
                        Label("Exit Full Screen", systemImage: "xmark")
                            .lineLimit(1)
                        Spacer(minLength: 8)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .buttonStyle(DrawerButtonStyle(theme: theme))
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 16)
        }
        .frame(width: 340)
        .frame(maxHeight: .infinity)
        .background(theme.overlaySurface)
        .clipShape(.rect(cornerRadius: 20))
        .overlay {
            RoundedRectangle(cornerRadius: 20)
                .strokeBorder(theme.borderColor, lineWidth: 1)
        }
        .padding(.vertical, 24)
        .padding(.trailing, 28)
        .focusSection()
    }
}

private struct SetupCard: View {
    @Environment(ForgeStore.self) private var forge
    @State private var url = ""
    @State private var token = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            Label("Connect to Forge Hub", systemImage: "network")
                .font(.headline)
            Text("Enter your local Forge Hub URL (for example http://192.168.1.20:8590) and your appletv or owner token. The token is stored in Keychain only.")
                .font(.callout).foregroundStyle(.secondary)
            TextField("http://192.168.1.20:8590", text: $url)
            SecureField("Hub token", text: $token)
            Button("Save & Connect") { Task { await forge.saveConnection(url: url, token: token) } }
                .disabled(url.trimmingCharacters(in: .whitespaces).isEmpty || token.trimmingCharacters(in: .whitespaces).isEmpty)
            if let error = forge.error {
                Label(error, systemImage: "exclamationmark.triangle").foregroundStyle(.red)
            }
        }
        .onAppear { if url.isEmpty { url = forge.hubURLString } }
        .padding(32)
        .frame(maxWidth: 1100, alignment: .leading)
        .background(.regularMaterial, in: .rect(cornerRadius: 24))
    }
}

private struct ListRowStyle: ButtonStyle {
    var isSelected = false
    var theme: InstrumentTheme = .dark

    func makeBody(configuration: Configuration) -> some View {
        StyledBody(configuration: configuration, isSelected: isSelected, theme: theme)
    }

    private struct StyledBody: View {
        let configuration: Configuration
        let isSelected: Bool
        let theme: InstrumentTheme
        @Environment(\.isFocused) private var isFocused

        var body: some View {
            configuration.label
                .frame(maxWidth: .infinity, alignment: .leading)
                .foregroundStyle(isFocused ? Color.black : Color.primary)
                .background(
                    isFocused
                        ? Color.white
                        : (isSelected ? theme.accentColor.opacity(0.22) : Color.primary.opacity(0.06)),
                    in: .rect(cornerRadius: 14)
                )
                .overlay(alignment: .leading) {
                    if isSelected && !isFocused {
                        Capsule()
                            .fill(theme.accentColor)
                            .frame(width: 4, height: 24)
                            .padding(.leading, 4)
                    }
                }
                .scaleEffect(isFocused ? 1.02 : 1)
                .shadow(color: isFocused ? .black.opacity(0.35) : .clear, radius: 10, y: 5)
                .animation(.easeOut(duration: 0.14), value: isFocused)
        }
    }
}

private struct ViewerButtonStyle: ButtonStyle {
    var theme: InstrumentTheme = .dark
    func makeBody(configuration: Configuration) -> some View { StyledBody(configuration: configuration, theme: theme) }
    private struct StyledBody: View {
        let configuration: Configuration
        let theme: InstrumentTheme
        @Environment(\.isFocused) private var isFocused
        var body: some View {
            configuration.label
                .background(theme.viewportBackground, in: .rect(cornerRadius: 24))
                .clipShape(.rect(cornerRadius: 24))
                .overlay {
                    RoundedRectangle(cornerRadius: 24)
                        .strokeBorder(
                            isFocused ? (theme.isLight ? theme.accentColor : Color.white) : theme.borderColor,
                            lineWidth: isFocused ? 4 : 1
                        )
                }
                .scaleEffect(isFocused ? 1.01 : 1)
                .animation(.easeOut(duration: 0.15), value: isFocused)
        }
    }
}

private struct ChipStyle: ButtonStyle {
    var isSelected = false
    var theme: InstrumentTheme = .dark

    func makeBody(configuration: Configuration) -> some View {
        StyledBody(configuration: configuration, isSelected: isSelected, theme: theme)
    }

    private struct StyledBody: View {
        let configuration: Configuration
        let isSelected: Bool
        let theme: InstrumentTheme
        @Environment(\.isFocused) private var isFocused

        private var foreground: Color {
            if isFocused {
                return theme.isLight ? .white : .black
            }
            return theme.primaryText
        }

        private var background: Color {
            if isFocused {
                return theme.isLight ? theme.primaryText : .white
            }
            if isSelected {
                return theme.accentColor.opacity(theme.isLight ? 0.22 : 0.28)
            }
            return theme.cardSurface
        }

        private var strokeColor: Color {
            if isFocused {
                return theme.accentColor
            }
            return isSelected ? theme.accentColor : theme.borderColor
        }

        private var strokeWidth: CGFloat {
            if isFocused { return 2 }
            return isSelected ? 1.5 : 1
        }

        var body: some View {
            configuration.label
                .font(.callout.weight(.medium))
                .lineLimit(1)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .foregroundStyle(foreground)
                .background(background, in: .capsule)
                .overlay {
                    Capsule()
                        .strokeBorder(strokeColor, lineWidth: strokeWidth)
                }
                .scaleEffect(isFocused ? 1.05 : 1)
                .shadow(color: isFocused ? .black.opacity(0.3) : .clear, radius: 10, y: 4)
                .animation(.easeOut(duration: 0.14), value: isFocused)
        }
    }
}

private struct DrawerButtonStyle: ButtonStyle {
    var isSelected = false
    var theme: InstrumentTheme = .dark

    func makeBody(configuration: Configuration) -> some View {
        StyledBody(configuration: configuration, isSelected: isSelected, theme: theme)
    }

    private struct StyledBody: View {
        let configuration: Configuration
        let isSelected: Bool
        let theme: InstrumentTheme
        @Environment(\.isFocused) private var isFocused

        private var foreground: Color {
            if isFocused {
                return theme.isLight ? .white : .black
            }
            return theme.primaryText
        }

        private var background: Color {
            if isFocused {
                return theme.isLight ? theme.primaryText : .white
            }
            if isSelected {
                return theme.accentColor.opacity(theme.isLight ? 0.22 : 0.28)
            }
            return theme.cardSurface
        }

        private var strokeColor: Color {
            if isFocused {
                return theme.accentColor
            }
            return isSelected ? theme.accentColor : theme.borderColor
        }

        private var strokeWidth: CGFloat {
            if isFocused { return 2 }
            return isSelected ? 1.5 : 1
        }

        var body: some View {
            configuration.label
                .font(.callout.weight(.medium))
                .lineLimit(1)
                .padding(.horizontal, 16)
                .padding(.vertical, 11)
                .frame(maxWidth: .infinity, alignment: .leading)
                .foregroundStyle(foreground)
                .background(background, in: .rect(cornerRadius: 12))
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(strokeColor, lineWidth: strokeWidth)
                }
                .scaleEffect(isFocused ? 1.02 : 1)
                .shadow(color: isFocused ? .black.opacity(0.3) : .clear, radius: 8, y: 3)
                .animation(.easeOut(duration: 0.14), value: isFocused)
        }
    }
}
