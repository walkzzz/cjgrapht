package cjgrapht.alg.matching

import cjgrapht.alg.interfaces.*
import cjgrapht.util.*
import cjgrapht.graph.*
import std.collection.*

private let NIL: Int = -1

public class DenseEdmondsMaximumCardinalityMatching<V, E> <: MatchingAlgorithm<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    private var graph: Graph<V, E>
    private var initializer: MatchingAlgorithm<V, E>
    private var vertices: ArrayList<V>
    private var vertexIndexMap: Map<V, Int>
    private var matching: SimpleMatching
    private var matchedVertices: Int
    private var levels: Levels
    private var queue: FixedSizeIntegerQueue
    private let edgeSupplier: () -> E
    private var uf: UnionFind<Int>

    private var bridges: Map<Int, Array<Int>>
    private var path: Array<Int>
    private var vAncestor: Set<Int>
    private var wAncestor: Set<Int>

    public init(graph: Graph<V, E>) {
        this(graph, GreedyMaximumCardinalityMatching<V, E>(graph, false))
    }

    public init(graph: Graph<V, E>, initializer: MatchingAlgorithm<V, E>) {
        
        var n: Int = graph.vertexSet().size
        this.graph = GraphTests.requireUndirected(graph)
        this.initializer = initializer

        this.vertices = ArrayList<V>(n)
        this.vertexIndexMap = HashMap<V, Int>()
        this.bridges = HashMap<Int, Array<Int>>()
        this.matching = SimpleMatching(n)
        this.matchedVertices = 0
        this.levels = Levels(n)
        this.queue = FixedSizeIntegerQueue(n)
        this.uf = UnionFind<Int>(HashSet<Int>(vertexIndexMap.values()))
        this.path = Array<Int>(n, item: NIL)
        this.edgeSupplier = graph.getEdgeSupplier().getOrThrow()
       
        vAncestor = HashSet<Int>(n)
        wAncestor = HashSet<Int>(n)
    }

    private func `init`(): Unit {
        vertices = ArrayList<V>()
        vertices.appendAll(graph.vertexSet())
        vertexIndexMap = HashMap<V, Int>()
        for (i in 0..vertices.size) {
            vertexIndexMap.put(vertices[i], i)
        }
        this.matching = SimpleMatching(vertices.size)
        this.matchedVertices = 0
        this.levels = Levels(vertices.size)
        this.queue = FixedSizeIntegerQueue(vertices.size)
        this.uf = UnionFind<Int>(HashSet<Int>(vertexIndexMap.values()))

        path = Array<Int>(vertices.size, item: NIL)
        vAncestor = HashSet<Int>(vertices.size)
        wAncestor = HashSet<Int>(vertices.size)
    }

    private func warmStart(initializer: MatchingAlgorithm<V, E>) {
        var initialSolution: Matching<V, E> = initializer.getMatching()
        for (e in initialSolution.getEdges()) {
            var u: V = graph.getEdgeSource(e)
            var v: V = graph.getEdgeTarget(e)
            this.matching.`match`(vertexIndexMap[u], vertexIndexMap[v])
        }
        matchedVertices = initialSolution.getEdges().size * 2
    }

    private func augment(): Bool {
        levels.reset()
        uf.reset()
        bridges.clear()
        queue.clear()

        var exposed: ArrayList<Int> = ArrayList<Int>(matching.getExposed())

        while (!exposed.isEmpty()) {
            var root: Int = exposed.remove(0)
            levels.setEven(root, root)
            queue.enqueue(root)

            while (!queue.isEmpty()) {
                var v: Int = queue.poll()
                for (wOrig in Graphs.neighborListOf(graph, vertices[v])) {
                    var w: Int = vertexIndexMap[wOrig]
                    if (levels.isEven(uf.find(w))) {
                        if (!uf.inSameSet(v, w)) {
                            blossom(v, w)
                        }
                    } 
                    else if (levels.isOddOrUnreached(w)) {
                        if (matching.isExposed(w)) {
                            augment(v)
                            augment(w)
                            matching.`match`(v, w)
                            return true
                        }
                        levels.setOdd(w, v)
                        var u: Int = matching.opposite(w)
                        levels.setEven(u, w)
                        queue.enqueue(u)
                    }
                }
            }
        }
        return false
    }

    private func blossom(v: Int, w: Int): Unit {
        var base: Int = nearestCommonAncestor(v, w)
        blossomSupports(v, w, base)
        blossomSupports(w, v, base)
        uf.union(v, base)
        uf.union(w, base)
        levels.setEven(uf.find(base), levels.getEven(base))
    }

    private func blossomSupports(v1: Int, w1: Int, base1: Int): Unit {
        var v: Int = v1
        var w: Int = w1
        var base: Int = base1
        var bridge: Array<Int> = [v, w]
        v = uf.find(v)
        var u: Int = v
        while (v != base) {
            uf.union(v, u)
            u = levels.getEven(v)
            this.bridges.put(u, bridge)
            queue.enqueue(u)        
            uf.union(v, u)
            v = uf.find(levels.getOdd(u))
        }
    }

    private func nearestCommonAncestor(v1: Int, w1: Int): Int {
        var v: Int = v1
        var w: Int = w1
        vAncestor.clear()
        vAncestor.put(uf.find(v))
        wAncestor.clear()
        wAncestor.put(uf.find(w))

        while (true) {     
            v = parent(v)
            if (wAncestor.contains(v)) {
                return v
            }
            vAncestor.put(v)
            w = parent(w)
            if (vAncestor.contains(w)) {
                return w
            }
            wAncestor.put(w)
        }
        return 0 
    }

    private func parent(v1: Int): Int {
        var v: Int = v1
        v = uf.find(v)
        var parent: Int = uf.find(levels.getEven(v))
        if (parent == v) {
            return v
        }
        return uf.find(levels.getOdd(parent))
    }

    private func augment(v: Int): Unit {
        var n: Int = buildPath(path, 0, v, NIL)
        var i: Int = 2
        while (i < n) {
            matching.`match`(path[i], path[i - 1])
            i += 2
        }
    }

    private func buildPath(path: Array<Int>, i1: Int, start1: Int, end1: Int): Int {
        var i: Int = i1
        var start: Int = start1
        var end: Int = end1
        while (true) {
            while (levels.isOdd(start)) {               
                var bridge: Array<Int> = bridges[start]
                var j: Int = buildPath(path, i, bridge[0], start)
                reverse(path, i, j - 1)
                i = j
                start = bridge[1]
            }         
            path[i] = start
            i += 1

            if (matching.isExposed(start)) {
                return i
            }
            path[i] = matching.opposite(start)
            i += 1

            if (path[i - 1] == end) {
                return i
            }
            start = levels.getOdd(path[i - 1])
        }
        return 0
    }

    public func getMatching(): Matching<V, E> {
        this.`init`()
        this.warmStart(initializer)

        while (matchedVertices < graph.vertexSet().size - 1 && augment()) {
            matchedVertices += 2
        }

        var edges: Set<E> = HashSet<E>()
        var cost: Float64 = 0.0
        for (vx in 0..vertices.size) {
            if (matching.isExposed(vx)) {
                continue
            }
            var v: V = vertices[vx]
            var w: V = vertices[matching.opposite(vx)]
            var edge: E = graph.getEdge(v, w).getOrThrow()
            edges.put(edge)
            cost += 0.5 * graph.getEdgeWeight(edge)
        }
        return MatchingImpl<V, E>(graph, edges, cost)
    }

    public func isMaximumMatching(matching: Matching<V, E>): Bool {
        if (matching.getEdges().size * 2 >= graph.vertexSet().size - 1) {
            return true
        }
        this.`init`()
        for (e in matching.getEdges()) {
            var u: V = graph.getEdgeSource(e)
            var v: V = graph.getEdgeTarget(e)
            var ux: Int = vertexIndexMap[u]
            var vx: Int = vertexIndexMap[v]
            this.matching.`match`(ux, vx)
        }

        if (augment()) { return false }

        var oddVertices: Set<V> = HashSet<V>()
        for (vx in vertexIndexMap.values()) {
            if (levels.isOdd(vx) && !bridges.contains(vx)) {
                oddVertices.put(vertices[vx])
            }
        }
        var otherVertices: Set<V> = HashSet<V>()
        for (v in graph.vertexSet()) {
            if (!oddVertices.contains(v)) {
                otherVertices.put(v)
            }
        }

        func inducedSubgraph(original: Graph<V, E>, vertices: Set<V>): Graph<V, E> {
            var sub: Graph<V, E> 
            if (original is Pseudograph<V, E>) {
                sub = Pseudograph<V, E>(edgeSupplier)
            } else if (original is Multigraph<V, E>) {
                sub = Multigraph<V, E>(edgeSupplier)
            } else {
                sub = SimpleGraph<V, E>(edgeSupplier)
            }
            for (v in vertices) {
                sub.addVertex(v)
            }
            for (edge in original.edgeSet()) {
                var u: V = original.getEdgeSource(edge)
                var w: V = original.getEdgeTarget(edge)
                if (vertices.contains(u) && vertices.contains(w)) {
                    sub.addEdge(u, w, edge)
                    try {
                        sub.setEdgeWeight(edge, original.getEdgeWeight(edge))
                    } catch (e: Exception) {
                        // 某些图类型不支持设置权重，忽略即可
                    }
                }
            }
            return sub
        }

        func connectedComponents(graph: Graph<V, E>): Array<Set<V>> {
            var visited: Set<V> = HashSet<V>()
            var components: ArrayList<Set<V>> = ArrayList<Set<V>>()
            for (v in graph.vertexSet()) {
                if (!visited.contains(v)) {
                    var component: Set<V> = HashSet<V>()
                    var queue: ArrayList<V> = ArrayList<V>()
                    queue.append(v)
                    visited.put(v)
                    while (!queue.isEmpty()) {
                        var u: V = queue.remove(0)
                        component.put(u)
                        for (w in Graphs.neighborListOf(graph, u)) {
                            if (!visited.contains(w)) {
                                visited.put(w)
                                queue.append(w)
                            }
                        }
                    }
                    components.append(component)
                }
            }
            return components.toArray()
        }

        //TODO：AsSubgraph和ConnectivityInspector并未实现，此处用inducedSubgraph 和 connectedComponents函数实现同等功能
        var subgraph: Graph<V, E> = inducedSubgraph(graph, otherVertices)
        var connectedcomponents: Array<Set<V>> = connectedComponents(subgraph)
        var nrOddCardinality: Int = 0
        for (comp in connectedcomponents) {
            if (comp.size % 2 == 1) {
                nrOddCardinality += 1
            }
        }
        return matching.getEdges().size == (graph.vertexSet().size + oddVertices.size - nrOddCardinality) / 2
    }

    private func reverse(path: Array<Int>, i1: Int, j1: Int): Unit {
        var i: Int = i1
        var j: Int = j1
        while (i < j) {
            var tmp: Int = path[i]
            path[i] = path[j]
            path[j] = tmp
            i += 1
            j -= 1
        }
    }
}

