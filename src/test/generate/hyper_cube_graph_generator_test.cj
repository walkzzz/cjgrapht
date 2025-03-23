package cjgrapht.test.generate

import cjgrapht.generate.*
import cjgrapht.graph.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class HyperCubeGraphGeneratorTest{
    @TestCase
    public func testHyperCubeGraphGenerator(): Unit{
        let hyperCubeGraph : Graph<Int, DefaultEdge<String>> = SimpleGraph<Int, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(), SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false
        )

        let hyperCubeGenerator : HyperCubeGraphGenerator<Int, DefaultEdge<String>> = 
        HyperCubeGraphGenerator<Int, DefaultEdge<String>>(4)

        hyperCubeGenerator.generateGraph(hyperCubeGraph)

        // Hypercube of 4 dimensions should have 2^4=16 vertices and
        // 4*2^(4-1)=32 total edges
        @Expect(16, hyperCubeGraph.vertexSet().size)
        @Expect(32, hyperCubeGraph.edgeSet().size)
    }
    
}