import SwiftUI

// MARK: - Map Screen

struct MapScreen: View {
    @StateObject private var vm = MapVM()
    @State private var showInstructions = false

    // Node editing
    @State private var editingNodeID: UUID? = nil
    @State private var nodeEditText = ""
    @State private var showEditNode = false

    // Node deletion
    @State private var deletingNodeID: UUID? = nil
    @State private var showDeleteConfirm = false

    // Edge creation (pending from connect mode)
    @State private var pendingEdgeFromID: UUID? = nil
    @State private var pendingEdgeToID: UUID? = nil
    @State private var edgeLabelText = ""
    @State private var showEdgeLabelPrompt = false

    // Edge editing
    @State private var editingEdgeID: UUID? = nil
    @State private var showEditEdge = false

    // Clear all
    @State private var showClearAll = false

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()

            VStack(spacing: 0) {
                MiniTimerBar(mode: .map)
                    .padding(.vertical, 8)

                toolbarRow

                // Connect mode hint
                if vm.connectMode {
                    Text(vm.connectSourceID == nil
                         ? "Tap a node to start connecting"
                         : "Now tap another node")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(StudyMode.map.gradient[1])
                        .padding(.vertical, 6)
                }

                // Canvas
                GeometryReader { geo in
                    let size = geo.size
                    ZStack {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Theme.card.opacity(0.5))

                        edgeLines(in: size)
                        edgeLabels(in: size)

                        ForEach(vm.nodes) { node in
                            nodeView(node, in: size)
                        }
                    }
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 8)
            }
        }
        .navigationTitle("Map")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button { showInstructions = true } label: {
                    Image(systemName: "questionmark.circle")
                        .foregroundColor(Theme.sub)
                }
            }
        }
        .sheet(isPresented: $showInstructions) {
            instructionsSheet
        }
        .alert("Edit Concept", isPresented: $showEditNode) {
            TextField("Concept name", text: $nodeEditText)
            Button("Save") {
                if let id = editingNodeID {
                    let trimmed = nodeEditText.trimmingCharacters(in: .whitespaces)
                    if !trimmed.isEmpty {
                        vm.updateNodeText(id, to: trimmed)
                    }
                }
            }
            Button("Cancel", role: .cancel) { }
        }
        .alert("Delete this concept?", isPresented: $showDeleteConfirm) {
            Button("Delete", role: .destructive) {
                if let id = deletingNodeID {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        vm.deleteNode(id)
                    }
                }
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This will also remove all its connections.")
        }
        .alert("Connection Label", isPresented: $showEdgeLabelPrompt) {
            TextField("e.g. causes, is part of", text: $edgeLabelText)
            Button("Add") {
                if let from = pendingEdgeFromID, let to = pendingEdgeToID {
                    vm.addEdge(from: from, to: to, label: edgeLabelText.trimmingCharacters(in: .whitespaces))
                }
            }
            Button("Skip") {
                if let from = pendingEdgeFromID, let to = pendingEdgeToID {
                    vm.addEdge(from: from, to: to, label: "")
                }
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Describe how these concepts relate (optional).")
        }
        .alert("Edit Connection", isPresented: $showEditEdge) {
            TextField("Relationship label", text: $edgeLabelText)
            Button("Save") {
                if let id = editingEdgeID {
                    vm.updateEdgeLabel(id, to: edgeLabelText.trimmingCharacters(in: .whitespaces))
                }
            }
            Button("Delete Connection", role: .destructive) {
                if let id = editingEdgeID {
                    vm.deleteEdge(id)
                }
            }
            Button("Cancel", role: .cancel) { }
        }
        .alert("Clear entire map?", isPresented: $showClearAll) {
            Button("Clear All", role: .destructive) {
                withAnimation { vm.clearAll() }
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This will remove all nodes and connections.")
        }
        .onAppear {
            if !Store.shared.mapUsed {
                showInstructions = true
                Store.shared.mapUsed = true
            }
        }
    }

    // MARK: - Toolbar Row

    private var toolbarRow: some View {
        HStack(spacing: 10) {
            // +Node button
            Button { vm.addNode(text: "") } label: {
                HStack(spacing: 6) {
                    Image(systemName: "plus.circle.fill")
                    Text("+Node")
                }
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundColor(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(
                    Capsule().fill(LinearGradient(
                        colors: StudyMode.map.gradient,
                        startPoint: .leading,
                        endPoint: .trailing
                    ))
                )
            }
            .buttonStyle(.plain)
            .disabled(vm.nodes.count >= MapVM.maxNodes)
            .opacity(vm.nodes.count >= MapVM.maxNodes ? 0.5 : 1)

            // Connect toggle
            Button {
                vm.connectMode.toggle()
                if !vm.connectMode { vm.connectSourceID = nil }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "link")
                    Text("Connect")
                }
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundColor(vm.connectMode ? .white : Theme.body_)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(
                    Capsule().fill(vm.connectMode
                        ? LinearGradient(colors: StudyMode.map.gradient, startPoint: .leading, endPoint: .trailing)
                        : LinearGradient(colors: [Theme.card], startPoint: .leading, endPoint: .trailing))
                )
            }
            .buttonStyle(.plain)

            Spacer()

            // Hide labels toggle
            if !vm.edges.isEmpty {
                Button { vm.hideLabels.toggle() } label: {
                    Image(systemName: vm.hideLabels ? "eye.slash" : "eye")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Theme.sub)
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(Theme.card))
                }
                .buttonStyle(.plain)
            }

            // Clear all
            if !vm.nodes.isEmpty {
                Button { showClearAll = true } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Theme.sub)
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(Theme.card))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }

    // MARK: - Edge Lines

    private func edgeLines(in size: CGSize) -> some View {
        Path { path in
            for edge in vm.edges {
                guard let fromNode = vm.node(for: edge.fromID),
                      let toNode = vm.node(for: edge.toID) else { continue }
                let from = CGPoint(x: fromNode.nx * size.width, y: fromNode.ny * size.height)
                let to = CGPoint(x: toNode.nx * size.width, y: toNode.ny * size.height)
                path.move(to: from)
                path.addLine(to: to)
            }
        }
        .stroke(StudyMode.map.baseColor.opacity(0.5), style: StrokeStyle(lineWidth: 2, lineCap: .round))
    }

    // MARK: - Edge Labels

    private func edgeLabels(in size: CGSize) -> some View {
        ForEach(vm.edges) { edge in
            if let fromNode = vm.node(for: edge.fromID),
               let toNode = vm.node(for: edge.toID) {
                let mid = CGPoint(
                    x: (fromNode.nx + toNode.nx) / 2 * size.width,
                    y: (fromNode.ny + toNode.ny) / 2 * size.height
                )

                if !edge.label.isEmpty && !vm.hideLabels {
                    Text(edge.label)
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundColor(Theme.title)
                        .lineLimit(1)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(Theme.card)
                                .shadow(color: Theme.shadow, radius: 4, x: 0, y: 2)
                        )
                        .position(mid)
                        .onTapGesture {
                            editingEdgeID = edge.id
                            edgeLabelText = edge.label
                            showEditEdge = true
                        }
                } else {
                    // Small dot at midpoint — tappable to edit/delete
                    Circle()
                        .fill(StudyMode.map.baseColor.opacity(vm.hideLabels && !edge.label.isEmpty ? 0.4 : 0.3))
                        .frame(width: 12, height: 12)
                        .position(mid)
                        .onTapGesture {
                            editingEdgeID = edge.id
                            edgeLabelText = edge.label
                            showEditEdge = true
                        }
                }
            }
        }
    }

    // MARK: - Node View

    private func nodeView(_ node: MapNode, in size: CGSize) -> some View {
        let isSelected = vm.connectMode && vm.connectSourceID == node.id
        let nodeColor = vm.color(for: node)

        return Text(node.text)
            .font(.system(size: 14, weight: .semibold, design: .rounded))
            .foregroundColor(Theme.title)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .frame(minWidth: 80, maxWidth: 150)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(nodeColor.opacity(0.35))
                    .shadow(color: nodeColor.opacity(0.2), radius: 6, x: 0, y: 3)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        LinearGradient(colors: StudyMode.map.gradient, startPoint: .top, endPoint: .bottom),
                        lineWidth: isSelected ? 3 : 0
                    )
            )
            .position(
                x: node.nx * size.width,
                y: node.ny * size.height
            )
            .onLongPressGesture(minimumDuration: 0.6) {
                deletingNodeID = node.id
                showDeleteConfirm = true
            }
            .onTapGesture {
                handleNodeTap(node.id)
            }
            .gesture(
                DragGesture()
                    .onChanged { value in
                        vm.moveNode(node.id,
                            nx: value.location.x / size.width,
                            ny: value.location.y / size.height
                        )
                    }
            )
    }

    // MARK: - Node Tap Handler

    private func handleNodeTap(_ nodeID: UUID) {
        if vm.connectMode {
            if let sourceID = vm.connectSourceID {
                if sourceID == nodeID {
                    // Deselect
                    vm.connectSourceID = nil
                } else {
                    // Complete connection — show label prompt
                    pendingEdgeFromID = sourceID
                    pendingEdgeToID = nodeID
                    edgeLabelText = ""
                    showEdgeLabelPrompt = true
                    vm.connectSourceID = nil
                }
            } else {
                vm.connectSourceID = nodeID
            }
        } else {
            // Normal mode: edit node text
            editingNodeID = nodeID
            nodeEditText = vm.node(for: nodeID)?.text ?? ""
            showEditNode = true
        }
    }

    // MARK: - Instructions Sheet

    private var instructionsSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HStack {
                        Spacer()
                        Image(systemName: "point.3.connected.trianglepath.dotted")
                            .font(.system(size: 36))
                            .foregroundStyle(LinearGradient(
                                colors: StudyMode.map.gradient,
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ))
                        Spacer()
                    }

                    Text("How Map Works")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundColor(Theme.title)
                        .frame(maxWidth: .infinity)

                    instructionStep(
                        number: "1",
                        title: "Add your concepts",
                        detail: "Tap +Node to add ideas to the canvas. You can have up to 10 concepts."
                    )
                    instructionStep(
                        number: "2",
                        title: "Drag to arrange",
                        detail: "Drag any node to position it on the canvas. Place related ideas near each other."
                    )
                    instructionStep(
                        number: "3",
                        title: "Connect ideas",
                        detail: "Tap the Connect button, then tap two nodes to draw a line between them. Add a label to describe the relationship."
                    )
                    instructionStep(
                        number: "4",
                        title: "Edit anytime",
                        detail: "Tap a node to rename it. Tap a connection label to edit or delete it. Long-press a node to remove it."
                    )
                    instructionStep(
                        number: "5",
                        title: "Hide labels to practice",
                        detail: "Use the eye icon to hide connection labels, then try to recall what each relationship is."
                    )



                }
                .padding(24)
                .padding(.bottom, 40)
            }
            .background(Theme.bg.ignoresSafeArea())
            .navigationTitle("Instructions")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { showInstructions = false }
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                }
            }
        }
    }

    private func instructionStep(number: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Text(number)
                .font(.system(size: 13, weight: .heavy, design: .rounded))
                .foregroundColor(.white)
                .frame(width: 28, height: 28)
                .background(
                    Circle().fill(LinearGradient(
                        colors: StudyMode.map.gradient,
                        startPoint: .top,
                        endPoint: .bottom
                    ))
                )

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(Theme.title)
                Text(detail)
                    .font(.system(size: 14, design: .rounded))
                    .foregroundColor(Theme.sub)
            }
        }
    }
}

#Preview("Map") {
    NavigationStack {
        MapScreen()
            .environmentObject(TimerVM())
            .environmentObject(Router())
    }
}
