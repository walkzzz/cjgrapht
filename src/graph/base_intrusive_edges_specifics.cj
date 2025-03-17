package cjgrapht.graph

import bandaid.collection.map.*
import cjgrapht.util.*
import std.collection.*

public abstract class BaseIntrusiveEdgesSpecifics<V, E> where E <: Equatable<E> & ToString, V <: Equatable<V> & ToString {
    protected var unmodifiableEdgeSet: ?UnmodifiableSet<E> = None

    protected BaseIntrusiveEdgesSpecifics(let edgeMap: Map<E, IntrusiveEdge<V>>) {}

    public func containsEdge(e: E): Bool {
        return edgeMap.contains(e)
    }

    public func getEdgeSet(): UnmodifiableSet<E> {
        if (unmodifiableEdgeSet.isNone()) {
            unmodifiableEdgeSet = UnmodifiableSet<E>.from(edgeMap.keys())
        }
        return unmodifiableEdgeSet.getOrThrow()
    }

    public func remove(e: E): Unit {
        edgeMap.remove(e)
    }

    public func getEdgeSource(e: E): V {
        let ie = getIntrusiveEdge(e)
        if (ie.isNone()) {
            throw IllegalArgumentException("no such edge in graph: ${e}")
        } else if (ie.getOrThrow().source.isNone()) {
            throw IllegalStateException("source not assigned")
        }

        return ie.getOrThrow().source.getOrThrow()
    }

    public func getEdgeTarget(e: E): V {
        let ie = getIntrusiveEdge(e)
        if (ie.isNone()) {
            throw IllegalArgumentException("no such edge in graph: ${e}")
        } else if (ie.getOrThrow().target.isNone()) {
            throw IllegalStateException("target not assigned")
        }

        return ie.getOrThrow().target.getOrThrow()
    }

    public func getEdgeWeight(_: E): Float64 {
        return Graph<V, E>.DEFAULT_EDGE_WEIGHT
    }

    public func setEdgeWeight(_: E, _: Float64) {
        throw UnsupportedException()
    }

    public func add(e: E, source: V, target: V): Bool

    protected func addIntrusiveEdge(edge: E, sourceVertex: V, targetVertex: V, e: IntrusiveEdge<V>): Bool {
        if (e.source.isNone() && e.target.isNone()) {
            e.source = sourceVertex
            e.target = targetVertex
        } else if (e.source != sourceVertex || e.target != targetVertex) {
            throw IntrusiveEdgeException(e.source, e.target)
        }

        return putIfAbsent<E, IntrusiveEdge<V>>(edgeMap, edge, e).isNone()
    }

    protected func getIntrusiveEdge(e: E): ?IntrusiveEdge<V>
}
