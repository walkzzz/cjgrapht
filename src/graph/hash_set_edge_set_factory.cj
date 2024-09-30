package cjgrapht.graph

import std.collection.*

public class HashSetEdgeSetFactory<V, E> <: EdgeSetFactory<V, E> where E <: Equatable<E> & Hashable {
    public func createEdgeSet(_: V): Set<E> {
        return HashSet<E>()
    }
}
