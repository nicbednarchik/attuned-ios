import SwiftUI

// MARK: - Map Node

struct MapNode: Identifiable {
    let id: UUID
    var text: String
    var nx: CGFloat      // normalized x position 0…1
    var ny: CGFloat      // normalized y position 0…1
    var colorIndex: Int  // index into MapVM.palette

    init(id: UUID = UUID(), text: String, nx: CGFloat, ny: CGFloat, colorIndex: Int) {
        self.id = id
        self.text = text
        self.nx = nx
        self.ny = ny
        self.colorIndex = colorIndex
    }
}

// MARK: - Map Edge

struct MapEdge: Identifiable {
    let id: UUID
    let fromID: UUID
    let toID: UUID
    var label: String

    init(id: UUID = UUID(), fromID: UUID, toID: UUID, label: String = "") {
        self.id = id
        self.fromID = fromID
        self.toID = toID
        self.label = label
    }
}

// MARK: - Map View Model

class MapVM: ObservableObject {
    @Published var nodes: [MapNode] = []
    @Published var edges: [MapEdge] = []
    @Published var connectMode = false
    @Published var connectSourceID: UUID? = nil
    @Published var hideLabels = false

    static let maxNodes = 10

    static let palette: [Color] = [
        Color(red: 0.96, green: 0.65, blue: 0.55),  // coral
        Color(red: 0.95, green: 0.75, blue: 0.85),  // pink
        Color(red: 0.70, green: 0.82, blue: 0.95),  // blue
        Color(red: 0.95, green: 0.88, blue: 0.62),  // yellow
        Color(red: 0.75, green: 0.90, blue: 0.75),  // green
        Color(red: 0.85, green: 0.75, blue: 0.95),  // lavender
        Color(red: 0.95, green: 0.80, blue: 0.65),  // peach
        Color(red: 0.70, green: 0.90, blue: 0.88),  // teal
    ]

    private var nextColorIndex = 0

    // MARK: - Init

    init() {
        let firstUse = !Store.shared.mapUsed

        if firstUse {
            // Example: Water Cycle — universally understood
            let evaporation = MapNode(text: "Evaporation", nx: 0.50, ny: 0.20, colorIndex: 0)
            let condensation = MapNode(text: "Condensation", nx: 0.25, ny: 0.55, colorIndex: 1)
            let precipitation = MapNode(text: "Precipitation", nx: 0.75, ny: 0.55, colorIndex: 2)
            nodes = [evaporation, condensation, precipitation]
            nextColorIndex = 3

            // Connect Evaporation → Condensation with a label; Precipitation is unconnected
            edges.append(MapEdge(fromID: evaporation.id, toID: condensation.id, label: "cools into"))
        } else {
            // Returning user gets a single blank node
            nodes = [MapNode(text: "Main Idea", nx: 0.50, ny: 0.35, colorIndex: 0)]
            nextColorIndex = 1
        }
    }

    // MARK: - Node CRUD

    func addNode(text: String) {
        guard nodes.count < Self.maxNodes else { return }
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        let label = trimmed.isEmpty ? "Concept \(nodes.count + 1)" : trimmed
        let node = MapNode(
            text: label,
            nx: CGFloat.random(in: 0.2...0.8),
            ny: CGFloat.random(in: 0.2...0.8),
            colorIndex: nextColorIndex
        )
        nextColorIndex = (nextColorIndex + 1) % Self.palette.count
        nodes.append(node)
    }

    func updateNodeText(_ nodeID: UUID, to newText: String) {
        guard let idx = nodes.firstIndex(where: { $0.id == nodeID }) else { return }
        nodes[idx].text = newText
    }

    func moveNode(_ nodeID: UUID, nx: CGFloat, ny: CGFloat) {
        guard let idx = nodes.firstIndex(where: { $0.id == nodeID }) else { return }
        nodes[idx].nx = min(max(nx, 0.05), 0.95)
        nodes[idx].ny = min(max(ny, 0.05), 0.95)
    }

    func deleteNode(_ nodeID: UUID) {
        nodes.removeAll { $0.id == nodeID }
        edges.removeAll { $0.fromID == nodeID || $0.toID == nodeID }
        if connectSourceID == nodeID {
            connectSourceID = nil
        }
    }

    // MARK: - Edge CRUD

    func addEdge(from: UUID, to: UUID, label: String = "") {
        guard from != to else { return }
        let duplicate = edges.contains {
            ($0.fromID == from && $0.toID == to) ||
            ($0.fromID == to && $0.toID == from)
        }
        guard !duplicate else { return }
        edges.append(MapEdge(fromID: from, toID: to, label: label))
    }

    func updateEdgeLabel(_ edgeID: UUID, to newLabel: String) {
        guard let idx = edges.firstIndex(where: { $0.id == edgeID }) else { return }
        edges[idx].label = newLabel
    }

    func deleteEdge(_ edgeID: UUID) {
        edges.removeAll { $0.id == edgeID }
    }

    // MARK: - Helpers

    func node(for id: UUID) -> MapNode? {
        nodes.first { $0.id == id }
    }

    func color(for node: MapNode) -> Color {
        Self.palette[node.colorIndex % Self.palette.count]
    }

    func clearAll() {
        nodes.removeAll()
        edges.removeAll()
        connectMode = false
        connectSourceID = nil
        hideLabels = false
        nextColorIndex = 0
    }

    func cancelConnectMode() {
        connectMode = false
        connectSourceID = nil
    }
}
