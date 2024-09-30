package cjgrapht.graph

import std.collection.*

public interface IntrusiveEdgesSpecifics<V, E> where E <: Equatable<E> {
    func getEdgeSource(e: E): V

    func getEdgeTarget(e: E): V

    func add(e: E, sourceVertex: V, targetVertex: V): Bool

    func containsEdge(e: E): Bool

    func getEdgeSet(): Set<E>

    func remove(e: E): Unit

    func getEdgeWeight(e: E): Float64

    func setEdgeWeight(e: E, weight: Float64): Unit
}
