package cjgrapht.test.generate

import cjgrapht.*
import cjgrapht.generate.*
import cjgrapht.graph.*
import cjgrapht.util.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class BarabasiAlbertGraphGeneratorTest {
    @TestCase
    public func testBadParameters() {
        let _ = @ExpectThrows[IllegalArgumentException]({
            BarabasiAlbertGraphGenerator<Int, DefaultEdge<String>>(0,10,100)
        })

        let _ = @ExpectThrows[IllegalArgumentException]({
            BarabasiAlbertGraphGenerator<Int, DefaultEdge<String>>(2,10,100)
        })

        let _ = @ExpectThrows[IllegalArgumentException]({
            BarabasiAlbertGraphGenerator<Int, DefaultEdge<String>>(2,3,100)
        })

        let _ = @ExpectThrows[IllegalArgumentException]({
            BarabasiAlbertGraphGenerator<Int, DefaultEdge<String>>(3,2,2)
        })
    }

    @TestCase
    public func testUndirected() {
        let seed: UInt64 = 5

        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = BarabasiAlbertGraphGenerator<Int, DefaultEdge<String>>(
            3, 2, 10, seed)
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph(SupplierUtil<String>.createIntegerSupplier(1),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(10, g.vertexSet().size)
    }

    @TestCase
    public func testUndirectedWithOneInitialNode() {
        let seed: UInt64 = 7

        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = BarabasiAlbertGraphGenerator<Int, DefaultEdge<String>>(
            1, 1, 20, seed)
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph(SupplierUtil<String>.createIntegerSupplier(1),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(20, g.vertexSet().size)
    }

    @TestCase
    public func testDirected() {
        let seed: UInt64 = 5

        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = BarabasiAlbertGraphGenerator<Int, DefaultEdge<String>>(
            3, 2, 10, seed)
        let g: Graph<Int, DefaultEdge<String>> = SimpleDirectedGraph(SupplierUtil<String>.createIntegerSupplier(1),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(10, g.vertexSet().size)
    }

    @TestCase
    public func testDirectedWithOneInitialNode() {
        let seed: UInt64 = 13

        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = BarabasiAlbertGraphGenerator<Int, DefaultEdge<String>>(
            1, 1, 20, seed)
        let g: Graph<Int, DefaultEdge<String>> = SimpleDirectedGraph(SupplierUtil<String>.createIntegerSupplier(1),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(20, g.vertexSet().size)
    }

    @TestCase
    public func testUndirectedWithGraphWhichAlreadyHasSomeVertices() {
        let seed: UInt64 = 5

        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = BarabasiAlbertGraphGenerator<Int, DefaultEdge<String>>(
            3, 2, 10, seed)
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph(SupplierUtil<String>.createIntegerSupplier(1),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        g.addVertex(1000)
        gen.generateGraph(g)

        @Expect(11, g.vertexSet().size)
    }
}
