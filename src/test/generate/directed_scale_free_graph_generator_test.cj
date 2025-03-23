package cjgrapht.test.generate

import cjgrapht.generate.*
import cjgrapht.graph.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class DirectedScaleFreeGraphGeneratorTest {
    private static let SEED: UInt = 17
    @TestCase
    public func testBadParameters(): Unit {
        try {
            DirectedScaleFreeGraphGenerator<Int, DefaultEdge<String>>(-0.5, 0.33, 0.5, 0.5, 500, 500, SEED)
            @Fail("Bad alpha checking")
        } catch (e: IllegalArgumentException) {
        }
        try {
            DirectedScaleFreeGraphGenerator<Int, DefaultEdge<String>>(0.33, -0.5, 0.5, 0.5, 500, 500, SEED)
            @Fail("Bad gamma checking")
        } catch (e: IllegalArgumentException) {
        }
        try {
            DirectedScaleFreeGraphGenerator<Int, DefaultEdge<String>>(0.66, 0.66, 0.5, 0.5, 500, 500, SEED);
            @Fail("Bad alpha + gamma checking")
        } catch (e: IllegalArgumentException) {
        }
        try {
            DirectedScaleFreeGraphGenerator<Int, DefaultEdge<String>>(0.33, 0.33, -0.5, 0.5, 500, 500, SEED);
            @Fail("Bad deltaIn checking")
        } catch (e: IllegalArgumentException) {
        }
        try {
            DirectedScaleFreeGraphGenerator<Int, DefaultEdge<String>>(0.33, 0.33, 0.5, -0.5, 500, 500, SEED)
            @Fail("Bad deltaOut checking")
        } catch (e: IllegalArgumentException) {
        }
        try {
            DirectedScaleFreeGraphGenerator<Int, DefaultEdge<String>>(0.33, 0.33, 0.5, 0.5, -1, -1, SEED)
            @Fail("Bad target checking")
        } catch (e: IllegalArgumentException) {
        }
    }
    @TestCase
    public func testIncompatibleGraph(): Unit {
        var generator: DirectedScaleFreeGraphGenerator<Int64, DefaultEdge<String>> = DirectedScaleFreeGraphGenerator<Int, DefaultEdge<String>>(
            0.33, 0.33, 0.5, 0.5, 1000, 0, SEED);
        generator.setAllowingMultipleEdges(true)
        generator.setAllowingSelfLoops(false)
        let g: Graph<Int64, DefaultEdge<String>> = DefaultDirectedGraph<Int64, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(), SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false);
        try {
            generator.generateGraph(g);
            @Fail("Bad checking for allowingMultipleEdges")
        } catch (e: IllegalArgumentException) {
        }
        generator = DirectedScaleFreeGraphGenerator<Int64, DefaultEdge<String>>(0.33, 0.33, 0.5, 0.5, 1000, 0, SEED)
        generator.setAllowingMultipleEdges(false);
        generator.setAllowingSelfLoops(true);
        let directedMultigraph: DirectedMultigraph<Int64, DefaultEdge<String>> = DirectedMultigraph<Int64, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(), SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false);

        try {
            generator.generateGraph(directedMultigraph);
            @Fail("Bad checking for allowingSelfLoops")
        } catch (e: IllegalArgumentException) {
        }
    }

    @TestCase
    public func testNumberOfEdges(): Unit {
        let generator: DirectedScaleFreeGraphGenerator<Int64, DefaultEdge<String>> = DirectedScaleFreeGraphGenerator<Int64, DefaultEdge<String>>(
            0.33, 0.33, 0.5, 0.5, 1000, 0, SEED);
        generator.setAllowingMultipleEdges(false);
        let g: Graph<Int64, DefaultEdge<String>> = DirectedPseudograph<Int64, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(), SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false);
        generator.generateGraph(g);
        @Expect(1000, g.edgeSet().size)
    }

    @TestCase
    public func testNumberOfNodes(): Unit {
        let generator: DirectedScaleFreeGraphGenerator<Int64, DefaultEdge<String>> = DirectedScaleFreeGraphGenerator<Int64, DefaultEdge<String>>(
            0.33, 0.33, 0.5, 0.5, -1, 1000, SEED);
        generator.setAllowingMultipleEdges(false);
        let g: Graph<Int64, DefaultEdge<String>> = DefaultDirectedGraph<Int64, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(), SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false);
        generator.generateGraph(g);
        @Expect(1000, g.vertexSet().size)
    }
    @TestCase
    public func testZeroCases(): Unit {
        var generator: DirectedScaleFreeGraphGenerator<Int64, DefaultEdge<String>> = DirectedScaleFreeGraphGenerator<Int64, DefaultEdge<String>>(
            0.33, 0.33, 0.5, 0.5, -1, 0, SEED);
        generator.setAllowingMultipleEdges(false);
        var g: DirectedPseudograph<Int64, DefaultEdge<String>> = DirectedPseudograph<Int64, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(), SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false);
        generator.generateGraph(g);
        @Expect(0, g.vertexSet().size)
        @Expect(0, g.edgeSet().size)

        generator = DirectedScaleFreeGraphGenerator<Int64, DefaultEdge<String>>(0.33, 0.33, 0.5, 0.5, 0, 0, SEED)
        g = DirectedPseudograph<Int64, DefaultEdge<String>>(SupplierUtil<String>.createIntegerSupplier(),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        generator.generateGraph(g);
        @Expect(0, g.vertexSet().size)
        @Expect(0, g.edgeSet().size)
    }
    @TestCase
    public func testNoOutDegreeZero(): Unit {
        let generator: DirectedScaleFreeGraphGenerator<Int64, DefaultEdge<String>> = DirectedScaleFreeGraphGenerator<Int64, DefaultEdge<String>>(
            0.0, 0.3, 0.5, 0.5, -1, 1000, SEED);
        generator.setAllowingMultipleEdges(false);
        let g: Graph<Int64, DefaultEdge<String>> = DefaultDirectedGraph<Int64, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(), SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false);
        generator.generateGraph(g);
        let outDegreeZero = g.vertexSet().iterator().filter({v => g.inDegreeOf(v) == 0}).count() - 1;
        @Expect(0, outDegreeZero)
    }
}
