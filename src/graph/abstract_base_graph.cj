package cjgrapht.graph

import std.collection.*
import cjgrapht.*
import cjgrapht.util.*

public abstract class AbstractBaseGraph<V, E> <: AbstractGraph<V, E> & Graph<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    private static const LOOPS_NOT_ALLOWED = "loops not allowed";
    private static const GRAPH_SPECIFICS_MUST_NOT_BE_NULL: String = "Graph specifics must not be null";
    private static const INVALID_VERTEX_SUPPLIER_DOES_NOT_RETURN_UNIQUE_VERTICES_ON_EACH_CALL = "Invalid vertex supplier (does not return unique vertices on each call).";
    private static const MIXED_GRAPH_NOT_SUPPORTED = "Mixed graph not supported";
    private static const GRAPH_SPECIFICS_STRATEGY_REQUIRED = "Graph specifics strategy required";
    private static const THE_GRAPH_CONTAINS_NO_VERTEX_SUPPLIER = "The graph contains no vertex supplier";
    private static const THE_GRAPH_CONTAINS_NO_EDGE_SUPPLIER = "The graph contains no edge supplier";

    private var unmodifiableVertexSet: ?UnmodifiableSet<V> = None;

    private var vertexSupplier: ?() -> V
    private var edgeSupplier: ?() -> E
    private var `type`: GraphType

    private var _specifics: ?Specifics<V, E> = None
    private mut prop specifics: Specifics<V, E> {
        get() {
            if (_specifics.isNone()) {
                _specifics = graphSpecificsStrategy.getSpecificsFactory()(this, `type`)
            }

            return _specifics.getOrThrow()
        }
        set(value) {
            _specifics = value
        }
    }
    private var intrusiveEdgesSpecifics: IntrusiveEdgesSpecifics<V, E>
    private var graphSpecificsStrategy: GraphSpecificsStrategy<V, E>

    private var graphIterables: ?GraphIterables<V, E> = None

    protected init(vertexSupplier: ?() -> V, edgeSupplier: ?() -> E, `type`: GraphType) {
        this(vertexSupplier, edgeSupplier, `type`, FastLookupGraphSpecificsStrategy<V, E>())
    }

    protected init(vertexSupplier: ?() -> V, edgeSupplier: ?() -> E, `type`: GraphType,
        graphSpecificsStrategy: GraphSpecificsStrategy<V, E>) {
        this.vertexSupplier = vertexSupplier
        this.edgeSupplier = edgeSupplier
        this.`type` = `type`
        if (`type`.isMixed()) {
            throw Exception(MIXED_GRAPH_NOT_SUPPORTED);
        }

        this.graphSpecificsStrategy = graphSpecificsStrategy
        this.intrusiveEdgesSpecifics = graphSpecificsStrategy.getIntrusiveEdgesSpecificsFactory()(`type`)
    }

    public func getAllEdges(sourceVertex: V, targetVertex: V): ?Set<E> {
        return specifics.getAllEdges(sourceVertex, targetVertex)
    }

    public func getEdgeSupplier(): ?() -> E {
        return edgeSupplier
    }

    public func setEdgeSupplier(edgeSupplier: () -> E) {
        this.edgeSupplier = edgeSupplier
    }

    public func getVertexSupplier(): ?() -> V {
        return vertexSupplier
    }

    public func setVertexSupplier(vertexSupplier: () -> V) {
        this.vertexSupplier = vertexSupplier
    }

    public func getEdge(sourceVertex: V, targetVertex: V): ?E {
        return specifics.getEdge(sourceVertex, targetVertex)
    }

    public func addEdge(sourceVertex: V, targetVertex: V): ?E {
        assertVertexExist(sourceVertex)
        assertVertexExist(targetVertex)

        if (!`type`.isAllowingSelfLoops() && sourceVertex == targetVertex) {
            throw IllegalArgumentException(LOOPS_NOT_ALLOWED)
        }

        if (edgeSupplier.isNone()) {
            throw UnsupportedException(THE_GRAPH_CONTAINS_NO_EDGE_SUPPLIER)
        }

        if (!`type`.isAllowingMultipleEdges()) {
            let e = specifics.createEdgeToTouchingVerticesIfAbsent(sourceVertex, targetVertex, edgeSupplier.getOrThrow()
            )
            if (e.isSome()) {
                var edgeAdded = false
                try {
                    edgeAdded = intrusiveEdgesSpecifics.add(e.getOrThrow(), sourceVertex, targetVertex)
                } finally {
                    if (!edgeAdded) {
                        specifics.removeEdgeFromTouchingVertices(sourceVertex, targetVertex, e.getOrThrow())
                    }
                }
                if (edgeAdded) {
                    return e
                }
            }
        } else {
            let e = edgeSupplier.getOrThrow()()
            if (intrusiveEdgesSpecifics.add(e, sourceVertex, targetVertex)) {
                specifics.addEdgeToTouchingVertices(sourceVertex, targetVertex, e)
                return e
            }
        }
        return None
    }

    public func addEdge(sourceVertex: V, targetVertex: V, e: E): Bool {
        assertVertexExist(sourceVertex)
        assertVertexExist(targetVertex)

        if (!`type`.isAllowingSelfLoops() && sourceVertex == targetVertex) {
            throw IllegalArgumentException(LOOPS_NOT_ALLOWED)
        }

        if (!`type`.isAllowingMultipleEdges()) {
            if (!specifics.addEdgeToTouchingVerticesIfAbsent(sourceVertex, targetVertex, e)) {
                return false
            }
            var edgeAdded = false
            try {
                edgeAdded = intrusiveEdgesSpecifics.add(e, sourceVertex, targetVertex)
            } finally {
                if (!edgeAdded) {
                    // edge was already present or adding threw an exception -> revert add
                    specifics.removeEdgeFromTouchingVertices(sourceVertex, targetVertex, e)
                }
            }
            return edgeAdded
        } else {
            if (intrusiveEdgesSpecifics.add(e, sourceVertex, targetVertex)) {
                specifics.addEdgeToTouchingVertices(sourceVertex, targetVertex, e)
                return true
            }
            return false
        }
    }

    public func addVertex(): ?V {
        if (vertexSupplier.isNone()) {
            throw UnsupportedException(THE_GRAPH_CONTAINS_NO_VERTEX_SUPPLIER)
        }

        let v = vertexSupplier.getOrThrow()();

        if (!specifics.addVertex(v)) {
            throw IllegalArgumentException(INVALID_VERTEX_SUPPLIER_DOES_NOT_RETURN_UNIQUE_VERTICES_ON_EACH_CALL);
        }

        return v;
    }

    public func addVertex(v: V): Bool {
        if (containsVertex(v)) {
            return false;
        } else {
            specifics.addVertex(v);
            return true;
        }
    }

    public func getEdgeSource(e: E): V {
        return intrusiveEdgesSpecifics.getEdgeSource(e);
    }

    public func getEdgeTarget(e: E): V {
        return intrusiveEdgesSpecifics.getEdgeTarget(e);
    }

    public func containsEdge(e: E): Bool {
        return intrusiveEdgesSpecifics.containsEdge(e);
    }

    public override func containsVertex(v: V): Bool {
        return specifics.getVertexSet().contains(v);
    }

    public override func degreeOf(vertex: V): Int64 {
        assertVertexExist(vertex);
        return specifics.degreeOf(vertex);
    }

    public override func edgeSet(): Set<E> {
        return intrusiveEdgesSpecifics.getEdgeSet();
    }

    public override func edgesOf(vertex: V): Set<E> {
        assertVertexExist(vertex);
        return specifics.edgesOf(vertex);
    }

    public override func inDegreeOf(vertex: V): Int64 {
        assertVertexExist(vertex);
        return specifics.inDegreeOf(vertex);
    }

    public override func incomingEdgesOf(vertex: V): Set<E> {
        assertVertexExist(vertex);
        return specifics.incomingEdgesOf(vertex);
    }

    public override func outDegreeOf(vertex: V): Int64 {
        assertVertexExist(vertex);
        return specifics.outDegreeOf(vertex);
    }

    public override func outgoingEdgesOf(vertex: V): Set<E> {
        assertVertexExist(vertex);
        return specifics.outgoingEdgesOf(vertex);
    }

    public override func removeEdge(sourceVertex: V, targetVertex: V): ?E {
        let e = getEdge(sourceVertex, targetVertex);

        if (e.isSome()) {
            specifics.removeEdgeFromTouchingVertices(sourceVertex, targetVertex, e.getOrThrow());
            intrusiveEdgesSpecifics.remove(e.getOrThrow());
        }

        return e;
    }

    public override func removeEdge(e: E): Bool {
        if (containsEdge(e)) {
            let sourceVertex = getEdgeSource(e);
            let targetVertex = getEdgeTarget(e);
            specifics.removeEdgeFromTouchingVertices(sourceVertex, targetVertex, e);
            intrusiveEdgesSpecifics.remove(e);
            return true;
        } else {
            return false;
        }
    }

    public override func removeVertex(v: V): Bool {
        if (containsVertex(v)) {
            let touchingEdgesList = edgesOf(v);
            // 不能直接迭代列表，避免 ConcurrentModificationException
            removeAllEdges(ArrayList<E>(touchingEdgesList));
            specifics.getVertexSet().remove(v); // 移除顶点本身
            return true;
        } else {
            return false;
        }
    }

    public override func vertexSet(): Set<V> {
        if (unmodifiableVertexSet.isNone()) {
            unmodifiableVertexSet = UnmodifiableSet<V>.from(specifics.getVertexSet())
        }

        return unmodifiableVertexSet.getOrThrow();
    }

    public override func getEdgeWeight(e: E): Float64 {
        return intrusiveEdgesSpecifics.getEdgeWeight(e);
    }

    public override func setEdgeWeight(e: E, weight: Float64) {
        intrusiveEdgesSpecifics.setEdgeWeight(e, weight);
    }

    public override func getType(): GraphType {
        return `type`;
    }

    public override func iterables(): GraphIterables<V, E> {
        if (graphIterables.isNone()) {
            graphIterables = DefaultGraphIterables<V, E>(this)
        }
        return graphIterables.getOrThrow()
    }
}
