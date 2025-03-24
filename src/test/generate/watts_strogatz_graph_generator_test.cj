package cjgrapht.test.generate

import cjgrapht.graph.*
import cjgrapht.generate.*
import std.random.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class WattsStrogatzGraphGeneratorTest {
    @TestCase
    public func testLessThan3Nodes() {
        let _ = @ExpectThrows[IllegalArgumentException](WattsStrogatzGraphGenerator<Int, DefaultEdge<String>>(2, 1, 0.5))
    }

    @TestCase
    public func testBadParameters() {
        let _ = @ExpectThrows[IllegalArgumentException](WattsStrogatzGraphGenerator<Int, DefaultEdge<String>>(-1, 2, 0.5))
        let _ = @ExpectThrows[IllegalArgumentException](WattsStrogatzGraphGenerator<Int, DefaultEdge<String>>(10, 9, 0.5))
        let _ = @ExpectThrows[IllegalArgumentException](WattsStrogatzGraphGenerator<Int, DefaultEdge<String>>(10, 9, 0.5))
        let _ = @ExpectThrows[IllegalArgumentException](WattsStrogatzGraphGenerator<Int, DefaultEdge<String>>(11, 11, 0.5))
        let _ = @ExpectThrows[IllegalArgumentException](WattsStrogatzGraphGenerator<Int, DefaultEdge<String>>(10, 2, -1.0))
        let _ = @ExpectThrows[IllegalArgumentException](WattsStrogatzGraphGenerator<Int, DefaultEdge<String>>(10, 2, 2.0))
    }

    @TestCase
    public func test4RegularNoRewiring() {
        let seed: UInt64 = 5

        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = WattsStrogatzGraphGenerator<Int, DefaultEdge<String>>(
            6, 4, 0.0, seed)
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph(SupplierUtil<String>.createIntegerSupplier(),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(6, g.vertexSet().size)
        @Expect(12, g.edgeSet().size)
    }

    @TestCase
    public func test4RegularSomeRewiring() {
        let seed: UInt64 = 5

        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = WattsStrogatzGraphGenerator<Int, DefaultEdge<String>>(
            6, 4, 0.5, seed)
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph(SupplierUtil<String>.createIntegerSupplier(),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(6, g.vertexSet().size)
        @Expect(12, g.edgeSet().size)
    }

    @TestCase
    public func test4RegularMoreRewiring() {
        let seed: UInt64 = 5

        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = WattsStrogatzGraphGenerator<Int, DefaultEdge<String>>(
            6, 4, 0.8, seed)
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph(SupplierUtil<String>.createIntegerSupplier(),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(6, g.vertexSet().size)
        @Expect(12, g.edgeSet().size)
    }

    @TestCase
    public func test4RegularAddShortcutInsteadOfRewiring() {
        let seed: UInt64 = 5

        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = WattsStrogatzGraphGenerator<Int, DefaultEdge<String>>(
            6, 4, 0.5, true, Random(seed))
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph(SupplierUtil<String>.createIntegerSupplier(),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(6, g.vertexSet().size)
    }

    @TestCase
    public func test6RegularNoRewiring() {
        let seed: UInt64 = 5

        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = WattsStrogatzGraphGenerator<Int, DefaultEdge<String>>(
            12, 6, 0.0, seed)
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph(SupplierUtil<String>.createIntegerSupplier(),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(12, g.vertexSet().size)
        @Expect(36, g.edgeSet().size)
    }

    @TestCase
    public func test6RegularSomeRewiring() {
        let seed: UInt64 = 5

        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = WattsStrogatzGraphGenerator<Int, DefaultEdge<String>>(
            12, 6, 0.7, seed)
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph(SupplierUtil<String>.createIntegerSupplier(),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(12, g.vertexSet().size)
        @Expect(36, g.edgeSet().size)
    }

    @TestCase
    public func test4RegularNoRewiringDirected() {
        let seed: UInt64 = 5

        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = WattsStrogatzGraphGenerator<Int, DefaultEdge<String>>(
            6, 4, 0.0, seed)
        let g: Graph<Int, DefaultEdge<String>> = SimpleDirectedGraph(SupplierUtil<String>.createIntegerSupplier(),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(6, g.vertexSet().size)
        @Expect(12, g.edgeSet().size)
    }

    @TestCase
    public func testNonIntegerVertices() {
        let seed: UInt64 = 5

        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = WattsStrogatzGraphGenerator<Int, DefaultEdge<String>>(
            10, 2, 0.1, seed)
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph(SupplierUtil<String>.createIntegerSupplier(1),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(10, g.vertexSet().size)
        @Expect(10, g.edgeSet().size)
    }
}
