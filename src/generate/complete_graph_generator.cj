package cjgrapht.generate

import cjgrapht.graph.*
import std.collection.*

public class CompleteGraphGenerator<V, E> <: GraphGenerator<V, E, V> where V <: Equatable<V> & ToString & Hashable,
    E <: Equatable<E> & ToString {
    private let size: Int

    public CompleteGraphGenerator(size: Int) {
        if (size < 0) {
            throw IllegalArgumentException("size must be non-negative")
        }
        this.size = size
    }

    public init() {
        size = 0
    }

    public func generateGraph(target: Graph<V, E>, _: ?Map<String, V>): Unit {

        // TODO: 在GraphTests实现后替换这里的代码
        // GraphTests.requireDirectedOrUndirected(target)
        if (!target.getType().isDirected() && !target.getType().isUndirected()) {
            throw IllegalArgumentException("Graph must be directed or undirected")
        }

        let isDirected: Bool = target.getType().isDirected()

        for (_ in 0..size) {
            target.addVertex()
        }

        let nodes: ArrayList<V> = collectArrayList<V>(target.vertexSet())

        for (i in 0..nodes.size) {
            for (j in i + 1..nodes.size) {
                let v: V = nodes.get(i).getOrThrow()
                let u: V = nodes.get(j).getOrThrow()
                target.addEdge(v, u)
                if (isDirected) {
                    target.addEdge(u, v)
                }
            }
        }
    }
}
