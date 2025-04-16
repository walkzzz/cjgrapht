package cjgrapht.util

import std.collection.*

public interface UnmodifiableUnionSet<T> <: Set<T> where T <: Equatable<T> {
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

    func clone(): Set<T> { //TODO
        throw UnsupportedException("This operation is currently unsuppored")
    }

    func subsetOf(_: Set<T>) { //TODO
        throw UnsupportedException("This operation is currently unsuppored")
    }

    static func from(first: Set<T>, second: Set<T>) {
        return SetAsUnmodifiableUnionSet<T>(first, second)
    }
}

public class SetAsUnmodifiableUnionSet<T> <: UnmodifiableUnionSet<T> where T <: Equatable<T> {
    public SetAsUnmodifiableUnionSet(let first: Set<T>, let second: Set<T>) {
    }

    public func isEmpty(): Bool {
        return first.isEmpty() && second.isEmpty()
    }

    public func iterator(): Iterator<T> {
        return UnionIterator<T>(orderSetsBySize())
    }

    public prop size: Int64 {
        get() {
            let ordering: SetSizeOrdering<T> = orderSetsBySize()
            let bigger: Set<T> = ordering.bigger
            var count: Int64 = ordering.biggerSize

            for (e in ordering.smaller) {
                if (!bigger.contains(e)) {
                    count++
                }
            }
            return count
        }
    }

    public func contains(t: T): Bool {
        return first.contains(t) || second.contains(t)
    }

    public func containsAll(c: Collection<T>): Bool {
        for (e in c) {
            if (!contains(e)) {
                return false
            }
        }
        return true
    }

    private func orderSetsBySize(): SetSizeOrdering<T> {
        let firstSize: Int64 = first.size
        let secondSize: Int64 = second.size
        if (secondSize > firstSize) {
            return SetSizeOrdering(second, first, secondSize, firstSize)
        } else {
            return SetSizeOrdering(first, second, firstSize, secondSize)
        }
    }
}

//TODO EquatableCollectionAsUnmodifiableUnionSet

private class SetSizeOrdering<T> where T <: Equatable<T> {
    let bigger: Set<T>
    let smaller: Set<T>
    let biggerSize: Int64
    let smallerSize: Int64

    init(bigger: Set<T>, smaller: Set<T>, biggerSize: Int64, smallerSize: Int64) {
        this.bigger = bigger
        this.smaller = smaller
        this.biggerSize = biggerSize
        this.smallerSize = smallerSize
    }
}

private class UnionIterator<T> <: Iterator<T> where T <: Equatable<T> {
    private let ordering: SetSizeOrdering<T>
    private var inBiggerSet: Bool
    private var unionIterator: Iterator<T>
    private var cur: Option<T>

    init(ordering: SetSizeOrdering<T>) {
        this.ordering = ordering
        this.inBiggerSet = true
        this.unionIterator = ordering.bigger.iterator()
        this.cur = None
        this.cur = prefetch()
    }

    public override func next(): ?T {
        let current = cur
        cur = prefetch()
        return current
    }

    private func prefetch(): ?T {
        while (true) {
            if (inBiggerSet) {
                match (unionIterator.next()) {
                    case Some(elem) => return Some(elem)
                    case None =>
                        inBiggerSet = false
                        unionIterator = ordering.smaller.iterator()
                }
            } else {
                match (unionIterator.next()) {
                    case Some(elem) =>
                        if (!ordering.bigger.contains(elem)) {
                            return Some(elem)
                        }
                    case None => return None
                }
            }
        }
        return None
    }
}
