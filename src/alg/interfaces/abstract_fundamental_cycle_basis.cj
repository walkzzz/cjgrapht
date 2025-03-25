package cjgrapht.alg.interfaces

import cjgrapht.graph.*
import cjgrapht.util.*
import std.collection.*

public abstract class AbstractFundamentalCycleBasis<V, E> <: CycleBasisAlgorithm<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    protected let graph: Graph<V, E>

    public AbstractFundamentalCycleBasis(graph: Graph<V, E>) {
        if (!graph.getType().isDirected() && !graph.getType().isUndirected()) {
            throw IllegalArgumentException("GRAPH_MUST_BE_DIRECTED_OR_UNDIRECTED")
        }

        this.graph = graph
    }

    public func getCycleBasis(): CycleBasis<V, E> {
        let spanningForest: Map<V, E> = computeSpanningForest()
        let treeEdges: Set<E> = HashSet<E>(spanningForest.values())
        let cycles: Set<HashArrayList<E>> = HashSet<HashArrayList<E>>()
        var length: Int64 = 0
        var weight: Float64 = 0.0

        for (e in graph.edgeSet()) {
            if (!treeEdges.contains(e)) {
                let c: (HashArrayList<E>, Float64) = buildFundamentalCycle(e, spanningForest)
                cycles.put(c[0])
                length += c[0].arr.size
                weight += c[1]
            }
        }

        return CycleBasisImpl<V, E>(graph, cycles, length, weight)
    }

    protected func computeSpanningForest(): Map<V, E>

    private func buildFundamentalCycle(e: E, spanningForest: Map<V, E>): (HashArrayList<E>, Float64) {
        let source: V = graph.getEdgeSource(e)
        let target: V = graph.getEdgeTarget(e)

        // handle self-loops
        if (source == target) {
            return (HashArrayList<E>(ArrayList<E>([e])), graph.getEdgeWeight(e))
        }

        /*
         * traverse half cycle
         */
        let path1: Set<E> = HashSet<E>([e])
        var cur: V = source
        while (cur != target) {
            if (let Some(edgeToParent) <- spanningForest.get(cur)) {
                let parent: V = Graphs.getOppositeVertex(graph, edgeToParent, cur)
                path1.put(edgeToParent)
                cur = parent
            } else {
                break
            }
        }

        var path2Weight: Float64 = 0.0
        let path2: HashArrayList<E> = HashArrayList<E>(ArrayList<E>())
        if (cur != target) {
            cur = target
            while (true) {
                if (let Some(edgeToParent) <- spanningForest.get(cur)) {
                    let parent: V = Graphs.getOppositeVertex(graph, edgeToParent, cur)
                    if (path1.contains(edgeToParent)) {
                        path1.remove(edgeToParent)
                    } else {
                        path2.arr.append(edgeToParent)
                        path2Weight += graph.getEdgeWeight(edgeToParent)
                    }
                    cur = parent
                } else {
                    break
                }
            }
        }

        for (a in path1) {
            path2Weight += graph.getEdgeWeight(a)
            path2.arr.prepend(a)
        }

        return (path2, path2Weight)
    }
}
