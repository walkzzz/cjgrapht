package cjgrapht.test.alg.cycle

import cjgrapht.alg.cycle.*
import cjgrapht.graph.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class CyclesTest {
    @TestCase
    public func testUndirected1(): Unit {
        let graph: Graph<Int64, DefaultEdge<Int64>> = SimpleGraph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})

        let cycle: ArrayList<DefaultEdge<Int64>> = ArrayList<DefaultEdge<Int64>>()

        cycle.append(Graphs.addEdgeWithVertices(graph, 0, 1).getOrThrow())
        cycle.append(Graphs.addEdgeWithVertices(graph, 1, 2).getOrThrow())
        cycle.append(Graphs.addEdgeWithVertices(graph, 2, 0).getOrThrow())

        let graphPath: GraphPath<Int64, DefaultEdge<Int64>> = Cycles.simpleCycleToGraphPath(graph, cycle)
        @Expect(graphPath.getStartVertex(), graphPath.getEndVertex())
        assertUndirectedCycle(graphPath.getGraph(), graphPath.getEdgeList())
    }

    @TestCase
    public func testUndirected2(): Unit {
        let graph: Graph<Int64, DefaultEdge<Int64>> = SimpleGraph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
        let cycle: ArrayList<DefaultEdge<Int64>> = ArrayList()
        cycle.append(Graphs.addEdgeWithVertices(graph, 1, 2).getOrThrow())
        cycle.append(Graphs.addEdgeWithVertices(graph, 3, 4).getOrThrow())
        cycle.append(Graphs.addEdgeWithVertices(graph, 0, 1).getOrThrow())
        cycle.append(Graphs.addEdgeWithVertices(graph, 4, 5).getOrThrow())
        cycle.append(Graphs.addEdgeWithVertices(graph, 5, 0).getOrThrow())
        cycle.append(Graphs.addEdgeWithVertices(graph, 2, 3).getOrThrow())
        Graphs.addEdgeWithVertices(graph, 5, 6)
        Graphs.addEdgeWithVertices(graph, 6, 7)

        let graphPath: GraphPath<Int64, DefaultEdge<Int64>> = Cycles.simpleCycleToGraphPath(graph, cycle)
        @Expect(graphPath.getStartVertex(), graphPath.getEndVertex())
        assertUndirectedCycle(graphPath.getGraph(), graphPath.getEdgeList())
    }

    @TestCase
    public func testSelfLoop1(): Unit {
        let graph: Graph<Int64, DefaultEdge<Int64>> = Pseudograph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
        let cycle: ArrayList<DefaultEdge<Int64>> = ArrayList()
        cycle.append(Graphs.addEdgeWithVertices(graph, 0, 0).getOrThrow())

        let graphPath: GraphPath<Int64, DefaultEdge<Int64>> = Cycles.simpleCycleToGraphPath(graph, cycle)

        @Expect(graphPath.getStartVertex(), graphPath.getEndVertex())
        assertUndirectedCycle(graphPath.getGraph(), graphPath.getEdgeList())
    }

    @TestCase
    public func testDirected1(): Unit {
        let graph: Graph<Int64, DefaultEdge<Int64>> = DirectedPseudograph<Int64, DefaultEdge<Int64>>(
            {=> DefaultEdge<Int64>()})
        let cycle: ArrayList<DefaultEdge<Int64>> = ArrayList()
        cycle.append(Graphs.addEdgeWithVertices(graph, 0, 1).getOrThrow())
        cycle.append(Graphs.addEdgeWithVertices(graph, 3, 2).getOrThrow())
        cycle.append(Graphs.addEdgeWithVertices(graph, 3, 4).getOrThrow())
        cycle.append(Graphs.addEdgeWithVertices(graph, 1, 2).getOrThrow())
        cycle.append(Graphs.addEdgeWithVertices(graph, 0, 4).getOrThrow())

        let graphPath: GraphPath<Int64, DefaultEdge<Int64>> = Cycles.simpleCycleToGraphPath(graph, cycle)

        @Expect(graphPath.getStartVertex(), graphPath.getEndVertex())
        assertUndirectedCycle(graphPath.getGraph(), graphPath.getEdgeList())
    }

    @TestCase
    public func testUndirectedNotSimple1(): Unit {
        let graph: Graph<Int64, DefaultEdge<Int64>> = SimpleGraph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
        let cycle: ArrayList<DefaultEdge<Int64>> = ArrayList()
        cycle.append(Graphs.addEdgeWithVertices(graph, 0, 1).getOrThrow())
        cycle.append(Graphs.addEdgeWithVertices(graph, 1, 2).getOrThrow())
        cycle.append(Graphs.addEdgeWithVertices(graph, 2, 0).getOrThrow())
        cycle.append(Graphs.addEdgeWithVertices(graph, 2, 3).getOrThrow())
        cycle.append(Graphs.addEdgeWithVertices(graph, 3, 4).getOrThrow())
        cycle.append(Graphs.addEdgeWithVertices(graph, 4, 2).getOrThrow())

        let _ = @ExpectThrows[IllegalArgumentException](Cycles.simpleCycleToGraphPath(graph, cycle))
    }

    // assert that a list of edges is a cycle (without respecting edge directions)
    private func assertUndirectedCycle(g: Graph<Int64, DefaultEdge<Int64>>, edges: ArrayList<DefaultEdge<Int64>>): Unit {
        let dupCheck: HashSet<DefaultEdge<Int64>> = HashSet()
        var prev: ?DefaultEdge<Int64> = None
        var first: DefaultEdge<Int64> = DefaultEdge()
        let last: DefaultEdge<Int64> = edges.iterator().last().getOrThrow()

        for (cur in edges) {
            @Expect(dupCheck.put(cur))
            if (prev.isNone()) {
                first = cur
            } else {
                @Expect(
                    (g.getEdgeSource(cur) == g.getEdgeSource(prev.getOrThrow()))
                    || (g.getEdgeSource(cur) == g.getEdgeTarget(prev.getOrThrow()))
                    || (g.getEdgeTarget(cur) == g.getEdgeSource(prev.getOrThrow()))
                    || (g.getEdgeTarget(cur) == g.getEdgeTarget(prev.getOrThrow()))
                )
            }
            prev = cur
        }

        if (edges.size > 1) {
            @Expect(
                (g.getEdgeSource(first) == g.getEdgeSource(last))
                || (g.getEdgeSource(first) == g.getEdgeTarget(last))
                || (g.getEdgeTarget(first) == g.getEdgeSource(last))
                || (g.getEdgeTarget(first) == g.getEdgeTarget(last))
            )
        }
    }
}
