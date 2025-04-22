package cjgrapht.alg.matching

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import cjgrapht.util.*
import std.collection.*
import std.sort.*

public class GreedyMaximumCardinalityMatching<V, E> <: MatchingAlgorithm<V, E> where E <: Equatable<E> & Hashable & ToString,
    V <: Equatable<V> & Hashable & ToString {
    private let graph: Graph<V, E>
    private let sort: Bool

    public GreedyMaximumCardinalityMatching(graph: Graph<V, E>, sort: Bool) {
        this.graph = graph
        this.sort = sort
    }

    public func getMatching(): Matching<V, E> {
        let matched = HashSet<V>()
        let edges = HashSet<E>()
        var cost: Float64 = 0.0

        if (sort) {
            // sort edges in increasing order of the total degree of their endpoints
            let allEdges = Array(graph.edgeSet())
            allEdges.sortBy(stable: true) {
                e1: E, eht: E =>
                let sourceE1 = graph.getEdgeSource(e1)
                let targetE1 = graph.getEdgeTarget(e1)
                let degreeE1 = graph.degreeOf(sourceE1) + graph.degreeOf(targetE1)

                let sourceEht = graph.getEdgeSource(eht)
                let targetEht = graph.getEdgeTarget(eht)
                let degreeEht = graph.degreeOf(sourceEht) + graph.degreeOf(targetEht)

                if (degreeE1 < degreeEht) {
                    return Ordering.LT
                }
                if (degreeE1 > degreeEht) {
                    return Ordering.GT
                }
                return Ordering.EQ
            }

            for (e in allEdges) {
                let v = graph.getEdgeSource(e)
                let w = graph.getEdgeTarget(e)
                if (!(v == w) && !matched.contains(v) && !matched.contains(w)) {
                    edges.put(e)
                    matched.put(v)
                    matched.put(w)
                    cost += graph.getEdgeWeight(e)
                }
            }
        } else {
            for (v in graph.vertexSet()) {
                if (matched.contains(v)) {
                    continue
                }

                for (e in graph.edgesOf(v)) {
                    let w = Graphs.getOppositeVertex(graph, e, v)
                    if (!(v == w) && !matched.contains(w)) {
                        edges.put(e)
                        matched.put(v)
                        matched.put(w)
                        cost += graph.getEdgeWeight(e)
                        break
                    }
                }
            }
        }
        return MatchingImpl<V, E>(graph, edges, cost)
    }
}
