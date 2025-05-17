package cjgrapht.test.util

import cjgrapht.util.*
import std.collection.*
import std.math.*
import std.random.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class RadixSortTest {
    public static func isSorted(list: ArrayList<Int64>): Bool {
        if (list.size <= 1) {
            return true
        }
        for (i in 0..=list.size - 2) {
            if (list.get(i).getOrThrow() > list.get(i + 1).getOrThrow()) {
                return false
            }
        }
        return true
    }
   @TestCase
    public func testEmptyArray(): Unit {
        let list: ArrayList<Int64> = ArrayList<Int64>()
        RadixSort.sort(list)
        @Expect(0, list.size)
    }
    @TestCase
    public func testSmallArray(): Unit {
        let list: ArrayList<Int64> = ArrayList<Int64>(3, 1, 10, 2, 5, 3)
        RadixSort.sort(list)
        @Expect(true, isSorted(list))
    }
    @TestCase
    public func testRandomHugeArray(): Unit {
        let random: Random = Random()
        let list: ArrayList<Int64> = ArrayList<Int64>(1_000_000, {index: Int64 => random.nextInt64(Int64.Max)})
        RadixSort.sort(list)
        @Expect(true, isSorted(list))
    }
    @TestCase
    public func testRandomArrays(): Unit {
        testRandomArrays(Random(0x88))
    }
    @TestCase
    public func testRandomArraysWithNoFixedSeed(): Unit {
        testRandomArrays(Random())
    }

    private func testRandomArrays(random: Random): Unit {
        let numTests = 500_000
        for (i in 0..numTests) {
            let n = random.nextInt64(100)
            let list: ArrayList<Int64> = ArrayList<Int64>(n, {index: Int64 => random.nextInt64(Int64.Max)})
            RadixSort.sort(list)
            @Expect(true, isSorted(list))
        }
    }
}
