package cjgrapht.generate

import cjgrapht.graph.*
import std.collection.*

public interface GraphGenerator<V, E, T> where V <: Equatable<V> & ToString, E <: Equatable<E> & ToString,
    T <: Equatable<T> & ToString & Hashable {
    func generateGraph(target: Graph<V, E>, resultMap: ?Map<String, T>): Unit

    func generateGraph(target: Graph<V, E>): Unit {
        generateGraph(target, None)
    }
}
