package cjgrapht.generate

import cjgrapht.graph.*
import std.collection.*

public class LinearGraphGenerator<V, E> <: GraphGenerator<V, E, V> where V <: Equatable<V> & ToString & Hashable,
    E <: Equatable<E> & ToString {
    public static const START_VERTEX: String = "Start Vertex"
    public static const END_VERTEX: String = "End Vertex"

    private let size: Int

    public init(size: Int) {
        if (size < 0) {
            throw IllegalArgumentException("size must be non-negative")
        }
        this.size = size
    }

    public func generateGraph(target: Graph<V, E>, resultMap: ?Map<String, V>): Unit {
        var lastVertex: ?V = None

        for (_ in 0..size) {
            let newVertex: V = target.addVertex().getOrThrow()
            
            if (lastVertex.isNone()) {
                if (resultMap.isSome()) {
                    resultMap.getOrThrow().put(START_VERTEX, newVertex)
                }
            } else {
                target.addEdge(lastVertex.getOrThrow(), newVertex)
            }

            lastVertex = newVertex
        }

        if ((resultMap.isSome()) && (lastVertex.isSome())) {
            resultMap.getOrThrow().put(END_VERTEX, lastVertex.getOrThrow())
        }
    }
}
