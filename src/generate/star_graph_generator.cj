package cjgrapht.generate

import cjgrapht.graph.*
import std.collection.*

public class StarGraphGenerator<V, E> <: GraphGenerator<V, E, V> where V <: Equatable<V> & ToString & Hashable,
    E <: Equatable<E> & ToString {
    public static const CENTER_VERTEX: String = "Center Vertex"

    private let order: Int

    public init(order: Int) {
        if (order < 0) {
            throw IllegalArgumentException("Order must be non-negative")
        }
        this.order = order
    }

    public func generateGraph(target: Graph<V, E>, resultMap: ?Map<String, V>): Unit {
        if (order < 1) {
            return
        }

        let centerVertex: V = target.addVertex().getOrThrow()
        if (resultMap.isSome()) {
            resultMap.getOrThrow().put(CENTER_VERTEX, centerVertex)
        }

        for (_ in 0..(order - 1)) {
            let vertex: V = target.addVertex().getOrThrow()
            target.addEdge(vertex, centerVertex)
        }
    }
}