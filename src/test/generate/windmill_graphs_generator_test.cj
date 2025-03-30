package cjgrapht.test.generate

import cjgrapht.alg.shortestpath.*
import cjgrapht.generate.*
import cjgrapht.graph.*
import std.unittest.*
import std.unittest.testmacro.*
import std.collection.*

@Test
public class WindmillGraphsGeneratorTest {
    // --------------Tests for Windmill graphs ---------------------
    @TestCase
    public func testGraph1a(): Unit {
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph<Int, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(), SupplierUtil<String>.createDefaultEdgeSupplier(), false)
        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = WindmillGraphsGenerator<Int, DefaultEdge<String>>(
            WindmillGraphMode.WINDMILL, 3, 4)
        gen.generateGraph(g)
        @Expect(10,g.vertexSet().size)
        @Expect(18,g.edgeSet().size)
        this.verifyVertexDegree(g, WindmillGraphMode.WINDMILL, 3, 4)
    }

    @TestCase
    public func testGraph2a(): Unit {
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph<Int, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(), SupplierUtil<String>.createDefaultEdgeSupplier(), false)
        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = WindmillGraphsGenerator<Int, DefaultEdge<String>>(
            WindmillGraphMode.WINDMILL, 4, 3)
        gen.generateGraph(g)
        @Expect(9,g.vertexSet().size)
        @Expect(12,g.edgeSet().size)
        this.verifyVertexDegree(g, WindmillGraphMode.WINDMILL, 4, 3)
    }

    @TestCase
    public func testGraph3a(): Unit {
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph<Int, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(), SupplierUtil<String>.createDefaultEdgeSupplier(), false)
        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = WindmillGraphsGenerator<Int, DefaultEdge<String>>(
            WindmillGraphMode.WINDMILL, 3, 5)
        gen.generateGraph(g)
        @Expect(13,g.vertexSet().size)
        @Expect(30,g.edgeSet().size)
        this.verifyVertexDegree(g, WindmillGraphMode.WINDMILL, 3, 5)
    }

    // --------------Tests for Dutch Windmill Graphs ---------------
    @TestCase
    public func testGraph2b(): Unit {
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph<Int, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(), SupplierUtil<String>.createDefaultEdgeSupplier(), false)
        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = WindmillGraphsGenerator<Int, DefaultEdge<String>>(
            WindmillGraphMode.DUTCHWINDMILL, 4, 3)
        gen.generateGraph(g)
        @Expect(9,g.vertexSet().size)
        @Expect(12,g.edgeSet().size)
        this.verifyVertexDegree(g, WindmillGraphMode.DUTCHWINDMILL, 4, 3)
    }

    @TestCase
    public func testGraph3b(): Unit {
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph<Int, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(), SupplierUtil<String>.createDefaultEdgeSupplier(), false)
        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = WindmillGraphsGenerator<Int, DefaultEdge<String>>(
            WindmillGraphMode.DUTCHWINDMILL, 3, 5)
        gen.generateGraph(g)
        @Expect(13,g.vertexSet().size)
        @Expect(15,g.edgeSet().size)
        this.verifyVertexDegree(g, WindmillGraphMode.DUTCHWINDMILL, 3, 5)
    }

    private func verifyVertexDegree(g: Graph<Int, DefaultEdge<String>>, mode: WindmillGraphMode, m: Int, n: Int): Unit {
        let vertices = ArrayList<Int>(g.vertexSet())
        match (mode) {
            case WindmillGraphMode.DUTCHWINDMILL =>
                @Expect(2 * m, g.degreeOf(vertices[0]))
                for (i in 1..vertices.size) {
                    @Expect(2, g.degreeOf(vertices[i]))
                }
            case WindmillGraphMode.WINDMILL =>
                @Expect(m * (n - 1), g.degreeOf(vertices[0]))
                for (i in 1..vertices.size) {
                    @Expect(n - 1, g.degreeOf(vertices[i]))
                }
        }
    }

    // TODO 测试蝴蝶图的生成（需要NamedGraphGenerator类）
}
