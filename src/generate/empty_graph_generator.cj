package cjgrapht.generate

import cjgrapht.graph.*
import std.collection.*

public class EmptyGraphGenerator<V, E> <: GraphGenerator<V, E, V> where V <: Equatable<V> & ToString & Hashable,
    E <: Equatable<E> & ToString {
    private let size: Int

    public init(size: Int) {
        if (size < 0) {
            throw IllegalArgumentException("size must be non-negative")
        }
        this.size = size
    }

    public func generateGraph(target: Graph<V, E>, _: ?Map<String, V>): Unit {
        for (_ in 0..size) {
            target.addVertex()
        }
    }
 }