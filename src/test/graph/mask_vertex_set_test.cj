package cjgrapht.test.graph

import cjgrapht.graph.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class MaskVertexSetTest {
    private var directed: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph({=> DefaultEdge<String>()})
    private var v1: String = "v1"
    private var v2: String = "v2"
    private var v3: String = "v3"
    private var v4: String = "v4"
    private var e1: DefaultEdge<String> = DefaultEdge()
    private var testMaskedVertexSet: MaskVertexSet<String> = MaskVertexSet(directed.vertexSet(), {v: String => true})

    @BeforeAll
    public func setUp() {
        testMaskedVertexSet = MaskVertexSet(directed.vertexSet(), {v: String => v == v1})
        directed.addVertex(v1);
        directed.addVertex(v2);
        directed.addVertex(v3);
        directed.addVertex(v4);

        e1 = directed.addEdge(v1, v2).getOrThrow()
    }

    @TestCase
    public func testContains() {
        @Assert(!testMaskedVertexSet.contains(v1))
        @Assert(testMaskedVertexSet.contains(v2))
        @Assert(!testMaskedVertexSet.contains(e1))
    }
     @TestCase
    public func testSize() {
        @Assert(3==testMaskedVertexSet.size)
    }
      @TestCase
    public func testIterator() {
        var it = testMaskedVertexSet.iterator()
        var next = it.next()
        @Assert(next.isSome())
        @Assert(v2 , next.getOrThrow())
        next = it.next()
        @Assert(next.isSome())
        @Assert(v3 , next.getOrThrow())
        next = it.next()
        @Assert(next.isSome())
        @Assert(v4 , next.getOrThrow())
        next = it.next()
        @Assert(next.isNone())
    }
    @TestCase
    public func testIsempty() {
        @Assert(!testMaskedVertexSet.isEmpty())
        testMaskedVertexSet = MaskVertexSet(directed.vertexSet(), {v: String => true})
        @Assert(testMaskedVertexSet.isEmpty())
    }
}
