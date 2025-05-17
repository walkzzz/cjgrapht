package cjgrapht.graph

import cjgrapht.*
import cjgrapht.util.*
import std.collection.*

public class MaskEdgeSet<V, E> <: Set<E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    public MaskEdgeSet(
        protected let graph: Graph<V, E>,
        protected let edgeSet: Set<E>,
        protected let vertexMask: (V) -> Bool,
        protected let edgeMask: (E) -> Bool
    ) {}

    public func contains(a: Any): Bool {
        if (a is E) {
            let e = (a as E).getOrThrow()
           contains(e)
        }

        return false
    }
    public func contains(e: E): Bool {
            if (!edgeSet.contains(e)) {
                return false
            }
            return !edgeMask(e) && !vertexMask(graph.getEdgeSource(e)) && !vertexMask(graph.getEdgeTarget(e))

    }
    public func iterator(): Iterator<E> {
        return filter({s => !edgeMask(s) && !vertexMask(graph.getEdgeSource(s)) && !vertexMask(graph.getEdgeTarget(s))})(
            edgeSet)
    }

    public prop size: Int64 {
        get() {
            return count(
                filter({e => !edgeMask(e) && !vertexMask(graph.getEdgeSource(e)) && !vertexMask(graph.getEdgeTarget(e))}
                )(edgeSet))
        }
    }

    public func isEmpty(): Bool {
        return iterator().next().isNone()
    }

    public override func clone() {
        throw UnsupportedException()
    }
    public override func clear() {
        throw UnsupportedException()
    }
    public override func put(e: E) {
        throw UnsupportedException()
    }

    public override func containsAll(elements: Collection<E>): Bool {
        throw UnsupportedException()
    }
    public override func putAll(elements: Collection<E>): Unit {
        throw UnsupportedException()
    }

    public override func removeAll(elements: Collection<E>): Unit {
        throw UnsupportedException()
    }

    public override func remove(element: E): Bool {
        throw UnsupportedException()
    }
    public override func removeIf(predicate: (E) -> Bool): Unit {
        throw UnsupportedException()
    }
    public override func retainAll(elements: Set<E>): Unit {
        throw UnsupportedException()
    }

    public override func subsetOf(other: Set<E>): Bool {
        throw UnsupportedException()
    }
}
