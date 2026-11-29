import GameController
import RealityKit
import SwiftUI

enum InstrumentTheme: String, CaseIterable, Identifiable, Sendable {
    case dark, blueprint, paper
    var id: String { rawValue }

    var label: String {
        switch self {
        case .dark: "Dark"
        case .blueprint: "Blueprint"
        case .paper: "Paper"
        }
    }

    var iconName: String {
        switch self {
        case .dark: "moon.fill"
        case .blueprint: "ruler"
        case .paper: "doc.plaintext"
        }
    }

    var next: InstrumentTheme {
        let all = Self.allCases
        return all[(all.firstIndex(of: self)! + 1) % all.count]
    }

    var isLight: Bool { self == .paper }

    var viewportBackground: Color {
        switch self {
        case .dark: Color(red: 0x14 / 255.0, green: 0x16 / 255.0, blue: 0x19 / 255.0)
        case .blueprint: Color(red: 0x0D / 255.0, green: 0x1A / 255.0, blue: 0x2B / 255.0)
        case .paper: Color(red: 0xF2 / 255.0, green: 0xEE / 255.0, blue: 0xE5 / 255.0)
        }
    }

    var accentColor: Color {
        switch self {
        case .dark: Color(red: 0xE8 / 255.0, green: 0xA8 / 255.0, blue: 0x38 / 255.0)
        case .blueprint: Color(red: 0x5E / 255.0, green: 0xC8 / 255.0, blue: 0xFF / 255.0)
        case .paper: Color(red: 0xC4 / 255.0, green: 0x6D / 255.0, blue: 0x1B / 255.0)
        }
    }

    var overlaySurface: Color {
        switch self {
        case .dark: Color(red: 0x18 / 255.0, green: 0x1B / 255.0, blue: 0x20 / 255.0).opacity(0.88)
        case .blueprint: Color(red: 0x0B / 255.0, green: 0x18 / 255.0, blue: 0x29 / 255.0).opacity(0.90)
        case .paper: Color(red: 0xFA / 255.0, green: 0xF7 / 255.0, blue: 0xF0 / 255.0).opacity(0.94)
        }
    }

    var cardSurface: Color {
        switch self {
        case .dark: Color(red: 0x18 / 255.0, green: 0x1B / 255.0, blue: 0x20 / 255.0).opacity(0.94)
        case .blueprint: Color(red: 0x0F / 255.0, green: 0x20 / 255.0, blue: 0x36 / 255.0).opacity(0.94)
        case .paper: Color(red: 0xF7 / 255.0, green: 0xF3 / 255.0, blue: 0xEA / 255.0).opacity(0.96)
        }
    }

    var borderColor: Color {
        switch self {
        case .dark: Color.white.opacity(0.14)
        case .blueprint: Color(red: 0x5E / 255.0, green: 0xC8 / 255.0, blue: 0xFF / 255.0).opacity(0.24)
        case .paper: Color(red: 0x1E / 255.0, green: 0x1B / 255.0, blue: 0x16 / 255.0).opacity(0.18)
        }
    }

    var primaryText: Color {
        switch self {
        case .dark: Color(red: 0xF2 / 255.0, green: 0xF3 / 255.0, blue: 0xF5 / 255.0)
        case .blueprint: Color(red: 0xE8 / 255.0, green: 0xF4 / 255.0, blue: 0xFF / 255.0)
        case .paper: Color(red: 0x1A / 255.0, green: 0x18 / 255.0, blue: 0x15 / 255.0)
        }
    }

    var secondaryText: Color {
        switch self {
        case .dark: Color(red: 0xA3 / 255.0, green: 0xAB / 255.0, blue: 0xB6 / 255.0)
        case .blueprint: Color(red: 0x8F / 255.0, green: 0xB8 / 255.0, blue: 0xDA / 255.0)
        case .paper: Color(red: 0x56 / 255.0, green: 0x50 / 255.0, blue: 0x46 / 255.0)
        }
    }

    var badgeBackground: Color {
        switch self {
        case .dark: Color.white.opacity(0.08)
        case .blueprint: Color(red: 0x5E / 255.0, green: 0xC8 / 255.0, blue: 0xFF / 255.0).opacity(0.12)
        case .paper: Color(red: 0x1A / 255.0, green: 0x18 / 255.0, blue: 0x15 / 255.0).opacity(0.08)
        }
    }

