package cjgrapht.alg.interfaces

import cjgrapht.util.*
import std.collection.*

public interface Spanner<E> <: Set<E> where E <: Equatable<E> & ToString & Hashable {
    func getWeight(): Float64
}

public interface SpannerAlgorithm<E> where E <: Equatable<E> & ToString & Hashable {
    func getSpanner(): Spanner<E>
}

public class SpannerImpl<E> <: WeightedUnmodifiableSet<E> & Spanner<E> where E <: Equatable<E> & ToString & Hashable {
    protected let edges: Set<E>
    protected let weight: Float64

    protected SpannerImpl(edges: Set<E>) {
        this.edges = edges
        this.weight = Float64(edges.size)
    }

    protected init(edges: Set<E>, weight: Float64) {
        this.edges = edges
        this.weight = weight
    }

    public func getWeight(): Float64 {
        return weight
    }

    public prop size: Int64 {
        get() {
            return edges.size
        }
    }

    public func isEmpty(): Bool {
        return edges.isEmpty()
    }

    public func contains(e: E): Bool {
        return edges.contains(e)
    }

    public func iterator(): Iterator<E> {
        return edges.iterator()
    }

    public func toArray(): Array<E> {
        return edges.toArray()
    }

    public func containsAll(c: Collection<E>): Bool {
        for (e in c) {
            if (!contains(e)) {
                return false
            }
        }
        return true
    }

    public func toString(): String {
        return "Spanner [weight=${weight},edges=${edges as String}]"
    }
}
