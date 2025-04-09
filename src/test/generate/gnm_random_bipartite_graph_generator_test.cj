package cjgrapht.test.generate

import cjgrapht.generate.*
import cjgrapht.graph.*

import std.unittest.*
import std.unittest.testmacro.*
import std.collection.*

@Test
public class GnmRandomBipartiteGraphGeneratorTest{
    private static let SEED : UInt = 5

    @TestCase
    public func testZeroNodes(): Unit{
        let gen = GnmRandomBipartiteGraphGenerator<Int, DefaultEdge<String>>(0, 0, 10)
        let g = DirectedPseudograph<Int, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(),SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER,false)

        gen.generateGraph(g)
        @Expect(0,g.vertexSet().size)
        @Expect(0,g.edgeSet().size)
    }

    @TestCase
    public func testBadParameters(): Unit{
        let _ = @ExpectThrows[IllegalArgumentException](
            GnmRandomBipartiteGraphGenerator<Int, DefaultEdge<String>>(-1,10,1))

        let _ = @ExpectThrows[IllegalArgumentException](
            GnmRandomBipartiteGraphGenerator<Int, DefaultEdge<String>>(10,-1,1))

        let _ = @ExpectThrows[IllegalArgumentException](
            GnmRandomBipartiteGraphGenerator<Int, DefaultEdge<String>>(10,10,-5))
    }   

    @TestCase
    public func testDirectedGraphGnm1(): Unit{
        let gen = GnmRandomBipartiteGraphGenerator<Int, DefaultEdge<String>>(4, 4, 20, SEED)
        let g = DirectedPseudograph<Int, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(1),SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER,false)
        
        gen.generateGraph(g)
        
        let edges : Array<Array<Int>> = [[1,5],[6,1],[7,1],[6,2],[3,7],[3,6],[7,4],[8,1],[8,2],[6,3],[8,4],[2,5],[4,6],[5,4]
            ,[5,1],[4,7],[2,7],[1,6],[2,8],[5,2]]

        @Expect(4 + 4,g.vertexSet().size)

        for(e in edges){
            @Expect(g.containsEdge(e[0], e[1]))
        }
        @Expect(edges.size, g.edgeSet().size)
    }

    @TestCase
    public func testUnDirectedGraphGnm1(): Unit{
        let gen = GnmRandomBipartiteGraphGenerator<Int, DefaultEdge<String>>(4, 4, 10, SEED)
        let g = SimpleGraph<Int, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(1),SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER,false)
        
        gen.generateGraph(g)

        let edges : Array<Array<Int>> =[[1,5],[1,6],[4,5],[3,6],[2,6],[3,7],[2,7],[4,7],[4,8],[2,8]]

        @Expect(4 + 4, g.vertexSet().size)
        
        for(e in edges){
            @Expect(g.containsEdge(e[0], e[1]))
        }
        @Expect(edges.size, g.edgeSet().size)
    }

    @TestCase
    public func testGnmEdgesLimit(): Unit{
        let gen = GnmRandomBipartiteGraphGenerator<Int, DefaultEdge<String>>(4, 4, 17, SEED)
        let g = SimpleGraph<Int, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(),SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER,false)
        
        let _ = @ExpectThrows[IllegalArgumentException](gen.generateGraph(g))

        let gen_1 = GnmRandomBipartiteGraphGenerator<Int, DefaultEdge<String>>(4, 4, 33, SEED)
        let g_1 = SimpleDirectedGraph<Int, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(),SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER,false)
        
        let _ = @ExpectThrows[IllegalArgumentException](gen_1.generateGraph(g_1))
    }
}