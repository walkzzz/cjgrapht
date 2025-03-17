package cjgrapht.alg.interfaces

import cjgrapht.graph.*
import std.collection.*

public interface Matching<V, E> where E <: Equatable<E> & ToString, V <: Equatable<V> & ToString {
    func getGraph(): Graph<V, E>

    func getWeight(): Float64

    func getEdges(): Set<E>

    func isMatched(v: V): Bool {
        let edges = getEdges()
        let graphEdges = getGraph().edgesOf(v)
        for (e in graphEdges) {
            if (edges.contains(e)) {
                return true
            }
        }
        return false
    }

    func isPerfect(): Bool {
        return Float64(getEdges().size) == Float64(getGraph().vertexSet().size) / 2.0
    }

    func iterator(): Iterator<E> {
        return getEdges().iterator()
    }
}
