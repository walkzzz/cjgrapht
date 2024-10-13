package cjgrapht.test.graph

import std.unittest.*
import std.unittest.testmacro.*
import cjgrapht.graph.*
import std.collection.*

@Test
public class GraphWalkTest {
    @TestCase
    public func testInvalidPath1(): Unit {
        var graph: Graph<Int64, DefaultEdge<String>> = Pseudograph<Int64, DefaultEdge<String>>(
            {=> DefaultEdge<String>()});
        graph.addVertex(0);
        graph.addEdge(0, 0);
        @AssertThrows[IllegalArgumentException]({
            // Invalid: the path's edgeList should contain the edge (0,0)
            GraphWalk<Int64, DefaultEdge<String>>(graph, 0, 0, ArrayList<Int64>([0, 0]), ArrayList<DefaultEdge<String>>(), 0.0);
        })
    }

    @TestCase
    public func testInvalidPath2(): Unit {
        var graph: Graph<Int64, DefaultEdge<String>> = Pseudograph<Int64, DefaultEdge<String>>(
            {=> DefaultEdge<String>()});
        graph.addVertex(0);
        @AssertThrows[IllegalArgumentException]({
            // Invalid: the path's vertexList and edgeList cannot both be empty
            GraphWalk<Int64, DefaultEdge<String>>(graph, 0, 0, ArrayList<Int64>(), ArrayList<DefaultEdge<String>>(), 0.0);
        })
    }

    @TestCase
    public func testInvalidPath3(): Unit {
        var graph: Graph<Int64, DefaultEdge<String>> = SimpleGraph<Int64, DefaultEdge<String>>(
            {=> DefaultEdge<String>()});
        graph.addVertex(0);
        var gw = GraphWalk<Int64, DefaultEdge<String>>(graph, 0, 0, ArrayList<Int64>([0, 0]), None, 0.0);
        @AssertThrows[InvalidGraphWalkException]({
            // Invalid: The graph does not contain a self loop from 0 to 0.
            gw.verify();
        })
    }

    @TestCase
    public func testInvalidPath4(): Unit {
        var graph: Graph<Int64, DefaultEdge<String>> = SimpleGraph<Int64, DefaultEdge<String>>(
            {=> DefaultEdge<String>()});
        Graphs.addAllVertices(graph, ArrayList<Int64>([0, 1, 2, 3]));
        graph.addEdge(0, 1);
        graph.addEdge(1, 2);
        graph.addEdge(2, 3);
        var gw = GraphWalk<Int64, DefaultEdge<String>>(graph, 0, 2, ArrayList<Int64>([0, 1, 3, 2]), None, 0.0);
        @AssertThrows[InvalidGraphWalkException]({
            // Invalid: The graph does not contain an edge from 1 to 3
            gw.verify();
        })
    }

    @TestCase
    public func testInvalidPath5(): Unit {
        var graph: Graph<Int64, DefaultEdge<String>> = SimpleGraph<Int64, DefaultEdge<String>>(
            {=> DefaultEdge<String>()});
        Graphs.addAllVertices(graph, ArrayList<Int64>([0, 1, 2, 3]));
        var e1: DefaultEdge<String> = graph.addEdge(0, 1).getOrThrow();
        graph.addEdge(1, 2);
        var e2: DefaultEdge<String> = graph.addEdge(2, 3).getOrThrow();
        var gw = GraphWalk<Int64, DefaultEdge<String>>(graph, 0, 2, None, ArrayList<DefaultEdge<String>>([e1, e2]), 0.0);
        @AssertThrows[InvalidGraphWalkException]({
            // Invalid: the path jumps from vertex 1 to vertex 2 (edge (1,2) is skipped)
            gw.verify();
        })
    }

    @TestCase
    public func testValidPaths(): Unit {
        var graph: Graph<Int64, DefaultEdge<String>> = SimpleGraph<Int64, DefaultEdge<String>>(
            {=> DefaultEdge<String>()});
        graph.addVertex(0);
        // empty path
        var gw1 = GraphWalk<Int64, DefaultEdge<String>>(graph, None, None, ArrayList<Int64>(),
            ArrayList<DefaultEdge<String>>(), 0.0);
        gw1.verify();
        var gw2 = GraphWalk<Int64, DefaultEdge<String>>(graph, None, None, None, ArrayList<DefaultEdge<String>>(), 0.0);
        gw2.verify();
        var gw3 = GraphWalk<Int64, DefaultEdge<String>>(graph, None, None, ArrayList<Int64>(), None, 0.0);
        gw3.verify();

        // singleton path
        var gw4 = GraphWalk<Int64, DefaultEdge<String>>(graph, 0, 0, ArrayList<Int64>([0]),
            ArrayList<DefaultEdge<String>>(), 0.0);
        gw4.verify();
        var gw5 = GraphWalk<Int64, DefaultEdge<String>>(graph, ArrayList<Int64>([0]), 0.0);
        gw5.verify();
    }
    
    @TestCase
    public func testEmptyPath(): Unit {
        var graph: Graph<Int64, DefaultEdge<String>> = SimpleGraph<Int64, DefaultEdge<String>>(
            {=> DefaultEdge<String>()});
        var paths = ArrayList<GraphWalk<Int64, DefaultEdge<String>>>();
        paths.append(GraphWalk<Int64, DefaultEdge<String>>(graph, None, None, ArrayList<DefaultEdge<String>>(), 0.0));
        paths.append(GraphWalk<Int64, DefaultEdge<String>>(graph, ArrayList<Int64>(), 0.0));
        for (path in paths) {
            @Expect(0, path.getLength())
            @Expect(ArrayList<Int64>(), path.getVertexList())
            @Expect(ArrayList<DefaultEdge<String>>(), path.getEdgeList())
            @Expect(path.isEmpty())
            var emptyWalk = GraphWalk<Int64, DefaultEdge<String>>.emptyWalk(graph)
            //@Expect(refEq(emptyWalk, path))
        }
    }
}
