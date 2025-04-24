package cjgrapht.test.alg.tour

import cjgrapht.alg.tour.*
import cjgrapht.graph.*
import std.unittest.*
import std.unittest.testmacro.*
import std.random.*

@Test
public class RandomTourTSPTest {

    @TestCase
    public func testSingletonGraph(): Unit {
        let g = SimpleGraph<Int, DefaultEdge<String>>({=> DefaultEdge<String>()})
        g.addVertex(42)
        
        let alg = RandomTourTSP<Int, DefaultEdge<String>>()
        let path = alg.getTour(g)
        
        @Expect(path.getVertexList().size, 1)
        @Expect(path.getStartVertex(), 42)
        @Expect(path.getEndVertex(), 42)
    }

    @TestCase
    public func testTwoVertexGraph(): Unit {
        let g = SimpleGraph<Int, DefaultEdge<String>>({=> DefaultEdge<String>()})
        for (i in 1 .. 3) {
            g.addVertex(i)
        }
        g.addEdge(1, 2)
        
        let alg = RandomTourTSP<Int, DefaultEdge<String>>()
        let path = alg.getTour(g)
        let verts = path.getVertexList()

        @Expect(verts.size, 3)
        @Expect(path.getStartVertex(), path.getEndVertex())
    }

    @TestCase
    public func testCompleteGraphTour(): Unit {
        let g = SimpleGraph<Int, DefaultEdge<String>>({=> DefaultEdge<String>()})
        for (i in 1 .. 6) {
            g.addVertex(i)
        }
        for (i in 1 .. 6) {
            for (j in i+1 .. 6) {
                g.addEdge(i, j)
            }
        }
        
        let alg = RandomTourTSP<Int, DefaultEdge<String>>()
        let path = alg.getTour(g)
        let verts = path.getVertexList()

        @Expect(verts.size, 6)
        @Expect(path.getStartVertex(), path.getEndVertex())
    }

    @TestCase
    public func testDeterministicSeed(): Unit {
        let alg1 = RandomTourTSP<Int, DefaultEdge<String>>(Random(12345))
        let alg2 = RandomTourTSP<Int, DefaultEdge<String>>(Random(12345))
       
        let g = SimpleGraph<Int, DefaultEdge<String>>({=> DefaultEdge<String>()})
        for (i in 1 .. 5) {
            g.addVertex(i)
        }
        for (i in 1 .. 5) {
            for (j in i+1 .. 5) {
                g.addEdge(i, j)
            }
        }
        
        let path1 = alg1.getTour(g)
        let path2 = alg2.getTour(g)
     
        @Expect(path1.getVertexList(), path2.getVertexList())
    }
}