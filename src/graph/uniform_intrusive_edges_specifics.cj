package cjgrapht.graph

import std.collection.*
import bandaid.collection.map.*

public class UniformIntrusiveEdgesSpecifics<V, E> <: BaseIntrusiveEdgesSpecifics<V, E> & IntrusiveEdgesSpecifics<V, E> where E <: Equatable<E> & ToString,
    V <: Equatable<V> & ToString {
    public UniformIntrusiveEdgesSpecifics(map: Map<E, IntrusiveEdge<V>>) {
        super(map)
    }

    public func add(e: E, sourceVertex: V, targetVertex: V) {
        if (e is IntrusiveEdge<V>) {
            return addIntrusiveEdge(e, sourceVertex, targetVertex, (e as IntrusiveEdge<V>).getOrThrow())
        } else {
            let previousSize = edgeMap.size
            let intrusiveEdge = computeIfAbsent(edgeMap, e, {_ => IntrusiveEdge<V>()})
            if (previousSize < edgeMap.size) {
                intrusiveEdge.source = sourceVertex
                intrusiveEdge.target = targetVertex
                return true;
            }
            return false
        }
    }

    protected func getIntrusiveEdge(e: E): ?IntrusiveEdge<V> {
        return e as IntrusiveEdge<V> ?? edgeMap.get(e)
    }
}
 