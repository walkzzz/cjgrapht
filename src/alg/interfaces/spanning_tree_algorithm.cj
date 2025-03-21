package cjgrapht.alg.interfaces

import std.collection.*

public interface SpanningTree<E> <: Iterable<E> where E <: Equatable<E> & ToString & Hashable {
    func getWeight(): Float64

    func getEdges(): Set<E>

    func iterator(): Iterator<E> {
        return getEdges().iterator()
    }
}

public interface SpanningTreeAlgorithm<E> where E <: Equatable<E> & ToString & Hashable {
    func getSpanningTree(): SpanningTree<E>
}

public class SpanningTreeImpl<E> <: SpanningTree<E> where E <: Equatable<E> & ToString & Hashable {
    private let weight: Float64
    private let edges: Set<E>

    public SpanningTreeImpl(edges: Set<E>, weight: Float64) {
        this.edges = edges
        this.weight = weight
    }

    public func getWeight(): Float64 {
        return weight
    }

    public func getEdges(): Set<E> {
        return edges
    }

    public func toString(): String {
        return "Spanning-Tree [weight=${weight},edges=${edges as String}]"
    }
}