private class Levels {
    private var even: Array<Int>
    private var odd: Array<Int>
    private var dirty: ArrayList<Int>

    public Levels(n: Int) {
        this.even = Array<Int>(n,item:NIL)
        this.odd = Array<Int>(n,item:NIL)
        this.dirty = ArrayList<Int>()
        for (i in 0..n) {
            even[i] = NIL
            odd[i] = NIL
        }
    }

    public func getEven(v: Int): Int {
        return even[v]
    }

    public func setEven(v: Int, value: Int): Unit {
        even[v] = value
        if (value != NIL) {
            dirty.append(v)
        }
    }

    public func getOdd(v: Int): Int {
        return odd[v]
    }

    public func setOdd(v: Int, value: Int): Unit {
        odd[v] = value
        if (value != NIL) {
            dirty.append(v)
        }
    }

    public func isEven(v: Int): Bool {
        return even[v] != NIL
    }

    public func isOddOrUnreached(v: Int): Bool {
        return odd[v] == NIL
    }

    public func isOdd(v: Int): Bool {
        return odd[v] != NIL
    }

    public func reset(): Unit {
        for (v in dirty) {
            even[v] = NIL
            odd[v] = NIL
        }
        dirty.clear()
    }
}

private class SimpleMatching {
    private static let UNMATCHED: Int = -1
    private var _match: Array<Int>
    private var exposed: Set<Int>

    public SimpleMatching(n: Int) {
        this._match = Array<Int>(n, item: UNMATCHED)
        this.exposed = HashSet<Int>(n)
        for (i in 0..n) {
            exposed.put(i)
        }
    }

    func isMatched(v: Int): Bool {
        return _match[v] != UNMATCHED
    }

    func isExposed(v: Int): Bool {
        return _match[v] == UNMATCHED
    }

    func opposite(v: Int): Int {
        if (!isMatched(v)) {
            throw IllegalStateException("Vertex is not matched or index out of range")
        }
        return _match[v]
    }

    func `match`(u: Int, v: Int): Unit {
        _match[u] = v
        _match[v] = u
        exposed.remove(u)
        exposed.remove(v)
    }

    func getExposed(): Set<Int> {
        return exposed
    }
}