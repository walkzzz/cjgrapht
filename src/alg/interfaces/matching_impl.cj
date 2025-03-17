package cjgrapht.alg.interfaces

import cjgrapht.graph.*
import std.collection.*

public class MatchingImpl<V, E> <: Matching<V, E> where E <: Equatable<E> & ToString,
    V <: Equatable<V> & Hashable & ToString {
    private let graph: Graph<V, E>
    private let edges: Set<E>
    private let weight: Float64
    private var matchedVertices: ?Set<V> = None

    public MatchingImpl(graph: Graph<V, E>, edges: Set<E>, weight: Float64) {
        this.graph = graph
        this.edges = edges
        this.weight = weight
    }

    public func getGraph(): Graph<V, E> {
        return graph
    }

    public func getWeight(): Float64 {
        return weight
    }

    public func getEdges(): Set<E> {
        return edges
    }

    public func isMached(v: V): Bool {
        if (matchedVertices.isNone()) {
            matchedVertices = HashSet<V>()
            for (e in edges) {
                matchedVertices.getOrThrow().put(graph.getEdgeSource(e))
                matchedVertices.getOrThrow().put(graph.getEdgeTarget(e))
            }
        }
        return matchedVertices.getOrThrow().contains(v)
    }

    public func toString(): String {
        // cangjie Set 没有实现tostring，暂时搁置
        // return "Matching [edges= ${edges}, weight=${weight}]"
        // TODO
        throw Exception("not implemented")
    }
}
