package cjgrapht.test.graph

import cjgrapht.graph.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

 @Test
public class MaskEdgeSetTest {
    private let v1: String = "v1"
    private let v2: String = "v2"
    private let v3: String = "v3"
    private let v4: String = "v4"
    private var e1: DefaultEdge<String> = DefaultEdge()
    private var e2: DefaultEdge<String> = DefaultEdge()
    private var e3: DefaultEdge<String> = DefaultEdge()
    private var e4: DefaultEdge<String> = DefaultEdge()
    private var loop1: DefaultEdge<String> = DefaultEdge()
    private var loop2: DefaultEdge<String> = DefaultEdge()
    private var directed: DefaultDirectedGraph<String, DefaultEdge<String>> = DefaultDirectedGraph({=> DefaultEdge<String>()})
    private var testMaskedEdgeSet: MaskEdgeSet<String, DefaultEdge<String>> = MaskEdgeSet(directed, directed.edgeSet(),
        {v: String => true}, {e: DefaultEdge<String> => true})

 @BeforeAll
    func setUp() {
        directed.addVertex(v1)
        directed.addVertex(v2)
        directed.addVertex(v3)
        directed.addVertex(v4)

        e1 = directed.addEdge(v1, v2).getOrThrow()
        e2 = directed.addEdge(v2, v3).getOrThrow()
        e3 = directed.addEdge(v2, v4).getOrThrow()
        loop1 = directed.addEdge(v1, v1).getOrThrow()
        loop2 = directed.addEdge(v4, v4).getOrThrow()
        testMaskedEdgeSet = MaskEdgeSet(directed, directed.edgeSet(), {v: String => v == v1}, {e => e == e2})
    }

  @TestCase
    public func testContains() {
        
        @Assert(!testMaskedEdgeSet.contains(e1))
        @Assert(!testMaskedEdgeSet.contains(e2))
        @Assert(testMaskedEdgeSet.contains(e3))
        @Assert(!testMaskedEdgeSet.contains(loop1))
        @Assert(testMaskedEdgeSet.contains(loop2))
        @Assert(!testMaskedEdgeSet.contains(v1))
    }
  @TestCase
    public func testSize(){
        @Assert(2,testMaskedEdgeSet.size)
    }
    @TestCase
    public func testIterator() {
        var it = testMaskedEdgeSet.iterator()
        var next = it.next()
        @Assert(next.isSome())
        @Assert(e3 , next.getOrThrow())
        next = it.next()
        @Assert(next.isSome())
        @Assert(loop2 , next.getOrThrow())
        next = it.next()
        @Assert(next.isNone())
    }

   @TestCase
    public func testIsEmpty() {
        @Assert(!testMaskedEdgeSet.isEmpty())
        testMaskedEdgeSet = MaskEdgeSet(directed, directed.edgeSet(), {v: String => v == v1},
            {e: DefaultEdge<String> => true})
        @Assert(testMaskedEdgeSet.isEmpty())
        testMaskedEdgeSet = MaskEdgeSet(directed, directed.edgeSet(), {v: String => true}, {e: DefaultEdge<String> => e == e2}
        )
        @Assert(testMaskedEdgeSet.isEmpty())
    }
}
