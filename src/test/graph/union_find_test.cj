package cjgrapht.test.graph

import cjgrapht.util.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class UnionFindTest {
    @TestCase
    public func testUnionFind(): Unit {
        let set: Set<String> = HashSet<String>()
        let strs: Array<String> = ["aaa", "bbb", "ccc", "ddd", "eee"]
        let sets: ArrayList<ArrayList<String>> = ArrayList<ArrayList<String>>()

        for (str in strs) {
            set.put(str)
            sets.append(ArrayList<String>())
            sets[sets.size - 1].append(str)
        }

        var uf: UnionFind<String> = UnionFind<String>(set)
        @Expect(5, uf.size())
        @Expect(5, uf.numberOfSets())
        testIdentical(strs, sets, uf)

        uf.union(strs[0], strs[1])
        @Expect(4, uf.numberOfSets())
        union(sets, strs[0], strs[1])
        testIdentical(strs, sets, uf)
        @Expect(true, uf.inSameSet("aaa", "bbb"))
        @Expect(false, uf.inSameSet("bbb", "ccc"))

        uf.union(strs[2], strs[3])
        @Expect(3, uf.numberOfSets())
        union(sets, strs[2], strs[3])
        testIdentical(strs, sets, uf)

        uf.union(strs[2], strs[4])
        @Expect(2, uf.numberOfSets())
        union(sets, strs[2], strs[4])
        testIdentical(strs, sets, uf)

        uf.union(strs[2], strs[4])
        @Expect(2, uf.numberOfSets())
        union(sets, strs[2], strs[4])
        testIdentical(strs, sets, uf)

        uf.union(strs[0], strs[4])
        @Expect(1, uf.numberOfSets())
        union(sets, strs[0], strs[4])
        testIdentical(strs, sets, uf)

        uf.addElement("fff")
        @Expect(2, uf.numberOfSets())
        @Expect(6, uf.size())
        uf.reset()
        @Expect(6, uf.numberOfSets())
    }

    private func union(sets: ArrayList<ArrayList<String>>, a: String, b: String): Unit {
        let toAdd: ArrayList<String> = ArrayList<String>()
        var i: Int64 = 0
        while (i < sets.size) {
            if (sets[i].contains(a)) {
                toAdd.appendAll(sets[i])
                sets.remove(i)
                break;
            }
            i++
        }
        i = 0
        while (i < sets.size) {
            if (sets[i].contains(b)) {
                toAdd.appendAll(sets[i])
                sets.remove(i)
                break
            }
            i++
        }
        sets.append(toAdd)
    }

    private func same(sets: ArrayList<ArrayList<String>>, a: String, b: String): Bool {
        for (set in sets) {
            if (set.contains(a) && set.contains(b)) {
                return true
            }
        }
        return false
    }

    private func testIdentical(universe: Array<String>, sets: ArrayList<ArrayList<String>>, uf: UnionFind<String>): Unit {
        for (a in universe) {
            for (b in universe) {
                var same1: Bool = false
                if (uf.find(a) == uf.find(b)) {
                    same1 = true
                }
                let same2: Bool = same(sets, a, b)
                @Expect(same1, same2)
            }
        }
    }
}
