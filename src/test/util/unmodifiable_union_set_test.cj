package cjgrapht.test.util

import cjgrapht.util.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class UnmodifiableUnionSetTest {
    @TestCase
    public func test1(): Unit {
        let union: UnmodifiableUnionSet<Int64> = UnmodifiableUnionSet<Int64>.from(HashSet<Int64>([1, 2, 3, 4, 5]),
            HashSet<Int64>([1, 2, 3, 4, 5]))
        @Expect(5, union.size)
        for (i in 1..5) {
            @Expect(union.contains(i))
        }
        for (i in 6..15) {
            @Expect(!union.contains(i))
        }
    }

    @TestCase
    public func test2(): Unit {
        let union: UnmodifiableUnionSet<Int64> = UnmodifiableUnionSet<Int64>.from(HashSet<Int64>([1, 2, 3, 4, 5]),
            HashSet<Int64>(6, 7, 8, 9, 10, 11, 12, 13, 14, 15))
        @Expect(15, union.size)
        for (i in 1..15) {
            @Expect(union.contains(i))
        }
        for (i in 16..20) {
            @Expect(!union.contains(i))
        }
    }

    @TestCase
    public func test3(): Unit {
        let union: UnmodifiableUnionSet<Int64> = UnmodifiableUnionSet<Int64>.from(HashSet<Int64>(1, 2, 3, 4, 5),
            HashSet<Int64>(3, 4, 5, 6, 7, 8, 9, 10, 20))
        @Expect(11, union.size)
        for (i in 1..10) {
            @Expect(union.contains(i))
        }
        for (i in 11..19) {
            @Expect(!union.contains(i))
        }
        @Expect(union.contains(20))
    }

    @TestCase
    public func test4(): Unit {
        let union: UnmodifiableUnionSet<Int64> = UnmodifiableUnionSet<Int64>.from(HashSet<Int64>(),
            HashSet<Int64>(1, 2, 3, 4, 5))
        @Expect(5, union.size)
        for (i in 1..5) {
            @Expect(union.contains(i))
        }
        @Expect(!union.contains(6))
    }

    @TestCase
    public func test5(): Unit {
        let union: UnmodifiableUnionSet<Int64> = UnmodifiableUnionSet<Int64>.from(HashSet<Int64>(), HashSet<Int64>())
        @Expect(0, union.size)
        for (i in 1..5) {
            @Expect(!union.contains(i))
        }
    }

    @TestCase
    public func testIteratorDisjoint(): Unit {
        let union: UnmodifiableUnionSet<Int64> = UnmodifiableUnionSet<Int64>.from(HashSet<Int64>(1, 2, 3, 4, 5),
            HashSet<Int64>(6, 7, 8, 9, 10, 11, 12, 13, 14, 15))
        @Expect(15, union.size)

        let collectedElementsAsList: ArrayList<Int64> = ArrayList<Int64>()
        for (e in union) {
            collectedElementsAsList.append(e)
        }
        @Expect(15, collectedElementsAsList.size)

        let collectedElementsAsSet: HashSet<Int64> = HashSet<Int64>()
        for (e in union) {
            collectedElementsAsSet.put(e)
        }
        @Expect(15, collectedElementsAsSet.size)

        for (i in 1..15) {
            @Expect(collectedElementsAsList.contains(i))
        }
        for (i in 1..15) {
            @Expect(collectedElementsAsSet.contains(i))
        }
    }

    @TestCase
    public func testIteratorCommonElements(): Unit {
        let union: UnmodifiableUnionSet<Int64> = UnmodifiableUnionSet<Int64>.from(HashSet<Int64>(1, 2, 3, 4, 5),
            HashSet<Int64>(3, 4, 5, 6, 7, 8, 9, 10))
        @Expect(10, union.size)

        let collectedElementsAsList: ArrayList<Int64> = ArrayList<Int64>()
        for (e in union) {
            collectedElementsAsList.append(e)
        }
        @Expect(10, collectedElementsAsList.size)

        let collectedElementsAsSet: HashSet<Int64> = HashSet<Int64>()
        for (e in union) {
            collectedElementsAsSet.put(e)
        }
        @Expect(10, collectedElementsAsSet.size)

        for (i in 1..10) {
            @Expect(collectedElementsAsList.contains(i))
        }
        for (i in 1..10) {
            @Expect(collectedElementsAsSet.contains(i))
        }
    }

    @TestCase
    public func testOptimizations(): Unit {
        let smallerHash: HashSet<Int64> = HashSet<Int64>(1, 2, 3, 4, 5)
        let smaller1: ProfilingSet<Int64> = ProfilingSet<Int64>(smallerHash)
        let smaller: ProfilingSet<Int64> = ProfilingSet<Int64>(smallerHash)
        let biggerHash: HashSet<Int64> = HashSet<Int64>(3, 4, 5, 6, 7, 8, 9, 10)
        let bigger: ProfilingSet<Int64> = ProfilingSet<Int64>(biggerHash)

        let union: UnmodifiableUnionSet<Int64> = UnmodifiableUnionSet<Int64>.from(smaller, bigger)
        verifyOptimizations(smaller, bigger, union)

        let swapped: UnmodifiableUnionSet<Int64> = UnmodifiableUnionSet<Int64>.from(bigger, smaller)
        verifyOptimizations(smaller, bigger, swapped)

        let shrunk: ProfilingSet<Int64> = bigger
        let grown: ProfilingSet<Int64> = smaller
        shrunk.setDelegate(smallerHash)
        grown.setDelegate(biggerHash)
        verifyOptimizations(shrunk, grown, union)
        verifyOptimizations(shrunk, grown, swapped)
    }

    private func verifyOptimizations(smaller: ProfilingSet<Int64>, bigger: ProfilingSet<Int64>,
        union: UnmodifiableUnionSet<Int64>): Unit {
        verifyNoCalls(smaller, bigger)

        @Expect(union.contains(3))
        @Expect(!union.contains(11))
        verifyNoCalls(smaller, bigger)

        verifySizeOptimizations(smaller, bigger, union)
        verifySizeOptimizations(smaller, bigger, union)

        verifyIterationOptimizations(smaller, bigger, union)
        verifyIterationOptimizations(smaller, bigger, union)

        smaller.clearCallCounts()
        bigger.clearCallCounts()
    }

    private func verifyNoCalls(smaller: ProfilingSet<Int64>, bigger: ProfilingSet<Int64>): Unit {
        @Expect(0, smaller.getSizeCallCount())
        @Expect(0, bigger.getSizeCallCount())
        @Expect(0, smaller.getIteratorCallCount())
        @Expect(0, bigger.getIteratorCallCount())
    }

    private func verifySizeOptimizations(smaller: ProfilingSet<Int64>, bigger: ProfilingSet<Int64>,
        union: UnmodifiableUnionSet<Int64>): Unit {
        smaller.clearCallCounts()
        bigger.clearCallCounts()

        @Expect(10, union.size)
        @Expect(1, smaller.getSizeCallCount())
        @Expect(1, bigger.getSizeCallCount())
        @Expect(1, smaller.getIteratorCallCount())
        @Expect(0, bigger.getIteratorCallCount())
        @Expect(5, smaller.getIteratorNextCallCount())
        @Expect(0, bigger.getIteratorNextCallCount())
    }

    private func verifyIterationOptimizations(smaller: ProfilingSet<Int64>, bigger: ProfilingSet<Int64>,
        union: UnmodifiableUnionSet<Int64>): Unit {
        smaller.clearCallCounts()
        bigger.clearCallCounts()

        var count: Int64 = 0
        for (_ in union) {
            count++
        }
        
        @Expect(10, count)
        @Expect(1, smaller.getSizeCallCount())
        @Expect(1, bigger.getSizeCallCount())
        @Expect(1, smaller.getIteratorCallCount())
        @Expect(1, bigger.getIteratorCallCount())
        @Expect(5, smaller.getIteratorNextCallCount())
        @Expect(8, bigger.getIteratorNextCallCount())
    }
}

