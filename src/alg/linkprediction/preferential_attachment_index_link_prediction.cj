package cjgrapht.alg.linkprediction

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import cjgrapht.util.*
import std.collection.*
import std.math.*
import std.sort.*


public class PreferentialAttachmentLinkPrediction<V, E> <: LinkPredictionAlgorithm<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    private let graph: Graph<V, E>

    public init(graph: Graph<V, E>) {
        this.graph = graph
    }

    public func predict(u: V, v: V) : Float64 {
        let du = graph.outDegreeOf(u)
        let dv = graph.outDegreeOf(v)

        return Float64(du) * Float64(dv)
    }
}