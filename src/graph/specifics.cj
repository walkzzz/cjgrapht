package cjgrapht.graph

import std.collection.*

public interface Specifics<V, E> where E <: Equatable<E>, V <: Equatable<V> {
    func addVertex(vertex: V): Bool

    func getVertexSet(): Set<V>

    func getAllEdges(sourceVertex: V, targetVertex: V): ?Set<E>

    func getEdge(sourceVertex: V, targetVertex: V): ?E

    func addEdgeToTouchingVertices(sourceVertex: V, targetVertex: V, e: E): Bool

    func addEdgeToTouchingVerticesIfAbsent(sourceVertex: V, targetVertex: V, e: E): Bool

    func createEdgeToTouchingVerticesIfAbsent(sourceVertex: V, targetVertex: V, edgeSupplier: () -> E): ?E

    func degreeOf(vertex: V): Int64

    func edgesOf(vertex: V): Set<E>

    func inDegreeOf(vertex: V): Int64

    func incomingEdgesOf(vertex: V): Set<E>

    func outDegreeOf(vertex: V): Int64

    func outgoingEdgesOf(vertex: V): Set<E>

    func removeEdgeFromTouchingVertices(sourceVertex: V, targetVertex: V, e: E): Unit
}