    var fitBadgeColor: Color {
        switch self {
        case .dark: Color(red: 0x4E / 255.0, green: 0xC9 / 255.0, blue: 0x7A / 255.0)
        case .blueprint: Color(red: 0x5E / 255.0, green: 0xE6 / 255.0, blue: 0xB8 / 255.0)
        case .paper: Color(red: 0x1F / 255.0, green: 0x7A / 255.0, blue: 0x4C / 255.0)
        }
    }

    var gridMinorColor: UIColor {
        switch self {
        case .dark: UIColor(red: 0.16, green: 0.18, blue: 0.21, alpha: 1)
        case .blueprint: UIColor(red: 0.11, green: 0.23, blue: 0.37, alpha: 1)
        case .paper: UIColor(red: 0.80, green: 0.77, blue: 0.71, alpha: 1)
        }
    }

    var gridMajorColor: UIColor {
        switch self {
        case .dark: UIColor(red: 0.27, green: 0.30, blue: 0.34, alpha: 1)
        case .blueprint: UIColor(red: 0.20, green: 0.42, blue: 0.62, alpha: 1)
        case .paper: UIColor(red: 0.64, green: 0.61, blue: 0.55, alpha: 1)
        }
    }

    var gridPlateColor: UIColor {
        switch self {
        case .dark: UIColor(red: 0.64, green: 0.50, blue: 0.26, alpha: 1)
        case .blueprint: UIColor(red: 0.37, green: 0.78, blue: 1.0, alpha: 1)
        case .paper: UIColor(red: 0.42, green: 0.38, blue: 0.33, alpha: 1)
        }
    }

    var xAxisColor: UIColor {
        isLight
            ? UIColor(red: 0.76, green: 0.22, blue: 0.20, alpha: 1)
            : UIColor(red: 0.85, green: 0.30, blue: 0.30, alpha: 1)
    }

    var yAxisColor: UIColor {
        isLight
            ? UIColor(red: 0.18, green: 0.56, blue: 0.28, alpha: 1)
            : UIColor(red: 0.35, green: 0.75, blue: 0.40, alpha: 1)
    }

    var zAxisColor: UIColor {
        isLight
            ? UIColor(red: 0.20, green: 0.40, blue: 0.78, alpha: 1)
            : UIColor(red: 0.35, green: 0.55, blue: 0.95, alpha: 1)
    }
}

enum LightPreset: String, CaseIterable, Identifiable {
    case studio, top, side, camera, flat
    var id: String { rawValue }

    var label: String {
        switch self {
        case .studio: "Studio"
        case .top: "Top"
        case .side: "Side"
        case .camera: "Camera"
        case .flat: "Flat"
        }
    }

    enum Direction { case vector(SIMD3<Float>), camera }
    struct Light { let intensity: Float; let direction: Direction }

    var hemi: Float {
        switch self {
        case .studio: 0.6
        case .top: 0.35
        case .side: 0.12
        case .camera: 0.35
        case .flat: 1.6
        }
    }

    var key: Light {
        switch self {
        case .studio: Light(intensity: 1.2, direction: .vector([1, 1.6, 1.2]))
        case .top: Light(intensity: 1.4, direction: .vector([0.15, 1, 0.1]))
        case .side: Light(intensity: 1.2, direction: .vector([1, 0.12, 0.25]))
        case .camera: Light(intensity: 1.2, direction: .camera)
        case .flat: Light(intensity: 0, direction: .vector([0, 1, 0]))
        }
    }

    var fill: Light {
        switch self {
        case .studio: Light(intensity: 0.4, direction: .vector([-1.2, 0.6, 0.8]))
        case .top: Light(intensity: 0.2, direction: .vector([-1, 0.4, -0.6]))
        case .side: Light(intensity: 0.08, direction: .vector([-1, 0.2, 0]))
        case .camera: Light(intensity: 0.25, direction: .vector([-1, 1, -0.5]))
        case .flat: Light(intensity: 0, direction: .vector([0, 1, 0]))
        }
    }

    var rim: Light {
        switch self {
        case .studio: Light(intensity: 0.4, direction: .vector([0, 0.8, -1.5]))
        default: Light(intensity: 0, direction: .vector([0, 1, 0]))
        }
    }

