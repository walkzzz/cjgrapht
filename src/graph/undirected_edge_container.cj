package cjgrapht.graph

import std.collection.*
import cjgrapht.util.*

public class UndirectedEdgeContainer<V, E> where E <: Equatable<E> {
    var vertexEdges: Set<E>
    private var unmodifiableVertexEdges: ?Set<E> = None;

    UndirectedEdgeContainer(edgeSetFactory: EdgeSetFactory<V, E>, vertex: V) {
        vertexEdges = edgeSetFactory.createEdgeSet(vertex)
    }

    public func getUnmodifiableVertexEdges(): Set<E> {
        if (unmodifiableVertexEdges.isNone()) {
            unmodifiableVertexEdges = UnmodifiableSet<E>.from(vertexEdges)
        }

        return unmodifiableVertexEdges.getOrThrow();
    }

    public func addEdge(e: E) {
        vertexEdges.put(e)
    }

    public func edgeCount(): Int64 {
        vertexEdges.size
    }

    public func removeEdge(e: E) {
        vertexEdges.remove(e)
    }
}
