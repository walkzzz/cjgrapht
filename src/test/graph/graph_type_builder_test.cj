package cjgrapht.test.graph

import std.unittest.*
import std.unittest.testmacro.*
import cjgrapht.graph.*
import std.collection.*

@Test
public class GraphTypeBuilderTest {
    @TestCase
    public func TestGraphTypeBuilder(): Unit {
        var graph: Graph<Int64, DefaultEdge<String>> = GraphTypeBuilder<Int64, DefaultEdge<String>>
            .unDirected<Int64, DefaultEdge<String>>()
            .allowingMultipleEdges(true)
            .allowingSelfLoops(true)
            .edgeClass({=> DefaultEdge<String>()})
            .buildGraph()

        @Expect(true, graph.getType().isUndirected())
        @Expect(true, graph.getType().isAllowingMultipleEdges())
    }
    @TestCase
    public func TestGraphTypeBuilderWithVertexClass(): Unit {
        var graph: Graph<Int64, DefaultEdge<String>> = GraphTypeBuilder<Int64, DefaultEdge<String>>
            .directed<Int64, DefaultEdge<String>>()
            .allowingMultipleEdges(true)
            .allowingSelfLoops(true)
            .vertexClass({=> 1})
            .edgeClass({=> DefaultEdge<String>()})
            .buildGraph()

        @Expect(true, graph.getType().isDirected())
        @Expect(true, graph.getType().isAllowingMultipleEdges())
        @Expect(true, graph.getType().isAllowingSelfLoops())
    }
    @TestCase
    public func testGraphTypeBuilderUndirected(): Unit {
        var graph: Graph<Int64, DefaultEdge<String>> = GraphTypeBuilder<Int64, DefaultEdge<String>>
            .unDirected<Int64, DefaultEdge<String>>()
            .allowingMultipleEdges(true)
            .allowingSelfLoops(true)
            .edgeClass({=> DefaultEdge<String>()})
            .buildGraph()

        @Expect(true, graph.getType().isUndirected())
        @Expect(true, graph.getType().isAllowingMultipleEdges())
        @Expect(true, graph.getType().isAllowingSelfLoops())
    }
    @TestCase
    public func testGraphTypeBuilderFromGraph(): Unit {
        var graph: Graph<Int64, DefaultEdge<String>> = Pseudograph<Int64, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        var graph1: Graph<Int64, DefaultEdge<String>> = GraphTypeBuilder<Int64, DefaultEdge<String>>
            .forGraph<Int64, DefaultEdge<String>>(graph)
            .buildGraph()

        @Expect(true, graph1.getType().isUndirected())
        @Expect(true, graph1.getType().isAllowingMultipleEdges())
        @Expect(true, graph1.getType().isAllowingSelfLoops())
        @Expect(true, (graph.getEdgeSupplier().getOrThrow()().toString()==graph1.getEdgeSupplier().getOrThrow()().toString()))
    }
}
