package cjgrapht.test.generate

import cjgrapht.*
import cjgrapht.generate.*
import cjgrapht.graph.*
import cjgrapht.util.*
import std.unittest.*
import std.unittest.testmacro.*
import std.random.*

@Test
public class BarabasiAlbertForestGeneratorTest {
    @TestCase
    public func testBadParameters() {
        let _ = @ExpectThrows[IllegalArgumentException]({
            BarabasiAlbertForestGenerator<Int, DefaultEdge<String>>(0, 10, 100)
        })

        let _ = @ExpectThrows[IllegalArgumentException]({
            BarabasiAlbertForestGenerator<Int, DefaultEdge<String>>(-1, 10, 100)
        })

        let _ = @ExpectThrows[IllegalArgumentException]({
            BarabasiAlbertForestGenerator<Int, DefaultEdge<String>>(10, 9, 100)
        })
    }

    @TestCase
    public func testUndirected() {
        let seed: UInt64 = 5

        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = BarabasiAlbertForestGenerator<Int, DefaultEdge<String>>(
            5, 20, seed)
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph(SupplierUtil<String>.createIntegerSupplier(1),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(20, g.vertexSet().size)
        // TODO:ConnectivityInspector
        //@Expect(5, ConnectivityInspector<Int, DefaultEdge<String>>(g).connectedSets().size)
    }

    @TestCase
    public func testNoAdditionalNodes() {
        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = BarabasiAlbertForestGenerator<Int, DefaultEdge<String>>(
            20, 20)
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph(SupplierUtil<String>.createIntegerSupplier(1),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(20, g.vertexSet().size)
        // TODO:ConnectivityInspector
        //@Expect(20, ConnectivityInspector<Int, DefaultEdge<String>>(g).connectedSets().size)
    }

    @TestCase
    public func testUndirectedWithOneInitialNode() {
        let seed: UInt64 = 7

        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = BarabasiAlbertForestGenerator<Int, DefaultEdge<String>>(
            1, 20, seed)
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph(SupplierUtil<String>.createIntegerSupplier(1),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(20, g.vertexSet().size)
        // TODO:ConnectivityInspector
        //@Expect(1, ConnectivityInspector<Int, DefaultEdge<String>>(g).connectedSets().size)
    }

    @TestCase
    public func testDirected() {
        @AssertThrows[IllegalArgumentException]({
            let seed: UInt64 = 5
            let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = BarabasiAlbertForestGenerator<Int, DefaultEdge<String>>(2, 10, seed)
            let g: Graph<Int, DefaultEdge<String>> = SimpleDirectedGraph(SupplierUtil<String>.createIntegerSupplier(1),
                SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
            gen.generateGraph(g)
            @Expect(10, g.vertexSet().size)
        })
    }

    @TestCase
    public func testDirectedWithOneInitialNode() {
        @AssertThrows[IllegalArgumentException]({
            let seed: UInt64 = 13
            let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = BarabasiAlbertForestGenerator<Int, DefaultEdge<String>>(2, 20, seed)
            let g: Graph<Int, DefaultEdge<String>> = SimpleDirectedGraph(SupplierUtil<String>.createIntegerSupplier(1),
                SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
            gen.generateGraph(g)
            @Expect(20, g.vertexSet().size)
        })
    }

    @TestCase
    public func testUndirectedWithGraphWhichAlreadyHasSomeVertices() {
        @AssertThrows[IllegalArgumentException]({
            let seed: UInt64 = 5
            let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = BarabasiAlbertForestGenerator<Int, DefaultEdge<String>>(3, 10, seed)
            let g: Graph<Int, DefaultEdge<String>> = SimpleGraph(SupplierUtil<String>.createIntegerSupplier(1),
                SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
            g.addVertex(1000)
            gen.generateGraph(g)
            @Expect(10, g.vertexSet().size)
        })
    }

    @TestCase
    public func testRandomTrees() {
        let random: Random = Random(0x88)
        let numTests: Int = 10_000

        for (test in 0..numTests) {
            let n: Int = 10 + random.nextInt64(100)
            let t: Int = 1 + random.nextInt64(n)

            let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = BarabasiAlbertForestGenerator<Int, DefaultEdge<String>>(
                t, n)
            let g: Graph<Int, DefaultEdge<String>> = SimpleGraph(SupplierUtil<String>.createIntegerSupplier(1),
                SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
            gen.generateGraph(g)

            @Expect(n, g.vertexSet().size)
            // TODO:ConnectivityInspector
            //@Expect(t, ConnectivityInspector<Int, DefaultEdge<String>>(g).connectedSets().size)
        }
    }
}
