package cjgrapht.graph

import std.collection.*
import cjgrapht.*

public interface GraphSpecificsStrategy<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString {
    func getIntrusiveEdgesSpecificsFactory(): (GraphType) -> IntrusiveEdgesSpecifics<V, E>

    func getSpecificsFactory(): (Graph<V, E>, GraphType) -> Specifics<V, E>

    func getEdgeSetFactory(): EdgeSetFactory<V, E> {
        HashSetEdgeSetFactory<V, E>()
    }
}
