package cjgrapht.alg.interfaces

import cjgrapht.graph.*
import std.collection.*

public interface KShortestPathAlgorithm<V, E> where E <: Equatable<E> & ToString, V <: Equatable<V> & ToString & Hashable {
    func getPaths(source: V, sink: V, k: Int64): ArrayList<GraphPath<V, E>> 
}