    var next: LightPreset {
        let all = Self.allCases
        return all[(all.firstIndex(of: self)! + 1) % all.count]
    }
}

struct OrbitState: Equatable {
    var yaw: Float = .pi / 4
    var pitch: Float = 0.45
    var zoom: Float = 1

    static let pitchRange: ClosedRange<Float> = -1.2...1.45
    static let zoomRange: ClosedRange<Float> = 0.35...12

    mutating func rotate(dx: Float, dy: Float) {
        yaw -= dx
        pitch = (pitch + dy).clamped(to: Self.pitchRange)
    }

    mutating func zoom(by factor: Float) {
        zoom = (zoom * factor).clamped(to: Self.zoomRange)
    }

    var direction: SIMD3<Float> {
        [cos(pitch) * sin(yaw), sin(pitch), cos(pitch) * cos(yaw)]
    }
}

extension Comparable {
    func clamped(to range: ClosedRange<Self>) -> Self { min(max(self, range.lowerBound), range.upperBound) }
}

enum ViewMode: String, CaseIterable, Identifiable {
    case assembly, plate
    var id: String { rawValue }
    var label: String { self == .assembly ? "Anatomy" : "Print Plate" }
}

enum PlaybackSpeed: Float, CaseIterable, Identifiable {
    case slow = 0.5
    case normal = 1.0
    case fast = 2.0
    var id: Float { rawValue }
    var label: String {
        switch self {
        case .slow: "0.5×"
        case .normal: "1×"
        case .fast: "2×"
        }
    }
    var next: PlaybackSpeed {
        let all = Self.allCases
        return all[(all.firstIndex(of: self)! + 1) % all.count]
    }
}

struct ForgeModelView: View {
    let file: URL?
    let orbit: OrbitState
    let preset: LightPreset
    var theme: InstrumentTheme = .dark
    var assembly: AssemblySpec? = nil
    var viewMode: ViewMode = .assembly
    var isPlaying: Bool = false
    var speed: PlaybackSpeed = .normal
    var progress: Float = 1
    var mechanismValues: [String: Double] = [:]
    var showsGrid = true
    var labelInset: CGFloat = 20

    @State private var scene = ForgeScene()
    @State private var loadError: String?
    @State private var size: SIMD3<Float>?

    var body: some View {
        ZStack {
            theme.viewportBackground
            RealityView { content in
                content.camera = .virtual
                content.add(scene.root)
            } update: { _ in
                scene.applyAssembly(spec: assembly, mode: viewMode, progress: progress, mechanismValues: mechanismValues)
                scene.apply(orbit: orbit, preset: preset, showsGrid: showsGrid, theme: theme)
            }
        }
        .task(id: file) {
            loadError = nil
            size = nil
            guard let file else { scene.setModel(nil, theme: theme); return }
            do {
                let entity = try await Entity(contentsOf: file)
                size = scene.setModel(entity, theme: theme)
                scene.applyAssembly(spec: assembly, mode: viewMode, progress: progress, mechanismValues: mechanismValues)
                scene.apply(orbit: orbit, preset: preset, showsGrid: showsGrid, theme: theme)
            } catch {
                loadError = "Failed to load model."
            }
        }
        .overlay {
            if let loadError {
                Label(loadError, systemImage: "exclamationmark.triangle")
                    .foregroundStyle(theme.secondaryText)
            }
        }
        .overlay(alignment: .bottomLeading) {
            if showsGrid, let size {
                SizeLabel(size: size, gridStep: ForgeGrid.minorStep(for: size), theme: theme)
                    .padding(.leading, 20)
                    .padding(.bottom, labelInset)
            }
        }
    }
}

private struct SizeLabel: View {
    let size: SIMD3<Float>
    let gridStep: Float
    let theme: InstrumentTheme

