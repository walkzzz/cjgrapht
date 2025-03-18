package cjgrapht.test.generate

import cjgrapht.generate.*
import cjgrapht.graph.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class GraphGeneratorTest {

    private static let SIZE: Int = 10
    
    // TODO: testEmptyGraphGenerator, testLinearGraphGenerator, testRingGraphGenerator, 

    @TestCase
    public func testCompleteGraphGenerator() {
        let completeGraph: Graph<Int, DefaultEdge<String>> = SimpleGraph<Int, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(), SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false
        )

        let completeGenerator: CompleteGraphGenerator<Int, DefaultEdge<String>> =
            CompleteGraphGenerator<Int, DefaultEdge<String>>(SIZE)

        completeGenerator.generateGraph(completeGraph)

        @Expect(45, completeGraph.edgeSet().size)

    }
    
    @TestCase
    public func testCompleteGraphGeneratorWithDirectedGraph() {
        let completeGraph: Graph<Int, DefaultEdge<String>> = SimpleDirectedGraph<Int, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(), SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false
        )

        let completeGenerator: CompleteGraphGenerator<Int, DefaultEdge<String>> =
            CompleteGraphGenerator<Int, DefaultEdge<String>>(SIZE)

        completeGenerator.generateGraph(completeGraph)

        @Expect(90, completeGraph.edgeSet().size)

    }

    @TestCase
    public func testCompleteGraphGeneratorWithPreexistingVertices() {
        let completeGraph: Graph<Int, DefaultEdge<String>> = SimpleGraph<Int, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(), SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false
        )
        for (_ in 0..10) {
            completeGraph.addVertex()
        }

        let completeGenerator: CompleteGraphGenerator<Int, DefaultEdge<String>> =
            CompleteGraphGenerator<Int, DefaultEdge<String>>()

        completeGenerator.generateGraph(completeGraph)

        @Expect(45, completeGraph.edgeSet().size)

    }

    // TODO: testScaleFreeGraphGenerator, testCompleteBipartiteGraphGenerator, testCompleteBipartiteGraphGeneratorWithPreexistingVertices
    // TODO: testHyperCubeGraphGenerator, testStarGraphGenerator, testGridGraphGenerator, validateGridGraphGenerator

}