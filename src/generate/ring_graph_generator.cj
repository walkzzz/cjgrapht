package cjgrapht.generate

import cjgrapht.graph.*
import std.collection.*

public class RingGraphGenerator<V, E> <: GraphGenerator<V, E, V> where V <: Equatable<V> & ToString & Hashable,
    E <: Equatable<E> & ToString {
    private let size: Int

    public init(size: Int) {
        if (size < 0) {
            throw IllegalArgumentException("size must be non-negative")
        }
        this.size = size
    }

    public func generateGraph(target: Graph<V, E>, _: ?Map<String, V>): Unit {
        if (size < 1) {
            return
        }

        let privateMap: Map<String, V> = HashMap<String, V>()

        let gen = LinearGraphGenerator<V, E>(size)
        gen.generateGraph(target, privateMap)

        let startVertex: V = privateMap[LinearGraphGenerator<V, E>.START_VERTEX]
        let endVertex: V = privateMap[LinearGraphGenerator<V, E>.END_VERTEX]
        target.addEdge(endVertex, startVertex)
    }
}