public class ProfilingSet<E> <: Set<E> where E <: Equatable<E> & Hashable {  //TODO 用其他方式实现
    private var delegate: HashSet<E> = HashSet<E>()

    private var iteratorCalls: Int64 = 0
    private var sizeCalls: Int64 = 0
    public var iteratorNextCalls: Int64 = 0

    public prop size: Int64 {
        get() {
            sizeCalls++
            delegate.size
        }
    }

    public init(delegate: HashSet<E>) {
        setDelegate(delegate)
    }

    func setDelegate(delegate: HashSet<E>): Unit {
        this.delegate = delegate
    }

    public func contains(e: E): Bool {
        return delegate.contains(e)
    }

    public func iterator(): Iterator<E> {
        iteratorCalls++
        return ProfilingIterator<E>(delegate.iterator(), this)
    }

    public func getSizeCallCount(): Int64 {
        return sizeCalls
    }

    public func getIteratorCallCount(): Int64 {
        return iteratorCalls
    }

    public func getIteratorNextCallCount(): Int64 {
        return iteratorNextCalls
    }

    public func clearCallCounts(): Unit {
        sizeCalls = 0
        iteratorCalls = 0
        iteratorNextCalls = 0
    }

    public func clear() {
        throw UnsupportedException("This operation is currently unsuppored")
    }

    public func put(_: E): Bool {
        throw UnsupportedException("This operation is currently unsuppored")
    }

    public func putAll(_: Collection<E>) {
        throw UnsupportedException("This operation is currently unsuppored")
    }

    public func remove(_: E) {
        throw UnsupportedException("This operation is currently unsuppored")
    }

    public func removeAll(_: Collection<E>) {
        throw UnsupportedException("This operation is currently unsuppored")
    }

    public func removeIf(_: (E) -> Bool) {
        throw UnsupportedException("This operation is currently unsuppored")
    }

    public func retainAll(_: Set<E>) {
        throw UnsupportedException("This operation is currently unsuppored")
    }

    public func clone(): Set<E> {
        throw UnsupportedException("This operation is currently unsuppored")
    }

    public func subsetOf(_: Set<E>) {
        throw UnsupportedException("This operation is currently unsuppored")
    }

    public func isEmpty(): Bool {
        throw UnsupportedException("This operation is currently unsuppored")
    }

    public func containsAll(_: Collection<E>): Bool {
        throw UnsupportedException("This operation is currently unsuppored")
    }
}

public class ProfilingIterator<E> <: Iterator<E> where E <: Equatable<E> & Hashable {
    private let delegateIterator: Iterator<E>
    private let owner: ProfilingSet<E>

    ProfilingIterator(delegateIterator: Iterator<E>, owner: ProfilingSet<E>) {
        this.delegateIterator = delegateIterator
        this.owner = owner
    }

    public override func next(): ?E {
        let result = delegateIterator.next()
        if (result.isSome()) {
            owner.iteratorNextCalls++
        }
        return result
    }
}
