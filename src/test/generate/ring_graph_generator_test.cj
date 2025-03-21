package cjgrapht.test.generate

import cjgrapht.generate.*
import cjgrapht.graph.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class RingGraphGeneratorTest {
    private static let SIZE: Int = 10

    @TestCase
    public func testRingGraphGenerator(): Unit {
        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = RingGraphGenerator<Int, DefaultEdge<String>>(SIZE)
        let g: Graph<Int, DefaultEdge<String>> = DefaultDirectedGraph<Int, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(), SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        let resultMap: Map<String, Int> = HashMap<String, Int>()
        gen.generateGraph(g, resultMap)

        @Expect(SIZE, g.vertexSet().size)
        @Expect(SIZE, g.edgeSet().size)

        let startVertex = g.vertexSet().iterator().next()
        @Expect(1, g.outDegreeOf(startVertex.getOrThrow()))

        var nextVertex = startVertex.getOrThrow()
        let seen: Set<Int> = HashSet<Int>()

        for (_ in 0..SIZE) {
            let nextEdge = g.outgoingEdgesOf(nextVertex).iterator().next()
            nextVertex = g.getEdgeTarget(nextEdge.getOrThrow())
            @Expect(1, g.inDegreeOf(nextVertex))
            @Expect(1, g.outDegreeOf(nextVertex))
            @Expect(false, seen.contains(nextVertex))
            seen.put(nextVertex)
        }

        @Expect(true, nextVertex == startVertex.getOrThrow())
        @Expect(true, resultMap.isEmpty())
    }
}
