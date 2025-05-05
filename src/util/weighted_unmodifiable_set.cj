package cjgrapht.util

import std.collection.*

public interface WeightedUnmodifiableSet<E> <: Set<E> where E <: Equatable<E> & ToString & Hashable {
    func clear() {
        throw UnsupportedException("The set is unmodifiable")
    }

    func put(_: E): Bool {
        throw UnsupportedException("The set is unmodifiable")
    }

    func putAll(_: Collection<E>) {
        throw UnsupportedException("The set is unmodifiable")
    }

    func remove(_: E) {
        throw UnsupportedException("The set is unmodifiable")
    }

    func removeAll(_: Collection<E>) {
        throw UnsupportedException("The set is unmodifiable")
    }

    func removeIf(_: (E) -> Bool) {
        throw UnsupportedException("The set is unmodifiable")
    }

    func retainAll(_: Set<E>) {
        throw UnsupportedException("The set is unmodifiable")
    }

    func clone(): Set<E> { //TODO
        throw UnsupportedException("This operation is currently unsuppored")
    }

    func subsetOf(_: Set<E>) { //TODO
        throw UnsupportedException("This operation is currently unsuppored")
    }

    static func from(backingSet: Set<E>) {
        return SetAsWeightedUnmodifiableSet<E>(backingSet)
    }

    static func from(backingSet: Set<E>, weight: Float64) {
        return SetAsWeightedUnmodifiableSet<E>(backingSet, weight)
    }
}

public class SetAsWeightedUnmodifiableSet<E> <: WeightedUnmodifiableSet<E> & Equatable<SetAsWeightedUnmodifiableSet<E>> where E <: Equatable<E> & ToString & Hashable {
    public let backingSet: Set<E>
    public let weight: Float64

    public SetAsWeightedUnmodifiableSet(backingSet: Set<E>) {
        this.backingSet = backingSet
        this.weight = Float64(backingSet.size)
    }

    public init(backingSet: Set<E>, weight: Float64) {
        this.backingSet = backingSet
        this.weight = weight
    }

    public func getWeight(): Float64 {
        return weight
    }

    public prop size: Int64 {
        get() {
            return backingSet.size
        }
    }

    public func isEmpty(): Bool {
        return backingSet.isEmpty()
    }

    public func contains(e: E): Bool {
        return backingSet.contains(e)
    }

    public func iterator(): Iterator<E> {
        return backingSet.iterator()
    }

    public func toArray(): Array<E> {
        return backingSet.toArray()
    }

    public func containsAll(c: Collection<E>): Bool {
        for (e in c) {
            if (!contains(e)) {
                return false
            }
        }
        return true
    }

    public operator func ==(other: SetAsWeightedUnmodifiableSet<E>): Bool {
        if (refEq(this, other)) {
            return true
        }

        if (this.backingSet.size != other.backingSet.size) {
            return false
        }
        for (e in this.backingSet) {
            if (!other.backingSet.contains(e)) {
                return false
            }
        }
        return true
    }

    public operator func !=(other: SetAsWeightedUnmodifiableSet<E>): Bool {
        return !(this == other)
    }

    public func equals(other: SetAsWeightedUnmodifiableSet<E>): Bool {
        return this == other
    }

    public func hashCode(): Int64 { //TODO
        throw UnsupportedException("This operation is currently unsuppored")
    }
}
