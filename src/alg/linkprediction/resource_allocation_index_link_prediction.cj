package cjgrapht.alg.linkprediction

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import cjgrapht.util.*
import std.collection.*
import std.math.*
import std.sort.*

public class ResourceAllocationIndexLinkPrediction<V, E> <: LinkPredictionAlgorithm<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    private let graph: Graph<V, E>

    public init(graph: Graph<V, E>) {
        this.graph = graph
    }

    public func predict(u: V, v: V) : Float64 {
        let gu: ArrayList<V> = Graphs.successorListOf(graph, u)
        let gv: ArrayList<V> = Graphs.successorListOf(graph, v)

        let intersection: Set<V> = HashSet<V>(gu)
        intersection.retainAll(HashSet<V>(gv))

        var result: Float64 = 0.0

        for (vertex in intersection) {
            let degree = graph.outDegreeOf(vertex)
            if (degree == 0) {
                // TODO:Implement LinkPredictionIndexNotWellDefinedException
                throw Exception("Index not well defined")
            }
            result += 1.0 / Float64(degree)
        }
        
        return result
    }
}