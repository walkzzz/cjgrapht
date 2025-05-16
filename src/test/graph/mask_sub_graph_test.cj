package cjgrapht.test.graph

import cjgrapht.graph.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class MaskSubgraphTest
{
    @TestCase  
    public func testUnmodifiable()
    {
        var g:Graph<Int64, DefaultEdge<String>>=Pseudograph({=> DefaultEdge<String>()})       
       @Assert(!MaskSubGraph(g,{v:Int64 =>v==5},{e:DefaultEdge<String> =>false}).getType().isModifiable())
    }
    @TestCase
      public func testInOutEdgesUndirected()
    {

        let g:Graph<Int64, DefaultEdge<String>> =  Pseudograph({=> DefaultEdge<String>()})
        Graphs.addAllVertices(g, ArrayList<Int64>([1, 2, 3, 4, 5]))
        let e12:DefaultEdge<String> = g.addEdge(1, 2).getOrThrow()
        let e13:DefaultEdge<String> = g.addEdge(1, 3).getOrThrow()
        let e23:DefaultEdge<String> = g.addEdge(2, 3).getOrThrow()
        let e24_1:DefaultEdge<String> = g.addEdge(2, 4).getOrThrow()      
        let e24_2:DefaultEdge<String> = g.addEdge(2, 4).getOrThrow()         
        let e24_3:DefaultEdge<String> = g.addEdge(2, 4).getOrThrow()       
        g.addEdge(3,5).getOrThrow()
        let e44:DefaultEdge<String> = g.addEdge(4, 4).getOrThrow()
        g.addEdge(4,5).getOrThrow()
       
        let sg :Graph<Int64, DefaultEdge<String>> =
        MaskSubGraph(g,{v:Int64=>v==5},{e:DefaultEdge<String> => e==e24_3})
        
        @Assert(6,sg.edgeSet().size)
        
        @Expect(sg.edgesOf(1).contains(e12)&&sg.edgesOf(1).contains(e13))
        @Expect(sg.edgesOf(2).contains(e12)&&sg.edgesOf(2).contains(e24_1)&&sg.edgesOf(2).contains(e24_2)&&sg.edgesOf(2).contains(e23))
        @Expect(sg.edgesOf(3).contains(e13)&&sg.edgesOf(3).contains(e23))  
        @Expect(sg.edgesOf(4).contains(e24_1)&&sg.edgesOf(4).contains(e24_2)&&sg.edgesOf(4).contains(e44))
       
        @Expect(2,sg.degreeOf(1))
        @Expect(4,sg.degreeOf(2))
        @Expect(2,sg.degreeOf(3))
        @Expect(4,sg.degreeOf(4))

        @Expect(sg.incomingEdgesOf(1).contains(e12)&&sg.incomingEdgesOf(1).contains(e13))
        @Expect(sg.incomingEdgesOf(2).contains(e12)&&sg.incomingEdgesOf(2).contains(e24_1)&&
        sg.incomingEdgesOf(2).contains(e24_2)&&sg.incomingEdgesOf(2).contains(e23))
        @Expect(sg.incomingEdgesOf(3).contains(e13)&&sg.incomingEdgesOf(3).contains(e23))  
        @Expect(sg.incomingEdgesOf(4).contains(e24_1)&&sg.incomingEdgesOf(4).contains(e24_2)&&sg.incomingEdgesOf(4).contains(e44))

        @Expect(2,sg.inDegreeOf(1))
        @Expect(4,sg.inDegreeOf(2))
        @Expect(2,sg.inDegreeOf(3))
        @Expect(4,sg.inDegreeOf(4))

        @Expect(sg.outgoingEdgesOf(1).contains(e12)&&sg.outgoingEdgesOf(1).contains(e13))
        @Expect(sg.outgoingEdgesOf(2).contains(e12)&&sg.outgoingEdgesOf(2).contains(e24_1)&&
        sg.outgoingEdgesOf(2).contains(e24_2)&&sg.outgoingEdgesOf(2).contains(e23))
        @Expect(sg.outgoingEdgesOf(3).contains(e13)&&sg.outgoingEdgesOf(3).contains(e23))  
        @Expect(sg.outgoingEdgesOf(4).contains(e24_1)&&sg.outgoingEdgesOf(4).contains(e24_2)&&sg.outgoingEdgesOf(4).contains(e44))

        @Expect(2,sg.outDegreeOf(1))
        @Expect(4,sg.outDegreeOf(2))
        @Expect(2,sg.outDegreeOf(3))
        @Expect(4,sg.outDegreeOf(4))
    }
    @TestCase
      public func testInOutEdgesDirected()
    {
        var g:Graph<Int64, DefaultEdge<String>> = DirectedPseudograph({=> DefaultEdge<String>()})
        Graphs.addAllVertices(g, ArrayList([1, 2, 3, 4, 5]));
        var e12 :DefaultEdge<String>= g.addEdge(1, 2).getOrThrow()
        var e13 :DefaultEdge<String>= g.addEdge(1, 3).getOrThrow()
        var e23 :DefaultEdge<String>= g.addEdge(2, 3).getOrThrow()
        var e24_1:DefaultEdge<String>= g.addEdge(2, 4).getOrThrow()
        var e24_2:DefaultEdge<String>= g.addEdge(2, 4).getOrThrow()
        let e24_3:DefaultEdge<String>= g.addEdge(2, 4).getOrThrow()
        g.addEdge(3, 5);
        var e44:DefaultEdge<String>= g.addEdge(4, 4).getOrThrow()
        g.addEdge(4, 5);

        var sg: Graph<Int64, DefaultEdge<String>> =
            MaskSubGraph(g, {v :Int64 =>v==5}, {e:DefaultEdge<String> => e==e24_3})
       
        @Assert(6,sg.edgeSet().size)
       
        @Expect(sg.edgesOf(1).contains(e12)&&sg.edgesOf(1).contains(e13))
        @Expect(sg.edgesOf(2).contains(e12)&&sg.edgesOf(2).contains(e24_1)&&
        sg.edgesOf(2).contains(e24_2)&&sg.edgesOf(2).contains(e23))
        @Expect(sg.edgesOf(3).contains(e13)&&sg.edgesOf(3).contains(e23))  
        @Expect(sg.edgesOf(4).contains(e24_1)&&sg.edgesOf(4).contains(e24_2)&&sg.edgesOf(4).contains(e44))
       
        @Expect(2,sg.degreeOf(1))
        @Expect(4,sg.degreeOf(2))
        @Expect(2,sg.degreeOf(3))
        @Expect(4,sg.degreeOf(4))

        @Expect(sg.incomingEdgesOf(1).isEmpty())
        @Expect(sg.incomingEdgesOf(2).contains(e12))
        @Expect(sg.incomingEdgesOf(3).contains(e13)&&sg.incomingEdgesOf(3).contains(e23))  
        @Expect(sg.incomingEdgesOf(4).contains(e24_1)&&sg.incomingEdgesOf(4).contains(e24_2)&&sg.incomingEdgesOf(4).contains(e44))

        @Expect(0,sg.inDegreeOf(1))
        @Expect(1,sg.inDegreeOf(2))
        @Expect(2,sg.inDegreeOf(3))
        @Expect(3,sg.inDegreeOf(4))

        @Expect(sg.outgoingEdgesOf(1).contains(e12)&&sg.outgoingEdgesOf(1).contains(e13))
        @Expect(sg.outgoingEdgesOf(2).contains(e24_1)&&sg.outgoingEdgesOf(2).contains(e24_2)&&sg.outgoingEdgesOf(2).contains(e23))
        @Expect(sg.outgoingEdgesOf(3).isEmpty())  
        @Expect(sg.outgoingEdgesOf(4).contains(e44))

        @Assert(2,sg.outDegreeOf(1))
        @Assert(3,sg.outDegreeOf(2))
        @Assert(0,sg.outDegreeOf(3))
        @Assert(1,sg.outDegreeOf(4))
    }
}