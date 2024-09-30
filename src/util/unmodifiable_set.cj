package cjgrapht.util

import std.collection.*

public interface UnmodifiableSet<T> <: Set<T> where T <: Equatable<T> {
    func clear() {
        throw UnsupportedException("The set is unmodifiable")
    }

    func put(_: T): Bool {
        throw UnsupportedException("The set is unmodifiable")
    }

    func putAll(_: Collection<T>) {
        throw UnsupportedException("The set is unmodifiable")
    }

    func remove(_: T) {
        throw UnsupportedException("The set is unmodifiable")
    }

    func removeAll(_: Collection<T>) {
        throw UnsupportedException("The set is unmodifiable")
    }

    func removeIf(_: (T) -> Bool) {
        throw UnsupportedException("The set is unmodifiable")
    }

    func retainAll(_: Set<T>) {
        throw UnsupportedException("The set is unmodifiable")
    }

    func clone(): Set<T> {
        throw UnsupportedException("This operation is currently unsuppored")
    }

    func subsetOf(_: Set<T>) {
        throw UnsupportedException("This operation is currently unsuppored")
    }

    static func from(s: Set<T>): UnmodifiableSet<T> {
        return SetAsUnmodifiableSet<T>(s)
    }

    static func from(c: EquatableCollection<T>): UnmodifiableSet<T> {
        return EquatableCollectionAsUnmodifiableSet<T>(c)
    }
}

public class SetAsUnmodifiableSet<T> <: UnmodifiableSet<T> where T <: Equatable<T> {
    public SetAsUnmodifiableSet(let set: Set<T>) {
    }

    public func isEmpty(): Bool {
        return set.isEmpty()
    }

    public func iterator(): Iterator<T> {
        return set.iterator()
    }

    public prop size: Int64 {
        get() {
            return set.size
        }
    }

    public func contains(t: T): Bool {
        return set.contains(t)
    }

    public func containsAll(t: Collection<T>): Bool {
        return set.containsAll(t)
    }
}

public class EquatableCollectionAsUnmodifiableSet<T> <: UnmodifiableSet<T> where T <: Equatable<T> {
    public EquatableCollectionAsUnmodifiableSet(let set: EquatableCollection<T>) {
    }

    public func isEmpty(): Bool {
        return set.isEmpty()
    }

    public func iterator(): Iterator<T> {
        return set.iterator()
    }

    public prop size: Int64 {
        get() {
            return set.size
        }
    }

    public func contains(t: T): Bool {
        return set.contains(t)
    }

    public func containsAll(t: Collection<T>): Bool {
        return set.containsAll(t)
    }
}
