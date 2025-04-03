package cjgrapht.test.graph

import cjgrapht.util.*
import cjgrapht.graph.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*
import std.random.*

@Test
public class VertexToIntegerMappingTest {
    @TestCase
    public func testEmptySet(): Unit {
        let mapping: VertexToIntegerMapping<Int64> = VertexToIntegerMapping<Int64>(ArrayList<Int64>())

        @Expect(true,mapping.getIndexList().isEmpty())
        @Expect(true,mapping.getVertexMap().isEmpty())
    }

    @TestCase
    public func testNotUniqueElements(): Unit {
        @AssertThrows(VertexToIntegerMapping<Int64>(ArrayList<Int64>([1, 2, 1])))
    }

    @TestCase
    public func testRandomInstances(): Unit {
        let random: Random = Random(0x88)
        let numTests: Int64 = 1024
        let supplier: () -> String = SupplierUtil<String>.createStringSupplier(random.nextInt64(100))

        for (test in 0..numTests) {
            var n: Int64 = 10 + random.nextInt64(1024)
            var vertices = HashSet<String>()

            for (_ in 0..n) {
                vertices.put(supplier())
            }
            let mapping: VertexToIntegerMapping<String> = VertexToIntegerMapping(vertices)

            let vertexMap: Map<String, Int64> = mapping.getVertexMap()
            let indexList: ArrayList<String> = mapping.getIndexList()

            @Expect(n, vertexMap.size)
            @Expect(n, indexList.size)

            var i: Int64 = 0
            while (i < indexList.size) {
                @Expect(i, vertexMap[indexList[i]])
                i++
            }

            for ((k, v) in vertexMap) {
                @Expect(indexList[v], k)
            }
        }
    }
}
