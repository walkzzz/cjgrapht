package cjgrapht.test.generate

import cjgrapht.generate.*
import cjgrapht.graph.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class StarGraphGeneratorTest {
    @TestCase
    public func testSingleNode(): Unit {
        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = StarGraphGenerator<Int, DefaultEdge<String>>(1)
        let g: Graph<Int, DefaultEdge<String>> = Pseudograph<Int, DefaultEdge<String>>(SupplierUtil<String>.createIntegerSupplier(1),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(1, g.vertexSet().size)
        @Expect(0, g.edgeSet().size)
    }

    @TestCase
    public func testStarGraphWithFiveNodes(): Unit {
        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = StarGraphGenerator<Int, DefaultEdge<String>>(5)
        let g: Graph<Int, DefaultEdge<String>> = Pseudograph<Int, DefaultEdge<String>>(SupplierUtil<String>.createIntegerSupplier(1),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(5, g.vertexSet().size)
        @Expect(4, g.edgeSet().size)
        
        @Expect(g.containsEdge(1, 2))
        @Expect(g.containsEdge(1, 3))
        @Expect(g.containsEdge(1, 4))
        @Expect(g.containsEdge(1, 5))
    }

    @TestCase
    public func testStarGraphWithTenNodes(): Unit {
        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = StarGraphGenerator<Int, DefaultEdge<String>>(10)
        let g: Graph<Int, DefaultEdge<String>> = Pseudograph<Int, DefaultEdge<String>>(SupplierUtil<String>.createIntegerSupplier(1),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(10, g.vertexSet().size)
        @Expect(9, g.edgeSet().size)
        
        for (i in 2..10) {
            @Expect(g.containsEdge(1, i))
        }
    }
}
