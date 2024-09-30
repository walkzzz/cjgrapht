package cjgrapht.graph

import std.collection.*

public open class GraphDelegator<V, E> <: AbstractGraph<V, E> & Graph<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    private let delegate: Graph<V, E>
    private let vertexSupplier: ?() -> V
    private let edgeSupplier: ?() -> E

    public GraphDelegator(delegate: Graph<V, E>, vertexSupplier: ?() -> V, edgeSupplier: ?() -> E) {
        this.delegate = delegate
        this.vertexSupplier = vertexSupplier
        this.edgeSupplier = edgeSupplier
    }

    public init(graph: Graph<V, E>) {
        this(graph, None, None)
    }

    public func getVertexSupplier(): ?() -> V {
        if (edgeSupplier.isSome()) {
            return vertexSupplier
        } else {
            return delegate.getVertexSupplier()
        }
    }

    public func getEdgeSupplier(): ?() -> E {
        if (edgeSupplier.isSome()) {
            return edgeSupplier
        } else {
            return delegate.getEdgeSupplier()
        }
    }

    public open func getAllEdges(sourceVertex: V, targetVertex: V): ?Set<E> {
        return delegate.getAllEdges(sourceVertex, targetVertex)
    }

    public open func getEdge(sourceVertex: V, targetVertex: V): ?E {
        return delegate.getEdge(sourceVertex, targetVertex)
    }

    public open func addEdge(sourceVertex: V, targetVertex: V): ?E {
        if (edgeSupplier.isSome()) {
            let e: E = edgeSupplier.getOrThrow()()
            return if (this.addEdge(sourceVertex, targetVertex, e)) {
                e
            } else {
                None
            }
        }
        return delegate.addEdge(sourceVertex, targetVertex)
    }

    public open func addEdge(sourceVertex: V, targetVertex: V, e: E): Bool {
        return delegate.addEdge(sourceVertex, targetVertex, e)
    }

    public open func addVertex(): ?V {
        if (vertexSupplier.isSome()) {
            let v = vertexSupplier.getOrThrow()()
            return if (this.addVertex(v)) {
                v
            } else {
                None
            }
        }
        return delegate.addVertex()
    }

    public open func addVertex(v: V): Bool {
        return delegate.addVertex(v)
    }

    public func containsEdge(e: E): Bool {
        return delegate.containsEdge(e)
    }

    public func containsVertex(v: V): Bool {
        return delegate.containsVertex(v)
    }

    public open func degreeOf(vertex: V): Int {
        return delegate.degreeOf(vertex)
    }

    public func edgeSet(): Set<E> {
        return delegate.edgeSet()
    }

    public func edgesOf(vertex: V): Set<E> {
        return delegate.edgesOf(vertex)
    }

    public open func inDegreeOf(vertex: V): Int {
        return delegate.inDegreeOf(vertex)
    }

    public open func incomingEdgesOf(vertex: V): Set<E> {
        return delegate.incomingEdgesOf(vertex)
    }

    public open func outDegreeOf(vertex: V): Int {
        return delegate.outDegreeOf(vertex)
    }

    public open func outgoingEdgesOf(vertex: V): Set<E> {
        return delegate.outgoingEdgesOf(vertex)
    }

    public open func removeEdge(e: E): Bool {
        return delegate.removeEdge(e)
    }

    public open func removeEdge(sourceVertex: V, targetVertex: V): ?E {
        return delegate.removeEdge(sourceVertex, targetVertex)
    }

    public open func removeVertex(v: V): Bool {
        return delegate.removeVertex(v)
    }

    public func vertexSet(): Set<V> {
        return delegate.vertexSet()
    }

    public func getEdgeSource(e: E): V {
        return delegate.getEdgeSource(e)
    }

    public func getEdgeTarget(e: E): V {
        return delegate.getEdgeTarget(e)
    }

    public open func getEdgeWeight(e: E): Float64 {
        return delegate.getEdgeWeight(e)
    }

    public open func setEdgeWeight(e: E, weight: Float64) {
        delegate.setEdgeWeight(e, weight)
    }

    public open func getType(): GraphType {
        return delegate.getType()
    }

    protected func getDelegate(): Graph<V, E> {
        return delegate
    }
}
