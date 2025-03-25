package cjgrapht.alg.linkprediction

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import cjgrapht.util.*
import std.collection.*
import std.math.*
import std.sort.*

public class JaccardCoefficientLinkPrediction<V, E> <: LinkPredictionAlgorithm<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    private let graph: Graph<V, E>

    public init(graph: Graph<V, E>) {
        this.graph = graph
    }

    public override func predict(u: V, v: V): Float64 {
        if (u == v) {
            return 1.0
        }

        let gu: ArrayList<V> = Graphs.successorListOf(graph, u)
        let gv: ArrayList<V> = Graphs.successorListOf(graph, v)

        let union: Set<V> = HashSet<V>(gu)
        union.putAll(HashSet<V>(gv))

        if (union.isEmpty()) {
            // TODO:Implement LinkPredictionIndexNotWellDefinedException
            throw Exception("Query nodes have no neighbor in common")
        }

        let intersection: Set<V> = HashSet<V>(gu)
        intersection.retainAll(HashSet<V>(gv))

        return Float64(intersection.size) / Float64(union.size)
    }
}
