package cjgrapht.alg.spanning

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import cjgrapht.util.*
import std.collection.*

public class KruskalMinimumSpanningTree<V, E> <: SpanningTreeAlgorithm<E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    private let graph: Graph<V, E>

    public init(graph: Graph<V, E>) {
        this.graph = graph
    }

    public func compareEdge(edge1: E, edge2: E): Ordering {
        let weight1: Float64 = graph.getEdgeWeight(edge1)
        let weight2: Float64 = graph.getEdgeWeight(edge2)
        if (weight1 <= weight2) {
            return Ordering.LT
        }
        return Ordering.GT
    }

    public func getSpanningTree(): SpanningTree<E> {
        let forest: UnionFind<V> = UnionFind<V>(graph.vertexSet())
        let allEdges: ArrayList<E> = ArrayList<E>(graph.edgeSet())
        let edgeList: Set<E> = HashSet<E>()
        var spanningTreeCost: Float64 = 0.0

        allEdges.sortBy(stable: false, comparator: compareEdge)

        for (edge in allEdges) {
            let source: V = graph.getEdgeSource(edge)
            let target: V = graph.getEdgeTarget(edge)
            if (forest.find(source) == forest.find(target)) {
                continue;
            }
            forest.union(source, target)
            edgeList.put(edge)
            spanningTreeCost += graph.getEdgeWeight(edge)
        }

        return SpanningTreeImpl(edgeList, spanningTreeCost)
    }
}
