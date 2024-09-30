package cjgrapht.graph

import std.collection.*

public interface Graph<V, E> where E <: Equatable<E> & ToString, V <: Equatable<V> & ToString {
    func getAllEdges(sourceVertex: V, targetVertex: V): ?Set<E>

    func getEdge(sourceVertex: V, targetVertex: V): ?E

    func getVertexSupplier(): ?() -> V

    func getEdgeSupplier(): ?() -> E

    func addEdge(sourceVertex: V, targetVertex: V): ?E

    func addEdge(sourceVertex: V, targetVertex: V, e: E): Bool

    func addVertex(): ?V

    func addVertex(v: V): Bool

    func containsEdge(sourceVertex: V, targetVertex: V): Bool

    func containsEdge(e: E): Bool

    func containsVertex(v: V): Bool

    func edgeSet(): Set<E>

    func degreeOf(vertex: V): Int64

    func edgesOf(vertex: V): Set<E>

    func inDegreeOf(vertex: V): Int64

    func incomingEdgesOf(vertex: V): Set<E>

    func outDegreeOf(vertex: V): Int64

    func outgoingEdgesOf(vertex: V): Set<E>

    func removeAllEdges(edges: Collection<E>): Bool

    func removeAllEdges(sourceVertex: V, targetVertex: V): ?Set<E>

    func removeAllVertices(vertices: Collection<V>): Bool

    func removeEdge(sourceVertex: V, targetVertex: V): ?E

    func removeEdge(e: E): Bool

    func removeVertex(v: V): Bool

    func vertexSet(): Set<V>

    func getEdgeSource(e: E): V

    func getEdgeTarget(e: E): V

    func getType(): GraphType

    static prop DEFAULT_EDGE_WEIGHT: Float64 {
        get() {
            return 1.0
        }
    }

    func getEdgeWeight(e: E): Float64

    func setEdgeWeight(e: E, weight: Float64): Unit

    func setEdgeWeight(sourceVertex: V, targetVertex: V, weight: Float64): Unit {
        let edge = this.getEdge(sourceVertex, targetVertex);
        if (edge.isNone()) {
            throw Exception("Edge not found");
        }

        this.setEdgeWeight(edge.getOrThrow(), weight);
    }

    func iterables(): GraphIterables<V, E> {
        return DefaultGraphIterables<V, E>(this);
    }
}
