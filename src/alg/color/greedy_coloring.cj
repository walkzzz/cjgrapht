package cjgrapht.alg.color

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import std.collection.*
import std.math.*

public open class GreedyColoring<V, E> <: VertexColoringAlgorithm<V> where V <: Equatable<V> & ToString & Hashable,
    E <: Equatable<E> & ToString {
    protected static const SELF_LOOPS_NOT_ALLOWED = "Self-loops not allowed"

    protected let graph: Graph<V, E>

    public GreedyColoring(graph: Graph<V, E>) {
        this.graph = graph
    }

    protected open func getVertexOrdering(): Iterable<V> {
        return graph.vertexSet()
    }

    public func getColoring(): Coloring<V> {
        var maxColor: Int = -1
        let colors: Map<V, Int> = HashMap<V, Int>()
        let used: Set<Int> = HashSet<Int>()

        for (v in getVertexOrdering()) {
            for (e in graph.edgesOf(v)) {
                let u: V = Graphs.getOppositeVertex(graph, e, v)
                if (v == u) {
                    throw IllegalArgumentException(SELF_LOOPS_NOT_ALLOWED)
                }
                if (colors.contains(u)) {
                    used.put(colors.get(u).getOrThrow())
                }
            }

            var candidate: Int = 0
            while (used.contains(candidate)) {
                candidate++
            }
            used.clear()

            colors.put(v, candidate)
            maxColor = max(maxColor, candidate)
        }

        return ColoringImpl<V>(colors, maxColor + 1)
    }
}
