package cjgrapht.test.generate

import cjgrapht.generate.*
import cjgrapht.graph.*

import std.unittest.*
import std.unittest.testmacro.*
import std.collection.*

@Test
public class GnpRandomBipartiteGraphGeneratorTest{
    private static let SEED : UInt = 5

    @TestCase
    public func testZeroNodes(): Unit{
        let gen = GnpRandomBipartiteGraphGenerator<Int, DefaultEdge<String>>(0, 0, 0.5)
        let g = DirectedPseudograph<Int, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(1),SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER,false)

        gen.generateGraph(g)
        @Expect(0,g.vertexSet().size)
        @Expect(0,g.edgeSet().size)
    }

    @TestCase
    public func testBadParameters(): Unit{
        let _ = @ExpectThrows[IllegalArgumentException](
            GnpRandomBipartiteGraphGenerator<Int, DefaultEdge<String>>(-1,0,0.5))

        let _ = @ExpectThrows[IllegalArgumentException](
            GnpRandomBipartiteGraphGenerator<Int, DefaultEdge<String>>(10,-3,0.5))

        let _ = @ExpectThrows[IllegalArgumentException](
            GnpRandomBipartiteGraphGenerator<Int, DefaultEdge<String>>(10,10,-1.0))

        let _ = @ExpectThrows[IllegalArgumentException](
            GnpRandomBipartiteGraphGenerator<Int, DefaultEdge<String>>(10,10,2.0))
    }

    @TestCase
    public func testDirectedGraphGnp1(): Unit{
        let gen = GnpRandomBipartiteGraphGenerator<Int, DefaultEdge<String>>(4, 4, 0.5, SEED)
        let g = DirectedPseudograph<Int, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(1),SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER,false)
        
        gen.generateGraph(g)
        
        let edges : Array<Array<Int>> = [[1,5],[1,6],[6,1],[1,7],[7,1],[2,5],[2,6],[7,2],[2,8],
            [8,2],[5,3],[3,6],[6,3],[3,7],[3,8],[4,5],[7,4],[8,4]]

        @Expect(4 + 4,g.vertexSet().size)

        for(e in edges){
            @Expect(g.containsEdge(e[0], e[1]))
        }
        @Expect(edges.size, g.edgeSet().size)
    }

    @TestCase
    public func testDirectedGraphGnp2(): Unit{
        let gen = GnpRandomBipartiteGraphGenerator<Int, DefaultEdge<String>>(4, 4, 1.0, SEED)
        let g = DirectedPseudograph<Int, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(1),SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER,false)

        gen.generateGraph(g)
         
        @Expect(4+4,g.vertexSet().size)
        @Expect(32,g.edgeSet().size)
    }

    @TestCase
    public func testDirectedGraphGnp3(): Unit{
        let gen = GnpRandomBipartiteGraphGenerator<Int, DefaultEdge<String>>(4, 4, 0.1, SEED)
        let g = DirectedPseudograph<Int, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(1),SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER,false)

        gen.generateGraph(g)
        let edges : Array<Array<Int>> = [[1,7],[2,5]]

        @Expect(4+4,g.vertexSet().size)
        for(e in edges){
            @Expect(g.containsEdge(e[0], e[1]))
        }
        @Expect(edges.size,g.edgeSet().size)
    }

    @TestCase
    public func testUndirectedGraphGnp1(): Unit{
        let gen = GnpRandomBipartiteGraphGenerator<Int, DefaultEdge<String>>(4, 4, 0.5, SEED)
        let g = SimpleGraph<Int, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(1),SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER,false)

        gen.generateGraph(g)

        let edges : Array<Array<Int>> = [[1,7],[2,5],[1,5],[1,7],[1,8],[2,5],[2,6],[3,5],[3,7],[4,6],[4,7],[4,8]]
        for(e in edges){
            @Expect(g.containsEdge(e[0], e[1]))
        }
        @Expect(4+4,g.vertexSet().size)
    }

    @TestCase
    public func testUndirectedGraphGnp2(): Unit{
        let gen = GnpRandomBipartiteGraphGenerator<Int, DefaultEdge<String>>(4, 4, 1.0, SEED)
        let g = SimpleGraph<Int, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(1),SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER,false)

        gen.generateGraph(g)
        @Expect(4+4,g.vertexSet().size)
        @Expect(4*4,g.edgeSet().size)

    }

    @TestCase
    public func testUndirectedGraphGnp3(): Unit{
        let gen = GnpRandomBipartiteGraphGenerator<Int, DefaultEdge<String>>(4, 4, 0.0, SEED)
        let g = SimpleGraph<Int, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(1),SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER,false)

        gen.generateGraph(g)
        @Expect(4+4,g.vertexSet().size)
        @Expect(0,g.edgeSet().size)

    }
}    