    var body: some View {
        let mm = { (m: Float) in (Double(m) * 1000).formatted(.number.precision(.fractionLength(0...1))) }
        HStack(spacing: 0) {
            Rectangle()
                .fill(theme.accentColor)
                .frame(width: 4)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 8) {
                    Text("MODEL")
                        .font(.system(.caption2, design: .monospaced, weight: .semibold))
                        .tracking(1.2)
                        .foregroundStyle(theme.accentColor)
                    Text("\(mm(size.x)) × \(mm(size.z)) × \(mm(size.y)) mm")
                        .font(.system(.caption, design: .monospaced, weight: .semibold))
                        .monospacedDigit()
                        .foregroundStyle(theme.primaryText)
                }
                HStack(spacing: 8) {
                    Text("GRID STEP")
                        .font(.system(.caption2, design: .monospaced, weight: .medium))
                        .tracking(1.2)
                        .foregroundStyle(theme.secondaryText)
                    Text("\(mm(gridStep)) mm")
                        .font(.system(.caption2, design: .monospaced, weight: .semibold))
                        .monospacedDigit()
                        .foregroundStyle(theme.secondaryText)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
        }
        .fixedSize(horizontal: true, vertical: true)
        .background(theme.overlaySurface)
        .clipShape(.rect(cornerRadius: 12))
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(theme.borderColor, lineWidth: 1)
        }
    }
}

enum ForgeGrid {
    static let plate: Float = 0.256

    static func minorStep(for size: SIMD3<Float>) -> Float {
        let span = max(size.x, size.z, size.y)
        return [0.001, 0.002, 0.005, 0.01, 0.02].first { $0 >= span / 10 } ?? 0.05
    }

    static func entity(for bounds: BoundingBox, theme: InstrumentTheme = .dark) -> ModelEntity {
        let size = bounds.extents
        let minor = minorStep(for: size)
        let major = minor * 10
        let radius = max(length(size) / 2, 0.001)
        let width = radius * 0.004
        let y = bounds.min.y - radius * 0.002
        let cx = bounds.center.x, cz = bounds.center.z
        let half = plate / 2

        var minorQuads = Quads(), majorQuads = Quads(), plateQuads = Quads()
        var xAxis = Quads(), yAxis = Quads(), zAxis = Quads()

        let near = min(half, max(radius * 3, major))
        let lines = { (step: Float, extent: Float, into: inout Quads, w: Float, lift: Float) in
            let n = Int((extent / step).rounded(.down))
            for i in -n...n {
                let o = Float(i) * step
                into.add(from: [cx - extent, y + lift, cz + o], to: [cx + extent, y + lift, cz + o], width: w)
                into.add(from: [cx + o, y + lift, cz - extent], to: [cx + o, y + lift, cz + extent], width: w)
            }
        }
        lines(minor, near, &minorQuads, width, 0)
        lines(major, half, &majorQuads, width * 1.6, radius * 0.0005)

        let corners: [SIMD3<Float>] = [
            [cx - half, y, cz - half], [cx + half, y, cz - half],
            [cx + half, y, cz + half], [cx - half, y, cz + half],
        ]
        for i in 0..<4 {
            plateQuads.add(
                from: corners[i] + [0, radius * 0.001, 0],
                to: corners[(i + 1) % 4] + [0, radius * 0.001, 0],
                width: width * 3
            )
        }

        let axis = radius * 1.4, lift = radius * 0.0015
        let origin: SIMD3<Float> = [cx, y + lift, cz]
        xAxis.add(from: origin, to: origin + [axis, 0, 0], width: width * 3)
        yAxis.add(from: origin, to: origin + [0, 0, -axis], width: width * 3)
        zAxis.add(from: origin, to: origin + [0, axis, 0], width: width * 3, vertical: true)

        let parts: [(Quads, UIColor)] = [
            (minorQuads, theme.gridMinorColor),
            (majorQuads, theme.gridMajorColor),
            (plateQuads, theme.gridPlateColor),
            (xAxis, theme.xAxisColor),
            (yAxis, theme.yAxisColor),
            (zAxis, theme.zAxisColor),
        ]
        var descriptors: [MeshDescriptor] = []
        var materials: [any RealityKit.Material] = []
        for (quads, color) in parts where !quads.indices.isEmpty {
            var d = MeshDescriptor()
            d.positions = MeshBuffer(quads.positions)
            d.primitives = .triangles(quads.indices)
            d.materials = .allFaces(UInt32(materials.count))
            descriptors.append(d)
            var material = UnlitMaterial(color: color)
            material.faceCulling = .none
            materials.append(material)
        }
        guard let mesh = try? MeshResource.generate(from: descriptors) else { return ModelEntity() }
        return ModelEntity(mesh: mesh, materials: materials)
    }

