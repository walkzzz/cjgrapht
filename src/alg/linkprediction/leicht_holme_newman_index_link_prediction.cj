package cjgrapht.alg.linkprediction

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import cjgrapht.util.*
import std.collection.*
import std.math.*
import std.sort.*

public class LeichtHolmeNewmanIndexLinkPrediction<V, E> <: LinkPredictionAlgorithm<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    private let graph: Graph<V, E>

    public init(graph: Graph<V, E>) {
        this.graph = graph
    }

    public func predict(u: V, v: V): Float64 {
        let du: Int64 = graph.outDegreeOf(u)
        let dv: Int64 = graph.outDegreeOf(v)

        if (du == 0 || dv == 0) {
            // TODO:Implement LinkPredictionIndexNotWellDefinedException
            throw Exception("Query vertex with zero neighbors")
        }

        let gu: ArrayList<V> = Graphs.successorListOf(graph, u)
        let gv: ArrayList<V> = Graphs.successorListOf(graph, v)

        let intersection: Set<V> = HashSet<V>(gu)
        intersection.retainAll(HashSet<V>(gv))

        return Float64(intersection.size) / Float64(du) * Float64(dv)
    }
}
