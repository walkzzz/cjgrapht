package cjgrapht.test.generate

import cjgrapht.generate.*
import cjgrapht.graph.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class RandomRegularGraphGeneratorTest {
    private static let SEED: UInt64 = 5

    @TestCase
    public func testNegativeN(): Unit {
        try {
            let _ = RandomRegularGraphGenerator<Int, DefaultEdge<String>>(-10, 1)
            @Fail(IllegalArgumentException().toString())
        } catch (e: IllegalArgumentException) {
        }
    }

    @TestCase
    public func testNegativeD(): Unit {
        try {
            let _ = RandomRegularGraphGenerator<Int, DefaultEdge<String>>(10, -1)
            @Fail(IllegalArgumentException().toString())
        } catch (e: IllegalArgumentException) {
        }
    }

    @TestCase
    public func testDGreaterThanN(): Unit {
        try {
            let _ = RandomRegularGraphGenerator<Int, DefaultEdge<String>>(10, 15)
            @Fail(IllegalArgumentException().toString())
        } catch (e: IllegalArgumentException) {
        }
    }

    @TestCase
    public func testOddDTimesN(): Unit {
        try {
            let _ = RandomRegularGraphGenerator<Int, DefaultEdge<String>>(5, 3)
            @Fail(IllegalArgumentException().toString())
        } catch (e: IllegalArgumentException) {
        }
    }

    @TestCase
    public func testDirectedGraph(): Unit {
        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = RandomRegularGraphGenerator<Int, DefaultEdge<String>>(10, 2)
        let g: Graph<Int, DefaultEdge<String>> = DefaultDirectedGraph<Int, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(), SupplierUtil<String>.createDefaultEdgeSupplier(), false)
        try {
            gen.generateGraph(g)
            @Fail("gen.generateGraph() did not throw an IllegalArgumentException as expected")
        } catch (e: IllegalArgumentException) {
        }
    }

    @TestCase
    public func testPseudograph(): Unit {
        let n: Int = 100
        let d: Int = 20
        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = RandomRegularGraphGenerator<Int, DefaultEdge<String>>(n, d, SEED)
        let g: Graph<Int, DefaultEdge<String>> = Pseudograph<Int, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(), SupplierUtil<String>.createDefaultEdgeSupplier(), false
        )
        gen.generateGraph(g)
        for (v in g.vertexSet()) {
            @Expect(d, g.degreeOf(v))
        }
    }

    @TestCase
    public func testCompletePseudograph(): Unit {
        let n: Int = 10
        let d: Int = n
        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = RandomRegularGraphGenerator<Int, DefaultEdge<String>>(n, d, SEED)
        let g: Graph<Int, DefaultEdge<String>> = Pseudograph<Int, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(), SupplierUtil<String>.createDefaultEdgeSupplier(), false
        )
        gen.generateGraph(g)
        for (v in g.vertexSet()) {
            @Expect(d, g.degreeOf(v))
        }
    }

    @TestCase
    public func testSimpleGraph(): Unit {
        let n: Int = 100
        let d: Int = 20
        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = RandomRegularGraphGenerator<Int, DefaultEdge<String>>(n, d, SEED)
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph<Int, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(), SupplierUtil<String>.createDefaultEdgeSupplier(), false
        )
        gen.generateGraph(g)
        for (v in g.vertexSet()) {
            @Expect(d, g.degreeOf(v))
        }
    }

    @TestCase
    public func testCompleteSimpleGraph(): Unit {
        let n: Int = 10
        let d: Int = n - 1
        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = RandomRegularGraphGenerator<Int, DefaultEdge<String>>(n, d, SEED)
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph<Int, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(), SupplierUtil<String>.createDefaultEdgeSupplier(), false
        )
        gen.generateGraph(g)
        for (v in g.vertexSet()) {
            @Expect(d, g.degreeOf(v))
        }
    }

    @TestCase
    public func testZeroNodes() {
        let n: Int = 0
        let d: Int = 0
        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = RandomRegularGraphGenerator<Int, DefaultEdge<String>>(n, d, SEED)
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph<Int, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(), SupplierUtil<String>.createDefaultEdgeSupplier(), false
        )
        gen.generateGraph(g)
        @Expect(0, g.vertexSet().size)
        @Expect(0, g.edgeSet().size)
    }

    @TestCase
    public func testZeroDegree(): Unit {
        let n: Int = 10
        let d: Int = 0
        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = RandomRegularGraphGenerator<Int, DefaultEdge<String>>(n, d, SEED)
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph<Int, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(), SupplierUtil<String>.createDefaultEdgeSupplier(), false
        )
        gen.generateGraph(g)
        @Expect(n, g.vertexSet().size)
        @Expect(0, g.edgeSet().size)
    }
}