    struct Quads {
        var positions: [SIMD3<Float>] = []
        var indices: [UInt32] = []

        mutating func add(from a: SIMD3<Float>, to b: SIMD3<Float>, width: Float, vertical: Bool = false) {
            let side: SIMD3<Float>
            if vertical {
                side = [width / 2, 0, 0]
                add(quadFrom: a, to: b, side: [0, 0, width / 2])
            } else {
                let d = normalize(b - a)
                side = [-d.z * width / 2, 0, d.x * width / 2]
            }
            add(quadFrom: a, to: b, side: side)
        }

        private mutating func add(quadFrom a: SIMD3<Float>, to b: SIMD3<Float>, side: SIMD3<Float>) {
            let base = UInt32(positions.count)
            positions += [a - side, a + side, b + side, b - side]
            indices += [base, base + 1, base + 2, base, base + 2, base + 3]
        }
    }
}

@MainActor
final class ForgeScene {
    let root = Entity()
    private let camera = PerspectiveCamera()
    private var model: Entity?
    private var baseMatrices: [ObjectIdentifier: float4x4] = [:]
    private var grid: ModelEntity?
    private var modelBounds: BoundingBox?
    private var activeTheme: InstrumentTheme = .dark
    private var center: SIMD3<Float> = .zero
    private var radius: Float = 0.05
    private let lights: [String: DirectionalLight]

    init() {
        var lights: [String: DirectionalLight] = [:]
        for name in ["key", "fill", "rim", "sky", "ground"] {
            let light = DirectionalLight()
            light.light.color = .white
            lights[name] = light
            root.addChild(light)
        }
        self.lights = lights
        camera.camera.fieldOfViewInDegrees = 40
        root.addChild(camera)
    }

    @discardableResult
    func setModel(_ entity: Entity?, theme: InstrumentTheme = .dark) -> SIMD3<Float>? {
        model?.removeFromParent()
        grid?.removeFromParent()
        model = entity
        baseMatrices = [:]
        grid = nil
        modelBounds = nil
        activeTheme = theme
        guard let entity else { return nil }
        root.addChild(entity)
        recordBaseMatrices(entity)
        let bounds = entity.visualBounds(relativeTo: root)
        modelBounds = bounds
        center = bounds.center
        radius = max(length(bounds.extents) / 2, 0.001)
        camera.camera.near = radius / 100
        camera.camera.far = max(radius * 100, ForgeGrid.plate * 10)
        let grid = ForgeGrid.entity(for: bounds, theme: theme)
        root.addChild(grid)
        self.grid = grid
        return bounds.extents
    }

    private func recordBaseMatrices(_ entity: Entity) {
        baseMatrices[ObjectIdentifier(entity)] = entity.transformMatrix(relativeTo: root)
        for child in entity.children {
            recordBaseMatrices(child)
        }
    }

    private static func safeUSDName(_ raw: String) -> String {
        String(raw.map { $0.isLetter || $0.isNumber ? $0 : "_" })
    }

    private static func cadToReality(_ v: [Float]) -> SIMD3<Float> {
        let x = v.count > 0 ? v[0] * 0.001 : 0
        let y = v.count > 1 ? v[1] * 0.001 : 0
        let z = v.count > 2 ? v[2] * 0.001 : 0
        // CAD Z-up mm -> RealityKit Y-up metres (matches ForgeGrid)
        return [x, z, -y]
    }

    private static func cadToReality(_ v: [Double]) -> SIMD3<Float> {
        cadToReality(v.map(Float.init))
    }

    private static func cadAxisToReality(_ v: [Double]) -> SIMD3<Float> {
        let x = v.count > 0 ? Float(v[0]) : 0
        let y = v.count > 1 ? Float(v[1]) : 0
        let z = v.count > 2 ? Float(v[2]) : 0
        let raw = SIMD3<Float>(x, z, -y)
        let len = length(raw)
        return len > 1e-6 ? raw / len : [0, 1, 0]
    }

