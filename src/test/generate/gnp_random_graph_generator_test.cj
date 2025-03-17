package cjgrapht.test.generate

import std.unittest.*
import std.unittest.testmacro.*
import cjgrapht.generate.*
import cjgrapht.graph.*

@Test
public class GnpRandomGraphGeneratorTest {
    private static let SEED: UInt64 = 5

    @TestCase
    public func testZeroNodes(): Unit {
        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = GnpRandomGraphGenerator<Int, DefaultEdge<String>>(0, 1.0)
        let g: Graph<Int, DefaultEdge<String>> = DirectedPseudograph<Int, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(), SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)
        @Expect(0, g.vertexSet().size)
        @Expect(0, g.edgeSet().size)
    }

    @TestCase
    public func testBadParameters(): Unit {
        try {
            GnpRandomGraphGenerator<Int, DefaultEdge<String>>(-10, 0.0)
            @Fail("Bad parameter")
        } catch (e: IllegalArgumentException) {
        }

        try {
            GnpRandomGraphGenerator<Int, DefaultEdge<String>>(10, -1.0)
            @Fail("Bad parameter")
        } catch (e: IllegalArgumentException) {
        }

        try {
            GnpRandomGraphGenerator<Int, DefaultEdge<String>>(10, 2.0)
            @Fail("Bad parameter")
        } catch (e: IllegalArgumentException) {
        }
    }

    @TestCase
    public func testDirectedGraphGnp1(): Unit {
        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = GnpRandomGraphGenerator<Int, DefaultEdge<String>>(6, 0.5,
            SEED)

        let g: Graph<Int, DefaultEdge<String>> = DirectedPseudograph<Int, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(1), SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(6, g.vertexSet().size)

        @Expect(g.containsEdge(1, 2))
        @Expect(g.containsEdge(1, 3))
        @Expect(g.containsEdge(3, 1))
        @Expect(g.containsEdge(1, 4))
        @Expect(g.containsEdge(4, 1))
        @Expect(g.containsEdge(1, 6))
        @Expect(g.containsEdge(2, 3))
        @Expect(g.containsEdge(4, 2))
        @Expect(g.containsEdge(2, 5))
        @Expect(g.containsEdge(5, 2))
        @Expect(g.containsEdge(6, 2))
        @Expect(g.containsEdge(3, 4))
        @Expect(g.containsEdge(4, 3))
        @Expect(g.containsEdge(3, 5))
        @Expect(g.containsEdge(3, 6))
        @Expect(g.containsEdge(4, 5))
        @Expect(g.containsEdge(6, 5))

        @Expect(17, g.edgeSet().size)
    }

    @TestCase
    public func testDirectedGraphGnp2(): Unit {
        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = GnpRandomGraphGenerator<Int, DefaultEdge<String>>(6, 1.0,
            SEED)

        let g: Graph<Int, DefaultEdge<String>> = DirectedPseudograph<Int, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(1), SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(6, g.vertexSet().size)
        @Expect(30, g.edgeSet().size)
    }

    @TestCase
    public func testDirectedGraphGnp3(): Unit {
        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = GnpRandomGraphGenerator<Int, DefaultEdge<String>>(6, 0.1,
            SEED)

        let g: Graph<Int, DefaultEdge<String>> = DirectedPseudograph<Int, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(1), SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(6, g.vertexSet().size)
        @Expect(g.containsEdge(1, 4))
        @Expect(g.containsEdge(1, 6))

        @Expect(2, g.edgeSet().size)
    }

    @TestCase
    public func testDirectedGraphGnp4WithLoops(): Unit {
        let allowLoops: Bool = true

        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = GnpRandomGraphGenerator<Int, DefaultEdge<String>>(6, 0.2,
            SEED, allowLoops)

        let g: Graph<Int, DefaultEdge<String>> = DirectedPseudograph<Int, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(1), SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)
        @Expect(6, g.vertexSet().size)
        @Expect(g.containsEdge(1, 3))
        @Expect(g.containsEdge(1, 5))
        @Expect(g.containsEdge(4, 2))
        @Expect(g.containsEdge(3, 4))
        @Expect(g.containsEdge(6, 6))
        @Expect(g.containsEdge(6, 6))

        @Expect(6, g.edgeSet().size)
    }

    @TestCase
    public func testUndirectedGraphGnp1(): Unit {
        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = GnpRandomGraphGenerator<Int, DefaultEdge<String>>(6, 0.5,
            SEED)

        let g: Graph<Int, DefaultEdge<String>> = Pseudograph<Int, DefaultEdge<String>>(SupplierUtil<String>.createIntegerSupplier(1),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(6, g.vertexSet().size)
        @Expect(g.containsEdge(1, 2))
        @Expect(g.containsEdge(1, 4))
        @Expect(g.containsEdge(1, 5))
        @Expect(g.containsEdge(1, 6))
        @Expect(g.containsEdge(2, 3))
        @Expect(g.containsEdge(2, 6))
        @Expect(g.containsEdge(3, 5))
        @Expect(g.containsEdge(4, 6))
        @Expect(g.containsEdge(5, 6))

        @Expect(9, g.edgeSet().size)
    }

    @TestCase
    public func testUndirectedGraphGnp2(): Unit {
        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = GnpRandomGraphGenerator<Int, DefaultEdge<String>>(6, 1.0,
            SEED)

        let g: Graph<Int, DefaultEdge<String>> = Pseudograph<Int, DefaultEdge<String>>(SupplierUtil<String>.createIntegerSupplier(1),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(6, g.vertexSet().size)
        @Expect(g.containsEdge(1, 2))
        @Expect(g.containsEdge(1, 3))
        @Expect(g.containsEdge(1, 4))
        @Expect(g.containsEdge(1, 5))
        @Expect(g.containsEdge(1, 6))
        @Expect(g.containsEdge(2, 3))
        @Expect(g.containsEdge(2, 4))
        @Expect(g.containsEdge(2, 5))
        @Expect(g.containsEdge(2, 6))
        @Expect(g.containsEdge(3, 4))
        @Expect(g.containsEdge(3, 5))
        @Expect(g.containsEdge(3, 6))
        @Expect(g.containsEdge(4, 5))
        @Expect(g.containsEdge(4, 6))
        @Expect(g.containsEdge(5, 6))

        @Expect(15, g.edgeSet().size)
    }

    @TestCase
    public func testUndirectedGraphGnp3(): Unit {
        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = GnpRandomGraphGenerator<Int, DefaultEdge<String>>(6, 0.3,
            SEED)

        let g: Graph<Int, DefaultEdge<String>> = Pseudograph<Int, DefaultEdge<String>>(SupplierUtil<String>.createIntegerSupplier(1),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(6, g.vertexSet().size)
        @Expect(g.containsEdge(1, 6))
        @Expect(g.containsEdge(2, 6))

        @Expect(2, g.edgeSet().size)
    }

    @TestCase
    public func testUndirectedGraphGnp4WithLoops(): Unit {
        let allowLoops: Bool = true
        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = GnpRandomGraphGenerator<Int, DefaultEdge<String>>(6, 0.3,
            SEED, allowLoops)

        let g: Graph<Int, DefaultEdge<String>> = Pseudograph<Int, DefaultEdge<String>>(SupplierUtil<String>.createIntegerSupplier(1),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(6, g.vertexSet().size)
        @Expect(g.containsEdge(1, 5))
        @Expect(g.containsEdge(2, 4))
        @Expect(g.containsEdge(4, 6))
        @Expect(g.containsEdge(5, 5))
        @Expect(g.containsEdge(5, 6))

        @Expect(5, g.edgeSet().size)
    }
}
