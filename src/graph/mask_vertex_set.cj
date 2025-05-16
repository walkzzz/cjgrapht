package cjgrapht.graph

import cjgrapht.*
import std.collection.*
import cjgrapht.util.*

public class MaskVertexSet<V> <: Set<V> where V <: Equatable<V> & ToString & Hashable {
    public MaskVertexSet(
        private let vertexSet: Set<V>,
        private let Mask: (V) -> Bool
    ) {}

    public func contains(a: Any): Bool {
        if (a is V) {
            let v = (a as V).getOrThrow()
            return contains(v)
        }
        return false
    }

    public func contains(v: V): Bool {
        if (!vertexSet.contains(v)) {
            return false
        }
        return !Mask(v)
    }

    public func iterator(): Iterator<V> {
        vertexSet |> filter {v => !Mask(v)}
    }

    public prop size: Int64 {
        get() {
            return count(filter({v => !Mask(v)})(vertexSet))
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

    public override func put(v: V) {
        throw UnsupportedException()
    }

    public override func containsAll(elements: Collection<V>): Bool {
        throw UnsupportedException()
    }

    public override func putAll(elements: Collection<V>): Unit {
        throw UnsupportedException()
    }

    public override func removeAll(elements: Collection<V>): Unit {
        throw UnsupportedException()
    }

    public override func remove(element: V): Bool {
        throw UnsupportedException()
    }

    public override func removeIf(predicate: (V) -> Bool): Unit {
        throw UnsupportedException()
    }
    
    public override func retainAll(elements: Set<V>): Unit {
        throw UnsupportedException()
    }

    public override func subsetOf(other: Set<V>): Bool {
        throw UnsupportedException()
    }
}