    private static func cadEulerToReality(_ deg: [Float]) -> simd_quatf {
        let rx = (deg.count > 0 ? deg[0] : 0) * .pi / 180
        let ry = (deg.count > 1 ? deg[1] : 0) * .pi / 180
        let rz = (deg.count > 2 ? deg[2] : 0) * .pi / 180
        let qx = simd_quatf(angle: rx, axis: [1, 0, 0])
        let qy = simd_quatf(angle: ry, axis: [0, 0, -1])
        let qz = simd_quatf(angle: rz, axis: [0, 1, 0])
        return qz * qy * qx
    }

    private static func easeInOutCubic(_ t: Float) -> Float {
        t < 0.5 ? 4 * t * t * t : 1 - pow(-2 * t + 2, 3) / 2
    }

    private func findPart(_ name: String) -> Entity? {
        guard let model else { return nil }
        return model.findEntity(named: Self.safeUSDName(name)) ?? model.findEntity(named: name)
    }

    func applyAssembly(
        spec: AssemblySpec?,
        mode: ViewMode,
        progress: Float,
        mechanismValues: [String: Double] = [:]
    ) {
        guard model != nil, let spec else { return }
        let sorted = spec.steps.sorted { $0.step < $1.step }
        let animSteps = sorted.filter { $0.isAnimated }
        var nodes: [ObjectIdentifier: Entity] = [:]
        var deltas: [ObjectIdentifier: float4x4] = [:]

        for step in sorted {
            guard let node = findPart(step.part) else { continue }
            let oid = ObjectIdentifier(node)
            guard baseMatrices[oid] != nil else { continue }
            nodes[oid] = node
            var delta = matrix_identity_float4x4
            if mode == .plate, let plate = step.plate {
                let q = Self.cadEulerToReality(plate.rotDeg)
                let t = Self.cadToReality(plate.translateMm)
                delta = Transform(scale: .one, rotation: q, translation: t).matrix
            } else if step.isAnimated, let idx = animSteps.firstIndex(where: { $0.id == step.id }) {
                let count = Float(max(animSteps.count, 1))
                let localT = min(1, max(0, (progress - Float(idx) / count) * count))
                let e = 1 - Self.easeInOutCubic(localT)
                let slide = Self.cadToReality(step.slideMm) * e
                let pivot = Self.cadToReality(step.pivotMm)
                let q = Self.cadEulerToReality(step.rotateDeg.map { $0 * e })
                let toPivot = Transform(translation: pivot).matrix
                let fromPivot = Transform(translation: -pivot).matrix
                let rotMat = float4x4(q)
                let slideMat = Transform(translation: slide).matrix
                delta = slideMat * toPivot * rotMat * fromPivot
            }
            deltas[oid] = delta
        }

        if let controls = spec.controls, !controls.isEmpty {
            for control in controls {
                guard let node = findPart(control.part) else { continue }
                let oid = ObjectIdentifier(node)
                guard baseMatrices[oid] != nil else { continue }
                nodes[oid] = node
                if deltas[oid] == nil {
                    deltas[oid] = matrix_identity_float4x4
                }
                guard mode == .assembly, progress >= 0.999 else { continue }
                let value = mechanismValues[control.id] ?? control.defaultValue
                guard abs(value) > 1e-6 else { continue }
                let axis = Self.cadAxisToReality(control.axis)
                let mechDelta: float4x4
                switch control.kind {
                case "rotate":
                    let angle = Float(value) * .pi / 180
                    let q = simd_quatf(angle: angle, axis: axis)
                    let pivot = control.pivotMm.map(Self.cadToReality) ?? .zero
                    let toPivot = Transform(translation: pivot).matrix
                    let fromPivot = Transform(translation: -pivot).matrix
                    mechDelta = toPivot * float4x4(q) * fromPivot
                case "slide":
                    let offset = axis * (Float(value) * 0.001)
                    mechDelta = Transform(translation: offset).matrix
                default:
                    mechDelta = matrix_identity_float4x4
                }
                deltas[oid] = mechDelta * (deltas[oid] ?? matrix_identity_float4x4)
            }
        }

        for (oid, node) in nodes {
            guard let base = baseMatrices[oid], let delta = deltas[oid] else { continue }
            node.setTransformMatrix(delta * base, relativeTo: root)
        }
    }

