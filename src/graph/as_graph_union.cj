package cjgrapht.graph

import cjgrapht.util.*
import std.collection.*

public class AsGraphUnion<V, E> <: AbstractGraph<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    private static let READ_ONLY: String = "union of graphs is read-only"

    private let g1: Graph<V, E>
    private let type1: GraphType
    private let g2: Graph<V, E>
    private let type2: GraphType

    private let unionType: GraphType
    private let combiner: WeightCombiner

    public AsGraphUnion(g1: Graph<V, E>, g2: Graph<V, E>, combiner: WeightCombiner) {
        this.g1 = GraphTests.requireDirectedOrUndirected(g1)
        this.type1 = g1.getType()

        this.g2 = GraphTests.requireDirectedOrUndirected(g2)
        this.type2 = g2.getType()

        // TODO 判断是否为同一个图
        // if (g1 == g2) {
        //     throw new IllegalArgumentException("g1 is equal to g2")
        // }

        this.combiner = combiner

        var builder: DefaultGraphTypeBuilder = DefaultGraphTypeBuilder()
        if (type1.isDirected() && type2.isDirected()) {
            builder = builder.directed()
        } else if (type1.isUndirected() && type2.isUndirected()) {
            builder = builder.undirected()
        } else {
            builder = builder.mixed()
        }
        this.unionType = builder
            .allowSelfLoops(type1.isAllowingSelfLoops() || type2.isAllowingSelfLoops())
            .allowMultipleEdges(true)
            .weighted(true)
            .modifiable(false)
            .build()
    }

    public init(g1: Graph<V, E>, g2: Graph<V, E>) {
        this(g1, g2, WeightCombiner.SUM)
    }

    public override func getAllEdges(sourceVertex: V, targetVertex: V): ?Set<E> {
        let inG1: Bool = g1.containsVertex(sourceVertex) && g1.containsVertex(targetVertex)
        let inG2: Bool = g2.containsVertex(sourceVertex) && g2.containsVertex(targetVertex)

        if (inG1 && inG2) {
            return UnmodifiableUnionSet<E>.from(
                g1.getAllEdges(sourceVertex, targetVertex).getOrThrow(),
                g2.getAllEdges(sourceVertex, targetVertex).getOrThrow()
            )
        } else if (inG1) {
            return UnmodifiableSet<E>.from(g1.getAllEdges(sourceVertex, targetVertex).getOrThrow())
        } else if (inG2) {
            return UnmodifiableSet<E>.from(g2.getAllEdges(sourceVertex, targetVertex).getOrThrow())
        }
        return None
    }

    public override func getEdge(sourceVertex: V, targetVertex: V): ?E {
        var res: ?E = None;
        if (g1.containsVertex(sourceVertex) && g1.containsVertex(targetVertex)) {
            res = g1.getEdge(sourceVertex, targetVertex)
        }
        if ((res == None) && g2.containsVertex(sourceVertex) && g2.containsVertex(targetVertex)) {
            res = g2.getEdge(sourceVertex, targetVertex)
        }
        return res
    }

    public override func getVertexSupplier(): ?() -> V {
        throw UnsupportedException(READ_ONLY)
    }

    public override func getEdgeSupplier(): ?() -> E {
        throw UnsupportedException(READ_ONLY)
    }

    public override func addEdge(_: V, _: V): ?E {
        throw UnsupportedException(READ_ONLY)
    }

    public override func addEdge(_: V, _: V, _: E): Bool {
        throw UnsupportedException(READ_ONLY)
    }

    public override func addVertex(): ?V {
        throw UnsupportedException(READ_ONLY)
    }

    public override func addVertex(_: V): Bool {
        throw UnsupportedException(READ_ONLY)
    }

    public override func containsEdge(e: E): Bool {
        return g1.containsEdge(e) || g2.containsEdge(e)
    }

    public override func containsVertex(v: V): Bool {
        return g1.containsVertex(v) || g2.containsVertex(v)
    }

    public override func edgeSet(): Set<E> {
        return UnmodifiableUnionSet<E>.from(g1.edgeSet(), g2.edgeSet())
    }

    public override func edgesOf(vertex: V): Set<E> {
        let inG1: Bool = g1.containsVertex(vertex)
        let inG2: Bool = g2.containsVertex(vertex)

        if (inG1 && inG2) {
            return UnmodifiableUnionSet<E>.from(g1.edgesOf(vertex), g2.edgesOf(vertex))
        } else if (inG1) {
            return UnmodifiableSet<E>.from(g1.edgesOf(vertex))
        } else if (inG2) {
            return UnmodifiableSet<E>.from(g2.edgesOf(vertex))
        } else {
            throw IllegalArgumentException("no such vertex in graph: " + vertex.toString())
        }
    }

    public override func incomingEdgesOf(vertex: V): Set<E> {
        var inG1: Bool = g1.containsVertex(vertex)
        var inG2: Bool = g2.containsVertex(vertex)

        if (inG1 && inG2) {
            return UnmodifiableUnionSet<E>.from(g1.incomingEdgesOf(vertex), g2.incomingEdgesOf(vertex))
        } else if (inG1) {
            return UnmodifiableSet<E>.from(g1.incomingEdgesOf(vertex))
        } else if (inG2) {
            return UnmodifiableSet<E>.from(g2.incomingEdgesOf(vertex))
        } else {
            throw IllegalArgumentException("no such vertex in graph: " + vertex.toString())
        }
    }

    public override func outgoingEdgesOf(vertex: V): Set<E> {
        var inG1: Bool = g1.containsVertex(vertex)
        var inG2: Bool = g2.containsVertex(vertex)

        if (inG1 && inG2) {
            return UnmodifiableUnionSet<E>.from(g1.outgoingEdgesOf(vertex), g2.outgoingEdgesOf(vertex))
        } else if (inG1) {
            return UnmodifiableSet<E>.from(g1.outgoingEdgesOf(vertex))
        } else if (inG2) {
            return UnmodifiableSet<E>.from(g2.outgoingEdgesOf(vertex))
        } else {
            throw IllegalArgumentException("no such vertex in graph: " + vertex.toString())
        }
    }

    public override func degreeOf(vertex: V): Int64 {
        if (unionType.isMixed()) {
            var d: Int64 = 0
            if (g1.containsVertex(vertex)) {
                d += g1.degreeOf(vertex)
            }
            if (g2.containsVertex(vertex)) {
                d += g2.degreeOf(vertex)
            }
            return d
        } else if (unionType.isUndirected()) {
            var degree: Int64 = 0
            let it: Iterator<E> = edgesOf(vertex).iterator()
            while (true) {
                let next = it.next()
                if (next == None) {
                    break
                }
                let e: E = next.getOrThrow()
                if (getEdgeSource(e) == getEdgeTarget(e)) {
                    degree++
                }
                degree++
            }
            return degree
        } else {
            return incomingEdgesOf(vertex).size + outgoingEdgesOf(vertex).size
        }
    }

    public override func inDegreeOf(vertex: V): Int64 {
        if (unionType.isMixed()) {
            var d: Int64 = 0
            if (g1.containsVertex(vertex)) {
                d += g1.inDegreeOf(vertex)
            }
            if (g2.containsVertex(vertex)) {
                d += g2.inDegreeOf(vertex)
            }
            return d
        } else if (unionType.isUndirected()) {
            return degreeOf(vertex)
        } else {
            return incomingEdgesOf(vertex).size
        }
    }

    public override func outDegreeOf(vertex: V): Int64 {
        if (unionType.isMixed()) {
            var d: Int64 = 0
            if (g1.containsVertex(vertex)) {
                d += g1.outDegreeOf(vertex)
            }
            if (g2.containsVertex(vertex)) {
                d += g2.outDegreeOf(vertex)
            }
            return d
        } else if (unionType.isUndirected()) {
            return degreeOf(vertex)
        } else {
            return outgoingEdgesOf(vertex).size
        }
    }

    public override func removeEdge(_: V, _: V): ?E {
        throw UnsupportedException(READ_ONLY)
    }

    public override func removeEdge(_: E): Bool {
        throw UnsupportedException(READ_ONLY)
    }

    public override func removeVertex(_: V): Bool {
        throw UnsupportedException(READ_ONLY)
    }

    public override func vertexSet(): Set<V> {
        return UnmodifiableUnionSet<V>.from(g1.vertexSet(), g2.vertexSet())
    }

    public override func getEdgeSource(e: E): V {
        if (g1.containsEdge(e)) {
            return g1.getEdgeSource(e)
        }
        if (g2.containsEdge(e)) {
            return g2.getEdgeSource(e)
        }
        throw IllegalArgumentException("no such edge in the union")
    }

    public override func getEdgeTarget(e: E): V {
        if (g1.containsEdge(e)) {
            return g1.getEdgeTarget(e)
        }
        if (g2.containsEdge(e)) {
            return g2.getEdgeTarget(e)
        }
        throw IllegalArgumentException("no such edge in the union")
    }

    public override func getEdgeWeight(e: E): Float64 {
        if (g1.containsEdge(e) && g2.containsEdge(e)) {
            return combiner.combine(g1.getEdgeWeight(e), g2.getEdgeWeight(e))
        }
        if (g1.containsEdge(e)) {
            return g1.getEdgeWeight(e)
        }
        if (g2.containsEdge(e)) {
            return g2.getEdgeWeight(e)
        }
        throw IllegalArgumentException("no such edge in the union")
    }

    public override func getType(): GraphType {
        return unionType
    }

    public override func setEdgeWeight(_: E, _: Float64): Unit {
        throw UnsupportedException(READ_ONLY)
    }
}
