package cjgrapht.test.generate

import cjgrapht.generate.*
import cjgrapht.graph.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class LinearGraphGeneratorTest {
    private static let SIZE: Int = 10

    @TestCase
    public func testLinearGraphGenerator(): Unit {
        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = LinearGraphGenerator<Int, DefaultEdge<String>>(SIZE)
        let g: Graph<Int, DefaultEdge<String>> = DefaultDirectedGraph<Int, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(), SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        let resultMap: Map<String, Int> = HashMap<String, Int>()
        gen.generateGraph(g, resultMap)

        @Expect(SIZE, g.vertexSet().size)
        @Expect(SIZE - 1, g.edgeSet().size)

        let startVertex = resultMap[LinearGraphGenerator<Int, DefaultEdge<String>>.START_VERTEX]
        let endVertex = resultMap[LinearGraphGenerator<Int, DefaultEdge<String>>.END_VERTEX]

        for (vertex in g.vertexSet()) {
            if (vertex == startVertex) {
                @Expect(0, g.inDegreeOf(vertex))
                @Expect(1, g.outDegreeOf(vertex))
            } else if (vertex == endVertex) {
                @Expect(1, g.inDegreeOf(vertex))
                @Expect(0, g.outDegreeOf(vertex))
            } else {
                @Expect(1, g.inDegreeOf(vertex))
                @Expect(1, g.outDegreeOf(vertex))
            }
        }
    }
}
