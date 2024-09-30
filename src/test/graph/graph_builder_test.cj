package cjgrapht.test.graph

import std.unittest.*
import std.unittest.testmacro.*
import cjgrapht.graph.*

@Test
public class GraphBuilderTest {
    private var v1: String = "v1";
    private var v2: String = "v2";
    private var v3: String = "v3";
    private var v4: String = "v4";
    private var v5: String = "v5";
    private var v6: String = "v6";
    private var v7: String = "v7";
    private var v8: String = "v8";

    @TestCase
    public func testAddVertex(): Unit {
        var g: Graph<String, DefaultEdge<String>> = GraphBuilder<String, DefaultEdge<String>, Graph<String, DefaultEdge<String>>>(
            DefaultDirectedGraph<String, DefaultEdge<String>>({=> DefaultEdge<String>()})).addVertex(v1).addVertices(v2,
            v3).build();

        @Expect(3, g.vertexSet().size)
        @Expect(0, g.edgeSet().size)
        @Expect(g.vertexSet().containsAll([v1,v2,v3]))
    }

    @TestCase
    public func testAddEdge(): Unit {
        var e1 = DefaultWeightedEdge<String>();
        var e2 = DefaultWeightedEdge<String>();
        var g: Graph<String, DefaultWeightedEdge<String>> = GraphBuilder<String, DefaultWeightedEdge<String>, Graph<String,
                DefaultWeightedEdge<String>>>(
            DefaultDirectedWeightedGraph<String, DefaultWeightedEdge<String>>({=> DefaultWeightedEdge<String>()})).
            addEdge(v1, v2).addEdgeChain(v3, v4, v5, v6).addEdge(v7, v8, 10.0).addEdge(v1, v7, e1).addEdge(v1, v8, e2,
            42.0).buildAsUnmodifiable();

        @Expect(8, g.vertexSet().size)
        @Expect(7, g.edgeSet().size)
        @Expect(g.vertexSet().containsAll([v1, v2, v3, v4, v5, v6, v7, v8]))
        @Expect(g.containsEdge(v1, v2))
        @Expect(g.containsEdge(v3, v4))
        @Expect(g.containsEdge(v4, v5))
        @Expect(g.containsEdge(v5, v6))
        @Expect(g.containsEdge(v7, v8))
        @Expect(g.containsEdge(v1, v7))
        @Expect(g.containsEdge(v1, v8))
        @Expect(e1, g.getEdge(v1, v7))
        @Expect(e2, g.getEdge(v1, v8))
        @Expect(10.0, g.getEdgeWeight(g.getEdge(v7, v8).getOrThrow()))
        @Expect(42.0, g.getEdgeWeight(g.getEdge(v1, v8).getOrThrow()))
    }

    @TestCase
    public func testAddGraph(): Unit {
        var g1: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>.createBuilder(
            {=> DefaultEdge<String>()}).addVertex(v1).addEdge(v2, v3).buildAsUnmodifiable();

        var g2: Graph<String, DefaultEdge<String>> = GraphBuilder<String, DefaultEdge<String>, Graph<String, DefaultEdge<String>>>(
            DefaultDirectedGraph<String, DefaultEdge<String>>({=> DefaultEdge<String>()})).addGraph(g1).addEdge(v1, v4).
            build();

        @Expect(4, g2.vertexSet().size)
        @Expect(2, g2.edgeSet().size)
        @Expect(g2.vertexSet().containsAll([v1, v2, v3, v3]))
        @Expect(g2.containsEdge(v2, v3))
        @Expect(g2.containsEdge(v1, v4))
    }

    @TestCase
    public func testRemoveVertex(): Unit {
        var g1: Graph<String, DefaultEdge<String>> = GraphBuilder<String, DefaultEdge<String>, Graph<String, DefaultEdge<String>>>(
            DefaultDirectedGraph<String, DefaultEdge<String>>({=> DefaultEdge<String>()})).addEdge(v1, v3).addEdgeChain(
            v2, v3, v4, v5).buildAsUnmodifiable();

        var g2: Graph<String, DefaultEdge<String>> = GraphBuilder<String, DefaultEdge<String>, Graph<String, DefaultEdge<String>>>(
            DefaultDirectedGraph<String, DefaultEdge<String>>({=> DefaultEdge<String>()})).addGraph(g1).removeVertex(v2).
            removeVertices(v4, v5).build();
        @Expect(5, g1.vertexSet().size);
        @Expect(2, g2.vertexSet().size)
        @Expect(1, g2.edgeSet().size)
        @Expect(g2.vertexSet().containsAll([v1,v3]))
        @Expect(g2.containsEdge(v1, v3))
    }

    @TestCase
    public func testRemoveEdge(): Unit {
        var e = DefaultEdge<String>();

        var g1: Graph<String, DefaultEdge<String>> = GraphBuilder<String, DefaultEdge<String>, Graph<String, DefaultEdge<String>>>(
            DefaultDirectedGraph<String, DefaultEdge<String>>({=> DefaultEdge<String>()})).addEdgeChain(v1, v2, v3, v4).
            addEdge(v1, v4, e).buildAsUnmodifiable();

        var g2: Graph<String, DefaultEdge<String>> = GraphBuilder<String, DefaultEdge<String>, Graph<String, DefaultEdge<String>>>(
            DefaultDirectedGraph<String, DefaultEdge<String>>({=> DefaultEdge<String>()})).addGraph(g1).removeEdge(v2,
            v3).removeEdge(e).build();

        @Expect(4, g2.vertexSet().size)
        @Expect(2, g2.edgeSet().size)
        @Expect(g2.vertexSet().containsAll([v1, v2, v3, v4]))
        @Expect(g2.containsEdge(v1, v2))
        @Expect(g2.containsEdge(v3, v4))
    }

    @TestCase
    public func testAddVertexPseudograph(): Unit {
        var g: Pseudograph<String, DefaultEdge<String>> = Pseudograph<String, DefaultEdge<String>>.createBuilder(
            {=> DefaultEdge<String>()}).addVertex(v1).build();

        @Expect(1, g.vertexSet().size)
        @Expect(0, g.edgeSet().size)
        @Expect(g.vertexSet().containsAll([v1]))
    }
}
