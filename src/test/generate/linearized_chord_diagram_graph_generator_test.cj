package cjgrapht.test.generate

import cjgrapht.graph.*
import cjgrapht.generate.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class LinearizedChordDiagramGraphGeneratorTest {
    @TestCase
    public func testBadParameters() {
        let _ = @ExpectThrows[IllegalArgumentException](LinearizedChordDiagramGraphGenerator<Int, DefaultEdge<String>>(0, 10))
        let _ = @ExpectThrows[IllegalArgumentException](LinearizedChordDiagramGraphGenerator<Int, DefaultEdge<String>>(-1, 10))
        let _ = @ExpectThrows[IllegalArgumentException](LinearizedChordDiagramGraphGenerator<Int, DefaultEdge<String>>(5, 0))
        let _ = @ExpectThrows[IllegalArgumentException](LinearizedChordDiagramGraphGenerator<Int, DefaultEdge<String>>(5, -1))
    }

    @TestCase
    public func testMultiGraph() {
        let seed: UInt64 = 5

        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = LinearizedChordDiagramGraphGenerator<Int, DefaultEdge<String>>(
            10, 2, seed)
        let g: Graph<Int, DefaultEdge<String>> = Multigraph(SupplierUtil<String>.createIntegerSupplier(1),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)

        let _ = @ExpectThrows[IllegalArgumentException](gen.generateGraph(g))
    }

    @TestCase
    public func testSimpleGraph() {
        let seed: UInt64 = 5

        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = LinearizedChordDiagramGraphGenerator<Int, DefaultEdge<String>>(
            10, 2, seed)
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph(SupplierUtil<String>.createIntegerSupplier(1),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)

        let _ = @ExpectThrows[IllegalArgumentException](gen.generateGraph(g))
    }

    @TestCase
    public func testDirectedMultiGraph() {
        let seed: UInt64 = 5

        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = LinearizedChordDiagramGraphGenerator<Int, DefaultEdge<String>>(
            10, 2, seed)
        let g: Graph<Int, DefaultEdge<String>> = DirectedMultigraph(SupplierUtil<String>.createIntegerSupplier(1),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)

        let _ = @ExpectThrows[IllegalArgumentException](gen.generateGraph(g))
    }

    @TestCase
    public func testDirectedSimpleGraph() {
        let seed: UInt64 = 5

        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = LinearizedChordDiagramGraphGenerator<Int, DefaultEdge<String>>(
            10, 2, seed)
        let g: Graph<Int, DefaultEdge<String>> = SimpleDirectedGraph(SupplierUtil<String>.createIntegerSupplier(1),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)

        let _ = @ExpectThrows[IllegalArgumentException](gen.generateGraph(g))
    }

    @TestCase
    public func testUndirected() {
        let seed: UInt64 = 5

        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = LinearizedChordDiagramGraphGenerator<Int, DefaultEdge<String>>(
            20, 1, seed)
        let g: Graph<Int, DefaultEdge<String>> = Pseudograph(SupplierUtil<String>.createIntegerSupplier(1),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(20, g.vertexSet().size)
    }

    @TestCase
    public func testUndirectedTwoEdges() {
        let seed: UInt64 = 5

        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = LinearizedChordDiagramGraphGenerator<Int, DefaultEdge<String>>(
            20, 2, seed)
        let g: Graph<Int, DefaultEdge<String>> = Pseudograph(SupplierUtil<String>.createIntegerSupplier(1),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(20, g.vertexSet().size)
    }

    @TestCase
    public func testDirected() {
        let seed: UInt64 = 5

        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = LinearizedChordDiagramGraphGenerator<Int, DefaultEdge<String>>(
            20, 1, seed)
        let g: Graph<Int, DefaultEdge<String>> = DirectedPseudograph(SupplierUtil<String>.createIntegerSupplier(1),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(20, g.vertexSet().size)
    }
}
