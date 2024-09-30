package cjgrapht.graph

import std.collection.*

public interface EdgeSetFactory<V, E> where E <: Equatable<E> {
    func createEdgeSet(vertex: V): Set<E>
}
