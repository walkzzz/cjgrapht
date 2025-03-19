package cjgrapht.graph

import bandaid.collection.map.*
import cjgrapht.util.*
import std.collection.*

public class WeightedIntrusiveEdgesSpecifics<V, E> <: IntrusiveEdgesSpecifics<V, E> where E <: Equatable<E> & ToString,
    V <: Equatable<V> & ToString {
    protected var unmodifiableEdgeSet: ?UnmodifiableSet<E> = None

    protected WeightedIntrusiveEdgesSpecifics(let edgeMap: Map<E, IntrusiveWeightedEdge<V>>) {}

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

    public func getEdgeWeight(e: E): Float64 {
        let ie: ?IntrusiveWeightedEdge<V> = getIntrusiveEdge(e);
        if (ie.isNone()) {
            throw IllegalArgumentException("no such edge in graph: ${e}");
        }
        return ie.getOrThrow().weight;
    }

    public func setEdgeWeight(e: E, weight: Float64): Unit {
        let ie: ?IntrusiveWeightedEdge<V> = getIntrusiveEdge(e);
        if (ie.isNone()) {
            throw IllegalArgumentException("no such edge in graph: ${e}");
        }
        ie.getOrThrow().weight = weight
    }

    // TODO: 根据jgrapht的代码修改了add函数，补上了类型判断和对addIntrusiveEdge函数的调用
    public func add(e: E, sourceVertex: V, targetVertex: V): Bool {
        if (e is IntrusiveWeightedEdge<V>) {
            let e_iw = e as IntrusiveWeightedEdge<V>
            return addIntrusiveEdge(e, sourceVertex, targetVertex, e_iw.getOrThrow());
        }
        var previousSize: Int64 = edgeMap.size;
        var intrusiveEdge: IntrusiveWeightedEdge<V> = computeIfAbsent<E, IntrusiveWeightedEdge<V>>(edgeMap, e,
            {_ => IntrusiveWeightedEdge<V>()});
        if (previousSize < edgeMap.size) { // edge was added
            intrusiveEdge.source = sourceVertex
            intrusiveEdge.target = targetVertex
            return true;
        }
        return false;
    }

    protected func addIntrusiveEdge(edge: E, sourceVertex: V, targetVertex: V, e: IntrusiveWeightedEdge<V>): Bool {
        if (e.source.isNone() && e.target.isNone()) {
            e.source = sourceVertex
            e.target = targetVertex
        } else if (e.source != sourceVertex || e.target != targetVertex) {
            throw IntrusiveEdgeException(e.source, e.target)
        }

        return putIfAbsent<E, IntrusiveWeightedEdge<V>>(edgeMap, edge, e).isNone()
    }

    protected func getIntrusiveEdge(e: E): ?IntrusiveWeightedEdge<V> {
        if (e is IntrusiveWeightedEdge<V>) {
            return e as IntrusiveWeightedEdge<V>
        }
        return edgeMap.get(e);
    }
}
