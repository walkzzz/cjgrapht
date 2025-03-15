package cjgrapht.test.graph

import std.unittest.*
import std.unittest.testmacro.*
import cjgrapht.graph.*
import std.collection.*

@Test
public class AsUndirectedGraphTest {
    private var directed: Graph<String, DefaultEdge<String>> = unsafe { zeroValue<Graph<String, DefaultEdge<String>>>() }
    private var loop: ?DefaultEdge<String> = unsafe { zeroValue<DefaultEdge<String>>() }
    private var e12: ?DefaultEdge<String> = unsafe { zeroValue<DefaultEdge<String>>() }
    private var e23: ?DefaultEdge<String> = unsafe { zeroValue<DefaultEdge<String>>() }
    private var e24: ?DefaultEdge<String> = unsafe { zeroValue<DefaultEdge<String>>() }
    private var v1: String = "v1";
    private var v2: String = "v2";
    private var v3: String = "v3";
    private var v4: String = "v4";
    private var undirected: Graph<String, DefaultEdge<String>> = unsafe { zeroValue<Graph<String, DefaultEdge<String>>>() }

    @BeforeEach
    public func setUp() {
        directed = DefaultDirectedGraph<String, DefaultEdge<String>>({=> DefaultEdge<String>()})
        undirected = AsUndirectedGraph<String, DefaultEdge<String>>(directed)

        directed.addVertex(v1);
        directed.addVertex(v2);
        directed.addVertex(v3);
        directed.addVertex(v4);
        e12 = directed.addEdge(v1, v2)
        e23 = directed.addEdge(v2, v3)
        e24 = directed.addEdge(v2, v4)
        loop = directed.addEdge(v4, v4)
    }

    @TestCase
    public func testAddEdge(): Unit {
        try {
            undirected.addEdge(v3, v4);
            @Fail("Wrong!") // should not get here
        } catch (e: Exception) {
        }

        // TODO
        // assertEquals(
        //     "([v1, v2, v3, v4], [{v1,v2}, {v2,v3}, {v2,v4}, {v4,v4}])", undirected.toString());
    }

    @TestCase
    public func testAddVertex(): Unit {
        let v5: String = "v5";

        undirected.addVertex(v5);
        @Expect(undirected.containsVertex(v5))
        @Expect(directed.containsVertex(v5))
    }

    @TestCase
    public func testDegreeOf(): Unit {
        @Expect(1, undirected.degreeOf(v1))
        @Expect(3, undirected.degreeOf(v2))
        @Expect(1, undirected.degreeOf(v3))
        @Expect(3, undirected.degreeOf(v4))
    }

    @TestCase
    public func testEdgesOf(): Unit {
        @Expect(undirected.edgesOf(v1).contains(e12.getOrThrow()))
        @Expect(undirected.edgesOf(v2).containsAll([e12.getOrThrow(),e23.getOrThrow(),e24.getOrThrow()]))
        @Expect(undirected.edgesOf(v3).contains(e23.getOrThrow()))
        @Expect(undirected.edgesOf(v4).containsAll([e24.getOrThrow(),loop.getOrThrow()]))
    }

    @TestCase
    public func testInDegreeOf(): Unit {
        @Expect(1, undirected.inDegreeOf(v1))
        @Expect(3, undirected.inDegreeOf(v2))
        @Expect(1, undirected.inDegreeOf(v3))
        @Expect(3, undirected.inDegreeOf(v4))
    }

    @TestCase
    public func testIncomingEdgesOf(): Unit {
        @Expect(undirected.incomingEdgesOf(v1).contains(e12.getOrThrow()))
        @Expect(undirected.incomingEdgesOf(v2).containsAll([e12.getOrThrow(),e23.getOrThrow(),e24.getOrThrow()]))
        @Expect(undirected.incomingEdgesOf(v3).contains(e23.getOrThrow()))
        @Expect(undirected.incomingEdgesOf(v4).containsAll([e24.getOrThrow(),loop.getOrThrow()]))
    }

    @TestCase
    public func testOutDegreeOf(): Unit {
        @Expect(1, undirected.outDegreeOf(v1))
        @Expect(3, undirected.outDegreeOf(v2))
        @Expect(1, undirected.outDegreeOf(v3))
        @Expect(3, undirected.outDegreeOf(v4))
    }

    @TestCase
    public func testOutgoingEdgesOf(): Unit {
        @Expect(undirected.outgoingEdgesOf(v1).contains(e12.getOrThrow()))
        @Expect(undirected.outgoingEdgesOf(v2).containsAll([e12.getOrThrow(),e23.getOrThrow(),e24.getOrThrow()]))
        @Expect(undirected.outgoingEdgesOf(v3).contains(e23.getOrThrow()))
        @Expect(undirected.outgoingEdgesOf(v4).containsAll([e24.getOrThrow(),loop.getOrThrow()]))
    }

    @TestCase
    public func testGetAllEdges(): Unit {
        var edges: ?Set<DefaultEdge<String>> = undirected.getAllEdges(v3, v2);
        @Expect(1, edges.getOrThrow().size)
        @Expect(directed.getEdge(v2, v3), edges.getOrThrow().iterator().next())

        edges = undirected.getAllEdges(v4, v4)
        @Expect(1, edges.getOrThrow().size)
        @Expect(loop, edges.getOrThrow().iterator().next())
    }

    @TestCase
    public func testGetEdge(): Unit {
        @Expect(directed.getEdge(v1, v2), undirected.getEdge(v1, v2))
        @Expect(directed.getEdge(v1, v2), undirected.getEdge(v2, v1))

        @Expect(directed.getEdge(v4, v4), undirected.getEdge(v4, v4))
    }

    @TestCase
    public func testRemoveEdge(): Unit {
        undirected.removeEdge(loop.getOrThrow());
        @Expect(undirected.containsEdge(loop.getOrThrow()),false)
        @Expect(directed.containsEdge(loop.getOrThrow()),false)
    }

    @TestCase
    public func testRemoveVertex(): Unit {
        undirected.removeVertex(v4);
        @Expect(undirected.containsVertex(v4),false)
        @Expect(directed.containsVertex(v4),false)
    }

    // TODO
    // @TestCase
    // public func testToString():Unit
    // {
    //     @Expect(
    //         "([v1, v2, v3, v4], [(v1,v2), (v2,v3), (v2,v4), (v4,v4)])", directed.toString());
    //     @Expect(
    //         "([v1, v2, v3, v4], [{v1,v2}, {v2,v3}, {v2,v4}, {v4,v4}])", undirected.toString());
    // }
}