    func apply(orbit: OrbitState, preset: LightPreset, showsGrid: Bool, theme: InstrumentTheme = .dark) {
        let eye = center + orbit.direction * radius * 3 * orbit.zoom
        camera.look(at: center, from: eye, relativeTo: root)
        if theme != activeTheme {
            activeTheme = theme
            if let bounds = modelBounds {
                grid?.removeFromParent()
                let newGrid = ForgeGrid.entity(for: bounds, theme: theme)
                newGrid.isEnabled = showsGrid
                root.addChild(newGrid)
                grid = newGrid
            }
        }
        if grid?.isEnabled != showsGrid { grid?.isEnabled = showsGrid }

        func place(_ name: String, _ light: LightPreset.Light) {
            guard let entity = lights[name] else { return }
            entity.light.intensity = light.intensity * 350
            let dir: SIMD3<Float> = switch light.direction {
            case .vector(let v): normalize(v)
            case .camera: orbit.direction
            }
            entity.look(at: center, from: center + dir * radius * 4, relativeTo: root)
        }
        place("key", preset.key)
        place("fill", preset.fill)
        place("rim", preset.rim)
        place("sky", .init(intensity: preset.hemi * 0.8, direction: .vector([0, 1, 0])))
        place("ground", .init(intensity: preset.hemi * 0.8 * 0.27, direction: .vector([0, -1, 0])))
    }
}

struct TouchTracker {
    static let deadZone: Float = 0.08
    static let maxStep: Float = 0.3
    static let newTouchGap: TimeInterval = 0.2

    private(set) var position: SIMD2<Float>?
    private(set) var isSliding = false
    private var lastTime: TimeInterval = 0
    private var travelled: Float = 0

    mutating func sample(_ point: SIMD2<Float>, at time: TimeInterval) -> SIMD2<Float>? {
        defer { lastTime = time }
        if point == .zero { end(); return nil }
        guard let previous = position,
              time - lastTime < Self.newTouchGap,
              length(point - previous) < Self.maxStep else {
            position = point; travelled = 0; isSliding = false; return nil
        }
        position = point
        let step = point - previous
        guard isSliding else {
            travelled += length(step)
            isSliding = travelled >= Self.deadZone
            return nil
        }
        return step
    }

    mutating func end() { position = nil; travelled = 0; isSliding = false }
}

enum ClickZone {
    case up, down, left, right, center

    init(_ point: SIMD2<Float>) {
        if max(abs(point.x), abs(point.y)) < 0.45 { self = .center }
        else if abs(point.y) >= abs(point.x) { self = point.y > 0 ? .up : .down }
        else { self = point.x > 0 ? .right : .left }
    }
}

@MainActor
final class RemoteTouch {
    var onDrag: ((SIMD2<Float>) -> Void)?
    var onClick: ((ClickZone) -> Void)?

    private var tracker = TouchTracker()
    private var observers: [NSObjectProtocol] = []

    func start() {
        GCController.controllers().forEach(attach)
        observers.append(NotificationCenter.default.addObserver(
            forName: .GCControllerDidConnect, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { GCController.controllers().forEach { self?.attach($0) } }
        })
    }

    func stop() {
        observers.forEach(NotificationCenter.default.removeObserver)
        observers = []
        GCController.controllers().forEach {
            $0.microGamepad?.dpad.valueChangedHandler = nil
            $0.microGamepad?.buttonA.pressedChangedHandler = nil
        }
        tracker.end()
    }

    private func attach(_ controller: GCController) {
        guard let pad = controller.microGamepad else { return }
        pad.reportsAbsoluteDpadValues = true
        pad.dpad.valueChangedHandler = { [weak self] _, x, y in
            let time = ProcessInfo.processInfo.systemUptime
            MainActor.assumeIsolated { self?.move(to: [x, y], at: time) }
        }
        pad.buttonA.pressedChangedHandler = { [weak self] _, _, pressed in
            guard pressed else { return }
            let point = SIMD2(pad.dpad.xAxis.value, pad.dpad.yAxis.value)
            MainActor.assumeIsolated { self?.click(at: point) }
        }
    }

    private func move(to point: SIMD2<Float>, at time: TimeInterval) {
        if let step = tracker.sample(point, at: time) { onDrag?(step) }
    }

    private func click(at point: SIMD2<Float>) {
        guard !tracker.isSliding else { return }
        onClick?(ClickZone(tracker.position ?? point))
    }
}
