package cjgrapht.test.graph

import cjgrapht.generate.*
import cjgrapht.graph.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class GraphWalkTest {
    @TestCase
    public func testInvalidPath1(): Unit {
        let graph: Graph<Int64, DefaultEdge<String>> = Pseudograph<Int64, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        graph.addVertex(0)

        graph.addEdge(0, 0)

        @AssertThrows[IllegalArgumentException]({
            // Invalid: the path's edgeList should contain the edge (0,0)
            GraphWalk<Int64, DefaultEdge<String>>(graph, 0, 0, ArrayList<Int64>([0, 0]), ArrayList<DefaultEdge<String>>(), 0.0)
        })
    }

    @TestCase
    public func testInvalidPath2(): Unit {
        let graph: Graph<Int64, DefaultEdge<String>> = Pseudograph<Int64, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        graph.addVertex(0)

        @AssertThrows[IllegalArgumentException]({
            // Invalid: the path's vertexList and edgeList cannot both be empty
            GraphWalk<Int64, DefaultEdge<String>>(graph, 0, 0, ArrayList<Int64>(), ArrayList<DefaultEdge<String>>(), 0.0)
        })
    }

    @TestCase
    public func testInvalidPath3(): Unit {
        let graph: Graph<Int64, DefaultEdge<String>> = SimpleGraph<Int64, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        graph.addVertex(0)

        let gw = GraphWalk<Int64, DefaultEdge<String>>(graph, 0, 0, ArrayList<Int64>([0, 0]), None, 0.0)
        @AssertThrows[InvalidGraphWalkException]({
            // Invalid: The graph does not contain a self loop from 0 to 0.
            gw.verify()
        })
    }

    @TestCase
    public func testInvalidPath4(): Unit {
        let graph: Graph<Int64, DefaultEdge<String>> = SimpleGraph<Int64, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        Graphs.addAllVertices(graph, ArrayList<Int64>([0, 1, 2, 3]))

        let e1 = graph.addEdge(0, 1)
        graph.addEdge(1, 2)
        graph.addEdge(2, 3)

        let gw = GraphWalk<Int64, DefaultEdge<String>>(graph, 0, 2, ArrayList<Int64>([0, 1, 3, 2]), None, 0.0)
        @AssertThrows[InvalidGraphWalkException]({
            // Invalid: The graph does not contain an edge from 1 to 3
            gw.verify()
        })
    }

    @TestCase
    public func testInvalidPath5(): Unit {
        let graph: Graph<Int64, DefaultEdge<String>> = SimpleGraph<Int64, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        Graphs.addAllVertices(graph, ArrayList<Int64>([0, 1, 2, 3]))

        let e1: DefaultEdge<String> = graph.addEdge(0, 1).getOrThrow()
        graph.addEdge(1, 2)
        let e2: DefaultEdge<String> = graph.addEdge(2, 3).getOrThrow()

        let gw = GraphWalk<Int64, DefaultEdge<String>>(graph, 0, 2, None, ArrayList<DefaultEdge<String>>([e1, e2]), 0.0)
        @AssertThrows[InvalidGraphWalkException]({
            // Invalid: the path jumps from vertex 1 to vertex 2 (edge (1,2) is skipped)
            gw.verify()
        })
    }

    @TestCase
    public func testValidPaths(): Unit {
        let graph: Graph<Int64, DefaultEdge<String>> = SimpleGraph<Int64, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        graph.addVertex(0)

        // empty path
        let gw1 = GraphWalk<Int64, DefaultEdge<String>>(graph, None, None, ArrayList<Int64>(),
            ArrayList<DefaultEdge<String>>(), 0.0)
        gw1.verify()
        let gw2 = GraphWalk<Int64, DefaultEdge<String>>(graph, None, None, None, ArrayList<DefaultEdge<String>>(), 0.0)
        gw2.verify()
        let gw3 = GraphWalk<Int64, DefaultEdge<String>>(graph, None, None, ArrayList<Int64>(), None, 0.0)
        gw3.verify()

        // singleton path
        let gw4 = GraphWalk<Int64, DefaultEdge<String>>(graph, 0, 0, ArrayList<Int64>([0]),
            ArrayList<DefaultEdge<String>>(), 0.0)
        gw4.verify()
        let gw5 = GraphWalk<Int64, DefaultEdge<String>>(graph, ArrayList<Int64>([0]), 0.0)
        gw5.verify()
    }

    @TestCase
    public func testEmptyPath(): Unit {
        let graph: Graph<Int64, DefaultEdge<String>> = SimpleGraph<Int64, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        let paths = ArrayList<GraphWalk<Int64, DefaultEdge<String>>>()
        paths.append(GraphWalk<Int64, DefaultEdge<String>>(graph, None, None, ArrayList<DefaultEdge<String>>(), 0.0))
        paths.append(GraphWalk<Int64, DefaultEdge<String>>(graph, ArrayList<Int64>(), 0.0))

        for (path in paths) {
            @Expect(0, path.getLength())
            @Expect(ArrayList<Int64>(), path.getVertexList())
            @Expect(ArrayList<DefaultEdge<String>>(), path.getEdgeList())
            @Expect(path.isEmpty())

            let emptyWalk = GraphWalk<Int64, DefaultEdge<String>>.emptyWalk(graph)
            @Expect(emptyWalk == path)
        }
    }

    @TestCase
    public func testNonSimplePath(): Unit {
        let completeGraphGenerator: CompleteGraphGenerator<Int, DefaultEdge<String>> = CompleteGraphGenerator<Int, DefaultEdge<String>>(
            5)
        let completeGraph: Graph<Int, DefaultEdge<String>> = SimpleDirectedGraph<Int, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(), SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        completeGraphGenerator.generateGraph(completeGraph)

        let vertexList = ArrayList<Int>([0, 1, 2, 3, 2, 3, 4])
        let edgeList = ArrayList<DefaultEdge<String>>()

        for (i in 0..(vertexList.size - 1)) {
            edgeList.append(completeGraph.getEdge(vertexList[i], vertexList[i + 1]).getOrThrow())
        }

        let p1 = GraphWalk<Int64, DefaultEdge<String>>(completeGraph, 0, 4, edgeList, 10.0)
        @Expect(0, p1.getStartVertex())
        @Expect(4, p1.getEndVertex())
        @Expect(vertexList, p1.getVertexList())
        @Expect(edgeList.size, p1.getLength())
        @Expect(10.0+0.0000000001 >= p1.getWeight())
        @Expect(10.0-0.0000000001 <= p1.getWeight())

        let p2 = GraphWalk<Int64, DefaultEdge<String>>(completeGraph, vertexList, 10.0)
        @Expect(0, p2.getStartVertex())
        @Expect(4, p2.getEndVertex())
        @Expect(edgeList, p2.getEdgeList())
        @Expect(edgeList.size, p2.getLength())
        @Expect(10.0-0.0000000001 <= p2.getWeight())
        @Expect(10.0+0.0000000001 >= p2.getWeight())
    }

    @TestCase
    public func testReversePathUndirected(): Unit {
        let graph: Graph<Int64, DefaultWeightedEdge<String>> = SimpleWeightedGraph<Int64, DefaultWeightedEdge<String>>(
            {=> DefaultWeightedEdge<String>()})
        Graphs.addAllVertices(graph, [0, 1, 2, 3])

        let e1: DefaultWeightedEdge<String> = Graphs.addEdge(graph, 0, 1, 2.0).getOrThrow()
        let e2: DefaultWeightedEdge<String> = Graphs.addEdge(graph, 1, 2, 3.0).getOrThrow()
        let e3: DefaultWeightedEdge<String> = Graphs.addEdge(graph, 2, 3, 4.0).getOrThrow()

        let gw1: GraphWalk<Int64, DefaultWeightedEdge<String>> = GraphWalk<Int64, DefaultWeightedEdge<String>>(graph, 0,
            3, ArrayList<Int64>([0, 1, 2, 3]), None, 9.0)
        let gw2: GraphWalk<Int64, DefaultWeightedEdge<String>> = GraphWalk<Int64, DefaultWeightedEdge<String>>(graph, 0,
            3, None, ArrayList<DefaultWeightedEdge<String>>([e1, e2, e3]), 9.0)

        let rev1: GraphWalk<Int64, DefaultWeightedEdge<String>> = gw1.reverse({_ => gw1.getWeight()})
        rev1.verify()
        let rev2: GraphWalk<Int64, DefaultWeightedEdge<String>> = gw2.reverse({_ => gw2.getWeight()})
        rev2.verify()

        let revPath: GraphWalk<Int64, DefaultWeightedEdge<String>> = GraphWalk<Int64, DefaultWeightedEdge<String>>(
            graph, 3, 0, None, ArrayList<DefaultWeightedEdge<String>>([e3, e2, e1]), 9.0)

        @Expect(revPath.equals(rev1))
        @Expect(revPath.equals(rev2))
        gw1.reverse()
        @Expect(9.0, gw1.getWeight())

        gw2.reverse()
        @Expect(9.0, gw2.getWeight())
    }

    @TestCase
    public func testReverseInvalidPathDirected(): Unit {
        let graph: Graph<Int64, DefaultEdge<String>> = SimpleDirectedGraph<Int64, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        Graphs.addAllVertices(graph, [0, 1, 2, 3])

        graph.addEdge(0, 1)
        graph.addEdge(1, 2)
        graph.addEdge(2, 3)

        let gw1: GraphWalk<Int64, DefaultEdge<String>> = GraphWalk<Int64, DefaultEdge<String>>(graph, 0, 3,
            ArrayList<Int64>([0, 1, 2, 3]), None, 0.0)

        // Walk cannot be reversed since reverse arcs do not exist
        @AssertThrows[InvalidGraphWalkException]({
            gw1.reverse({gw => gw.edgeList.getOrThrow() |> map {p: DefaultEdge<String> => gw.graph.getEdgeWeight(p)} |> fold (0.0) {p, q => p + q}})
        })
    }

    @TestCase
    public func testReversePathDirected(): Unit {
        let graph: Graph<Int64, DefaultWeightedEdge<String>> = SimpleDirectedWeightedGraph<Int64, DefaultWeightedEdge<String>>(
            {=> DefaultWeightedEdge<String>()});
        Graphs.addAllVertices(graph, [0, 1, 2, 3]);
        graph.addVertex(0);
        Graphs.addEdge(graph, 0, 1, 1.0);
        Graphs.addEdge(graph, 1, 2, 2.0);
        Graphs.addEdge(graph, 2, 3, 3.0);

        let e1: DefaultWeightedEdge<String> = Graphs.addEdge(graph, 3, 2, 4.0).getOrThrow();
        let e2: DefaultWeightedEdge<String> = Graphs.addEdge(graph, 2, 1, 5.0).getOrThrow();
        let e3: DefaultWeightedEdge<String> = Graphs.addEdge(graph, 1, 0, 6.0).getOrThrow();
        let gw1: GraphWalk<Int64, DefaultWeightedEdge<String>> = GraphWalk<Int64, DefaultWeightedEdge<String>>(
            graph, 0, 3, ArrayList<Int64>([0, 1, 2, 3]), None, 0.0);
        let rev1: GraphWalk<Int64, DefaultWeightedEdge<String>>;
        @AssertThrows[InvalidGraphWalkException]({
            rev1 = gw1.reverse({gw => gw.edgeList.getOrThrow() |> map {p: DefaultWeightedEdge<String> => gw1.graph.getEdgeWeight(p)} |> fold (0.0) {p, q => p + q}});
        })
        rev1.verify();
        let revPath: GraphWalk<Int64, DefaultWeightedEdge<String>> = GraphWalk<Int64, DefaultWeightedEdge<String>>(
            graph, 3, 0, None, ArrayList<DefaultWeightedEdge<String>>([e1, e2, e3]), 15.0);

        @Expect(revPath.equals(rev1))
        @Expect(15.0, rev1.getWeight())

        let rev2: GraphWalk<Int64, DefaultWeightedEdge<String>> = gw1.reverse();
        @Expect(15.0, rev2.getWeight())
    }

    @TestCase
    public func testIllegalConcatPath1(): Unit {
        let graph: Graph<Int64, DefaultEdge<String>> = SimpleDirectedWeightedGraph<Int64, DefaultEdge<String>>(
            {=> DefaultEdge<String>()});
        graph.addVertex(0);
        let gw1: GraphWalk<Int64, DefaultEdge<String>> = GraphWalk.emptyWalk(graph);
        let gw2: GraphWalk<Int64, DefaultEdge<String>> = GraphWalk.singletonWalk(graph, 0, 10.0);
        gw1.concat(gw2, {gw => gw1.getWeight() + gw2.getWeight()})
    }

    @TestCase
    public func testIllegalConcatPath2(): Unit {
        let graph: Graph<Int64, DefaultEdge<String>> = SimpleDirectedWeightedGraph<Int64, DefaultEdge<String>>(
            {=> DefaultEdge<String>()});
        graph.addVertex(0);
        graph.addVertex(1);
        let gw1: GraphWalk<Int64, DefaultEdge<String>> = GraphWalk.singletonWalk(graph, 0, 10.0);
        let gw2: GraphWalk<Int64, DefaultEdge<String>> = GraphWalk.singletonWalk(graph, 0, 12.0);
        gw1.concat(gw2, {gw => gw1.getWeight() + gw2.getWeight()})
    }

    @TestCase
    public func testConcatPath1(): Unit {
        let graph: Graph<Int64, DefaultEdge<String>> = SimpleDirectedWeightedGraph<Int64, DefaultEdge<String>>(
            {=> DefaultEdge<String>()});
        Graphs.addAllVertices(graph, [0, 1, 2, 3]);
        graph.addEdge(0, 1);
        graph.addEdge(1, 2);
        let e3: DefaultEdge<String> = graph.addEdge(2, 3).getOrThrow();
        let e4: DefaultEdge<String> = graph.addEdge(3, 1).getOrThrow();
        let gw1: GraphWalk<Int64, DefaultEdge<String>> = GraphWalk<Int64, DefaultEdge<String>>(graph, 0, 2, 
            ArrayList<Int64>([0, 1, 2]), None, 5.0);
        let gw2: GraphWalk<Int64, DefaultEdge<String>> = GraphWalk<Int64, DefaultEdge<String>>(graph, 2, 1, 
            None, ArrayList<DefaultEdge<String>>([e3, e4]), 7.0);
        let gw3: GraphWalk<Int64, DefaultEdge<String>> = 
            gw1.concat(gw2, {gw => gw1.getWeight() + gw2.getWeight()})
        gw3.verify();

        let expected: GraphWalk<Int64, DefaultEdge<String>> = GraphWalk<Int64, DefaultEdge<String>>(graph, 0, 1, 
            ArrayList<Int64>([0, 1, 2, 3, 1]), None, 12.0);
        
        @Expect(expected.equals(gw3))
        @Expect(12.0, gw3.getWeight())
    }

    @TestCase
    public func testConcatPathWithSingleton(): Unit {
        let graph: Graph<Int64, DefaultEdge<String>> = SimpleDirectedWeightedGraph<Int64, DefaultEdge<String>>(
            {=> DefaultEdge<String>()});
            Graphs.addAllVertices(graph, [0, 1]);
        graph.addEdge(0, 1);
        let gw1: GraphWalk<Int64, DefaultEdge<String>> = GraphWalk<Int64, DefaultEdge<String>>(graph, 0, 1, 
            ArrayList<Int64>([0, 1]), None, 5.0);
        let gw2: GraphWalk<Int64, DefaultEdge<String>> = GraphWalk.singletonWalk(graph, 1, 10.0);
        let gw3: GraphWalk<Int64, DefaultEdge<String>> = 
            gw1.concat(gw2, {gw => gw1.getWeight() + gw2.getWeight()})
        gw1.concat(gw2, {gw => gw1.getWeight() + gw2.getWeight()})
        gw3.verify();
        // Concatenation with singleton shouldn't result in a different path.
        @Expect(gw1.equals(gw3))
    }

    @TestCase
    public func testFirstEmptyWalkEquality(): Unit {
        let graph1: SimpleGraph<Int, DefaultEdge<Int>> = SimpleGraph<Int, DefaultEdge<Int>>({=> DefaultEdge<Int>()})

        let gw1: GraphWalk<Int, DefaultEdge<Int>> = GraphWalk.emptyWalk(graph1)

        let graph2: SimpleGraph<Int, DefaultEdge<Int>> = SimpleGraph<Int, DefaultEdge<Int>>({=> DefaultEdge<Int>()})
        graph2.addVertex(0)
        let gw2: GraphWalk<Int, DefaultEdge<Int>> = GraphWalk.singletonWalk(graph2, 0)

        @Expect(gw1 != gw2)
    }

    @TestCase
    public func testHashCode_Empty(): Unit {
        let graph: Graph<Int64, DefaultEdge<String>> = SimpleGraph<Int64, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        graph.addVertex(0)

        // empty path
        let gw1 = GraphWalk<Int64, DefaultEdge<String>>(graph, None, None, ArrayList<Int64>(),
            ArrayList<DefaultEdge<String>>(), 0.0)
        @Expect(gw1.hashCode(),1)
    }

    @TestCase
    public func testHashCode_01(): Unit {
        let graph1 = SimpleDirectedWeightedGraph<Int64, DefaultEdge<String>>({=> DefaultEdge<String>()})

        Graphs.addAllVertices(graph1, ArrayList<Int>([0, 1, 2]))
        graph1.addEdge(0, 1)
        graph1.addEdge(1, 2)

        let gw1 = GraphWalk<Int64, DefaultEdge<String>>(graph1, 0, 2, ArrayList<Int>([0, 1, 2]), None, 5.0)
        let gw2 = GraphWalk<Int64, DefaultEdge<String>>(graph1, 0, 2, ArrayList<Int>([0, 1, 2]), None, 5.0)
        @Expect(gw1.hashCode() == gw2.hashCode())

        let graph2 = SimpleDirectedWeightedGraph<Int64, DefaultEdge<String>>({=> DefaultEdge<String>()})

        Graphs.addAllVertices(graph2, ArrayList<Int>([0, 1]))
        graph2.addEdge(0, 1)

        let gw3 = GraphWalk<Int64, DefaultEdge<String>>(graph2, 0, 1, ArrayList<Int>([0, 1]), None, 2.0)
        @Expect(gw1.hashCode() != gw3.hashCode())
    }

    @TestCase
    public func testHashCode_02(): Unit {
        let graph1 = SimpleDirectedWeightedGraph<Int64, DefaultEdge<String>>({=> DefaultEdge<String>()})

        Graphs.addAllVertices(graph1, ArrayList<Int>([0, 1, 2, 3]))
        graph1.addEdge(0, 1)
        graph1.addEdge(1, 2)
        let e3 = graph1.addEdge(2, 3).getOrThrow()
        let e4 = graph1.addEdge(3, 1).getOrThrow()

        let gw1 = GraphWalk<Int64, DefaultEdge<String>>(graph1, 2, 1, None, ArrayList([e3, e4]), 7.0)
        let gw2 = GraphWalk<Int64, DefaultEdge<String>>(graph1, 2, 1, None, ArrayList([e3, e4]), 7.0)
        @Expect(gw1.hashCode() == gw2.hashCode())

        let graph2 = SimpleDirectedWeightedGraph<Int64, DefaultEdge<String>>({=> DefaultEdge<String>()})
        graph1.addEdge(0, 3)

        let gw3 = GraphWalk<Int64, DefaultEdge<String>>(graph1, 2, 1, None, ArrayList([e3]), 7.0)
        @Expect(gw1.hashCode() != gw3.hashCode())
    }
}
