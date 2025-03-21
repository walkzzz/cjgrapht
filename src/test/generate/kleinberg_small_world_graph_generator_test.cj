package cjgrapht.test.generate

import cjgrapht.*
import cjgrapht.graph.*
import cjgrapht.generate.*
import cjgrapht.util.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class KleinbergSmallWorldGraphGeneratorTest {
    @TestCase
    public func testBadParameters() {
        try {
            KleinbergSmallWorldGraphGenerator<Int, DefaultEdge<String>>(-1, 1, 1, 1)
            @Fail("Bad parameters")
        } catch (e: IllegalArgumentException) {
        }

        try {
            KleinbergSmallWorldGraphGenerator<Int, DefaultEdge<String>>(5, 0, 1, 1)
            @Fail("Bad parameters")
        } catch (e: IllegalArgumentException) {
        }

        try {
            KleinbergSmallWorldGraphGenerator<Int, DefaultEdge<String>>(5, 9, 1, 1)
            @Fail("Bad parameters")
        } catch (e: IllegalArgumentException) {
        }

        try {
            KleinbergSmallWorldGraphGenerator<Int, DefaultEdge<String>>(5, 1, -1, 1)
            @Fail("Bad parameters")
        } catch (e: IllegalArgumentException) {
        }

        try {
            KleinbergSmallWorldGraphGenerator<Int, DefaultEdge<String>>(5, 1, 1, -1)
            @Fail("Bad parameters")
        } catch (e: IllegalArgumentException) {
        }
    }

    @TestCase
    public func testUndirected() {
        let seed: UInt64 = 5

        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = KleinbergSmallWorldGraphGenerator<Int, DefaultEdge<String>>(
            5, 2, 3, 2, seed)
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph(SupplierUtil<String>.createIntegerSupplier(),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(25, g.vertexSet().size)
    }

    @TestCase
    public func testDirected() {
        let seed: UInt64 = 5

        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = KleinbergSmallWorldGraphGenerator<Int, DefaultEdge<String>>(
            5, 2, 3, 2, seed)
        let g: Graph<Int, DefaultEdge<String>> = SimpleDirectedGraph(SupplierUtil<String>.createIntegerSupplier(),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(25, g.vertexSet().size)
    }

    @TestCase
    public func testDirectedWithUniform() {
        const seed: UInt64 = 5

        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = KleinbergSmallWorldGraphGenerator<Int, DefaultEdge<String>>(
            5, 2, 3, 0, seed)
        let g: Graph<Int, DefaultEdge<String>> = SimpleDirectedGraph(SupplierUtil<String>.createIntegerSupplier(),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(25, g.vertexSet().size)
    }
}
