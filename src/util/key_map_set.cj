package cjgrapht.util

import std.collection.*

public class KeyMapSet<T, V> <: Set<T> where T <: Equatable<T> {
    public KeyMapSet(private let map: Map<T, V>) {}

    public func contains(element: T): Bool {
        if (map.contains(element)) {
            return true;
        } else {
            return false;
        }
    }

    public func subsetOf(_: Set<T>): Bool {
        throw UnsupportedException()
    }

    public func containsAll(elements: Collection<T>): Bool {
        if (map.containsAll(elements)) {
            return true
        } else {
            return false
        }
    }

    public func put(_: T): Bool {
        throw UnsupportedException()
    }

    public func putAll(_: Collection<T>): Unit {
        throw UnsupportedException()
    }

    public func remove(element: T): Bool {
        map.remove(element)
        return true;
    }

    public func removeAll(_: Collection<T>): Unit {
        throw UnsupportedException()
    }

    public func removeIf(_: (T) -> Bool): Unit {
        throw UnsupportedException()
    }

    public func clear(): Unit {
        throw UnsupportedException()
    }

    public func retainAll(_: Set<T>): Unit {
        throw UnsupportedException()
    }

    public func clone(): Set<T> {
        throw UnsupportedException()
    }

    public prop size: Int64 {
        get() {
            map.keys().size
        }
    }

    public func isEmpty(): Bool {
        throw UnsupportedException()
    }

    public func toArray(): Array<T> {
        throw UnsupportedException()
    }

    public func iterator(): Iterator<T> {
        return map.keys().iterator()
    }
}
