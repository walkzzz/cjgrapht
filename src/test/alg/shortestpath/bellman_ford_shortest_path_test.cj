package cjgrapht.test.alg.shortestpath

import std.math.*
import cjgrapht.alg.interfaces.*
import cjgrapht.alg.shortestpath.*
import cjgrapht.graph.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class BellmanFordShortestPathTest {
    static const V1: String = "v1";
    static const V2: String = "v2";
    static const V3: String = "v3";
    static const V4: String = "v4";
    static const V5: String = "v5";

    var e12: DefaultWeightedEdge<String>
    var e13: DefaultWeightedEdge<String>
    var e15: DefaultWeightedEdge<String>
    var e24: DefaultWeightedEdge<String>
    var e32: DefaultWeightedEdge<String>
    var e34: DefaultWeightedEdge<String>
    var e45: DefaultWeightedEdge<String>

    protected BellmanFordShortestPathTest() {
        e12 = DefaultWeightedEdge<String>()
        e13 = DefaultWeightedEdge<String>()
        e15 = DefaultWeightedEdge<String>()
        e24 = DefaultWeightedEdge<String>()
        e32 = DefaultWeightedEdge<String>()
        e34 = DefaultWeightedEdge<String>()
        e45 = DefaultWeightedEdge<String>()
    }

    protected func create(): Graph<String, DefaultWeightedEdge<String>> {
        return createWithBias(false);
    }

    protected func createWithBias(negate: Bool): Graph<String, DefaultWeightedEdge<String>> {
        let g: Graph<String, DefaultWeightedEdge<String>>
        var bias: Float64 = 1.0
        if (negate) {
            // negative-weight edges are being tested, so only a directed graph
            // makes sense
            g = DefaultDirectedWeightedGraph {return DefaultWeightedEdge<String>()}
            bias = -1.0
        } else {
            g = SimpleWeightedGraph {return DefaultWeightedEdge<String>()}
        }

        g.addVertex(V1)
        g.addVertex(V2)
        g.addVertex(V3)
        g.addVertex(V4)
        g.addVertex(V5)

        e12 = g.addEdge(V1, V2).getOrThrow()
        e13 = g.addEdge(V1, V3).getOrThrow()
        e24 = g.addEdge(V2, V4).getOrThrow()
        e34 = g.addEdge(V3, V4).getOrThrow()
        e45 = g.addEdge(V4, V5).getOrThrow()
        e15 = g.addEdge(V1, V5).getOrThrow()

        g.setEdgeWeight(e12, bias * 2.0)
        g.setEdgeWeight(e13, bias * 3.0)
        g.setEdgeWeight(e24, bias * 5.0)
        g.setEdgeWeight(e34, bias * 20.0)
        g.setEdgeWeight(e45, bias * 5.0)
        g.setEdgeWeight(e15, bias * 100.0)

        return g
    }

    @TestCase
    public func testUndirected() {
        var tree: SingleSourcePaths<String, DefaultWeightedEdge<String>>
        let g: Graph<String, DefaultWeightedEdge<String>> = create()

        tree = BellmanFordShortestPath(g).getPaths(V3)

        // find best path
        @Expect(ArrayList(e13, e12, e24, e45),tree.getPath(V5).getOrThrow().getEdgeList())
        @Expect(3.0,tree.getPath(V1).getOrThrow().getWeight())
        @Expect(5.0,tree.getPath(V2).getOrThrow().getWeight())
        @Expect(0.0,tree.getPath(V3).getOrThrow().getWeight())
        @Expect(10.0,tree.getPath(V4).getOrThrow().getWeight())
        @Expect(15.0,tree.getPath(V5).getOrThrow().getWeight())
    }

    protected func findPathBetween(g: Graph<String, DefaultWeightedEdge<String>>, src: String, dest: String): ArrayList<DefaultWeightedEdge<String>> {
        return BellmanFordShortestPath(g).getPaths(src).getPath(dest).getOrThrow().getEdgeList()
    }

    @TestCase
    public func testWithNegativeEdges() {
        let g: Graph<String, DefaultWeightedEdge<String>> = createWithBias(true)
        var path: ArrayList<DefaultWeightedEdge<String>>

        path = findPathBetween(g, V1, V4)
        @Expect(ArrayList(e13, e34), path)

        path = findPathBetween(g, V1, V5)
        @Expect(ArrayList(e15), path)
    }

    @TestCase
    public func testNoPath() {
        var g = DirectedWeightedPseudograph<String, DefaultWeightedEdge<String>>({=> DefaultWeightedEdge<String>()})
        g.addVertex("a")
        g.addVertex("b")

        let alg = BellmanFordShortestPath<String, DefaultWeightedEdge<String>>(g)
        let paths = alg.getPaths("a")
        @Expect(paths.getWeight("b"), Float64.Inf)
        @Expect(paths.getPath("b").isNone())
    }

    @TestCase
    public func testWikipediaExampleBellmanFord() {
        var g = DirectedWeightedPseudograph<String, DefaultWeightedEdge<String>>({=> DefaultWeightedEdge<String>()})
        g.addVertex("w");
        g.addVertex("y");
        g.addVertex("x");
        g.addVertex("z");
        g.addVertex("s");
        g.setEdgeWeight(g.addEdge("w", "z").getOrThrow(), 2.0)
        g.setEdgeWeight(g.addEdge("y", "w").getOrThrow(), 4.0)
        g.setEdgeWeight(g.addEdge("x", "w").getOrThrow(), 6.0)
        g.setEdgeWeight(g.addEdge("x", "y").getOrThrow(), 3.0)
        g.setEdgeWeight(g.addEdge("z", "x").getOrThrow(), -7.0)
        g.setEdgeWeight(g.addEdge("y", "z").getOrThrow(), 5.0)
        g.setEdgeWeight(g.addEdge("z", "y").getOrThrow(), -3.0)
        g.setEdgeWeight(g.addEdge("s", "w").getOrThrow(), 0.0)
        g.setEdgeWeight(g.addEdge("s", "y").getOrThrow(), 0.0)
        g.setEdgeWeight(g.addEdge("s", "x").getOrThrow(), 0.0)
        g.setEdgeWeight(g.addEdge("s", "z").getOrThrow(), 0.0)

        let alg = BellmanFordShortestPath<String, DefaultWeightedEdge<String>>(g)
        let paths = alg.getPaths("s")
        @Expect(0.0, paths.getPath("s").getOrThrow().getWeight())
        @Expect(-1.0, paths.getPath("w").getOrThrow().getWeight())
        @Expect(-4.0, paths.getPath("y").getOrThrow().getWeight())
        @Expect(-7.0, paths.getPath("x").getOrThrow().getWeight())
        @Expect(0.0, paths.getPath("z").getOrThrow().getWeight())
    }

    @TestCase
    public func testNegativeCycleDetection() {
        var g = DirectedWeightedPseudograph<String, DefaultWeightedEdge<String>>({=> DefaultWeightedEdge<String>()})
        g.addVertex("w");
        g.addVertex("y");
        g.addVertex("x");
        g.addVertex("z");
        g.addVertex("s");
        g.setEdgeWeight(g.addEdge("w", "z").getOrThrow(), 2.0)
        g.setEdgeWeight(g.addEdge("y", "w").getOrThrow(), 4.0)
        g.setEdgeWeight(g.addEdge("x", "w").getOrThrow(), 6.0)
        g.setEdgeWeight(g.addEdge("x", "y").getOrThrow(), 3.0)
        g.setEdgeWeight(g.addEdge("z", "x").getOrThrow(), -7.0)
        g.setEdgeWeight(g.addEdge("y", "z").getOrThrow(), 3.0)
        g.setEdgeWeight(g.addEdge("z", "y").getOrThrow(), -3.0)
        g.setEdgeWeight(g.addEdge("s", "w").getOrThrow(), 0.0)
        g.setEdgeWeight(g.addEdge("s", "y").getOrThrow(), 0.0)
        g.setEdgeWeight(g.addEdge("s", "x").getOrThrow(), 0.0)
        g.setEdgeWeight(g.addEdge("s", "z").getOrThrow(), 0.0)

        try {
            BellmanFordShortestPath(g).getPaths("s")
            @Fail("Graph contains a negative-weight cycle")
        } catch (e: Exception) {
        }
    }

    @TestCase
    public func testNegativeCycleDetectionActualCycle() {
        var g = DirectedWeightedPseudograph<String, DefaultWeightedEdge<String>>({=> DefaultWeightedEdge<String>()})
        g.addVertex("w");
        g.addVertex("y");
        g.addVertex("x");
        g.addVertex("z");
        g.addVertex("s");
        g.setEdgeWeight(g.addEdge("w", "z").getOrThrow(), 2.0)
        g.setEdgeWeight(g.addEdge("y", "w").getOrThrow(), 4.0)
        g.setEdgeWeight(g.addEdge("x", "w").getOrThrow(), 6.0)
        g.setEdgeWeight(g.addEdge("x", "y").getOrThrow(), 3.0)
        g.setEdgeWeight(g.addEdge("z", "x").getOrThrow(), -7.0)
        g.setEdgeWeight(g.addEdge("y", "z").getOrThrow(), 3.0)
        g.setEdgeWeight(g.addEdge("z", "y").getOrThrow(), -3.0)
        g.setEdgeWeight(g.addEdge("s", "w").getOrThrow(), 0.0)
        g.setEdgeWeight(g.addEdge("s", "y").getOrThrow(), 0.0)
        g.setEdgeWeight(g.addEdge("s", "x").getOrThrow(), 0.0)
        g.setEdgeWeight(g.addEdge("s", "z").getOrThrow(), 0.0)

        let alg = BellmanFordShortestPath<String, DefaultWeightedEdge<String>>(g)
        try {
            alg.getPaths("s")
            @Fail("Graph contains a negative-weight cycle")
        } catch (e: NegativeCycleDetectedException<String, DefaultWeightedEdge<String>>) {
            var cycle = e.getCycle()
            @Expect("x",cycle.getStartVertex())
            @Expect("x",cycle.getEndVertex())
            @Expect(-1.0, cycle.getWeight())
            @Expect(3,cycle.getLength())
        }
    }

    @TestCase
    public func testNegativeEdgeUndirectedGraph() {
        var g = WeightedPseudograph<String, DefaultWeightedEdge<String>>({=> DefaultWeightedEdge<String>()})
        g.addVertex("w");
        g.addVertex("y");
        g.addVertex("x");
        g.setEdgeWeight(g.addEdge("w", "y").getOrThrow(), 1.0)
        g.setEdgeWeight(g.addEdge("y", "x").getOrThrow(), 1.0)
        g.setEdgeWeight(g.addEdge("y", "x").getOrThrow(), -1.0)
        try {
            BellmanFordShortestPath(g).getPaths("s")
            @Fail("Graph contains a negative-weight cycle")
        } catch (e: Exception) {
        }
    }

    @TestCase
    public func testNegativeEdgeUndirectedGraphActualCycle() {
        var g = WeightedPseudograph<String, DefaultWeightedEdge<String>>({=> DefaultWeightedEdge<String>()})
        g.addVertex("w");
        g.addVertex("y");
        g.addVertex("x");
        g.setEdgeWeight(g.addEdge("w", "y").getOrThrow(), 1.0)
        g.setEdgeWeight(g.addEdge("y", "x").getOrThrow(), 1.0)
        g.setEdgeWeight(g.addEdge("y", "x").getOrThrow(), -1.0)
        let alg = BellmanFordShortestPath<String, DefaultWeightedEdge<String>>(g)
        try {
            alg.getPaths("w")
            @Fail("Graph contains a negative-weight cycle")
        } catch (e: NegativeCycleDetectedException<String, DefaultWeightedEdge<String>>) {
            var cycle = e.getCycle()
            @Expect("x",cycle.getStartVertex())
            @Expect("x",cycle.getEndVertex())
            @Expect(-2.0, cycle.getWeight())
            @Expect(2,cycle.getLength())
        }
    }

    @TestCase
    public func testDoNotDetectNonReachableNegativeCycle() {
        var g = DirectedWeightedPseudograph<String, DefaultWeightedEdge<String>>({=> DefaultWeightedEdge<String>()})
        g.addVertex("1");
        g.addVertex("2");
        g.addVertex("3");
        g.addVertex("4");
        g.addVertex("5");
        g.addVertex("6");
        g.addVertex("7");
        g.setEdgeWeight(g.addEdge("1", "2").getOrThrow(), 1.0);
        g.setEdgeWeight(g.addEdge("2", "3").getOrThrow(), 1.0);
        g.setEdgeWeight(g.addEdge("3", "4").getOrThrow(), 1.0);

        g.setEdgeWeight(g.addEdge("5", "4").getOrThrow(), 1.0);
        g.setEdgeWeight(g.addEdge("5", "6").getOrThrow(), -1.0);
        g.setEdgeWeight(g.addEdge("6", "7").getOrThrow(), -1.0);
        g.setEdgeWeight(g.addEdge("7", "5").getOrThrow(), -1.0);
        let alg = BellmanFordShortestPath<String, DefaultWeightedEdge<String>>(g)
        alg.getPaths("1")
    }

    @TestCase
    public func testNegativeCycle() {
        var g = DirectedWeightedPseudograph<String, DefaultWeightedEdge<String>>({=> DefaultWeightedEdge<String>()})
        g.addVertex("1");
        g.addVertex("2");
        g.addVertex("3");
        g.addVertex("4");
        g.addVertex("5");
        g.addVertex("6");
        g.addVertex("7");
        g.addVertex("8");
        g.addVertex("9");
        g.addVertex("x");

        g.setEdgeWeight(g.addEdge("1", "2").getOrThrow(), 1.0);
        g.setEdgeWeight(g.addEdge("2", "3").getOrThrow(), 1.0);
        g.setEdgeWeight(g.addEdge("3", "4").getOrThrow(), 1.0);
        g.setEdgeWeight(g.addEdge("4", "5").getOrThrow(), 1.0);
        g.setEdgeWeight(g.addEdge("5", "6").getOrThrow(), 1.0);
        g.setEdgeWeight(g.addEdge("6", "7").getOrThrow(), 1.0);
        g.setEdgeWeight(g.addEdge("7", "8").getOrThrow(), 1.0);
        g.setEdgeWeight(g.addEdge("8", "9").getOrThrow(), 1.0);

        g.setEdgeWeight(g.addEdge("7", "x").getOrThrow(), -3.0);
        g.setEdgeWeight(g.addEdge("x", "4").getOrThrow(), -3.0);

        let alg = BellmanFordShortestPath<String, DefaultWeightedEdge<String>>(g)
        try {
            alg.getPaths("1")
            @Fail("Graph contains a negative-weight cycle")
        } catch (e: NegativeCycleDetectedException<String, DefaultWeightedEdge<String>>) {
            var cycle = e.getCycle()
            @Expect("6",cycle.getStartVertex())
            @Expect("6",cycle.getEndVertex())
            @Expect(-3.0, cycle.getWeight())
            @Expect(5,cycle.getLength())
        }
    }

    @TestCase
    public func testNegativeCycleWithMaxHops() {
        var g = DirectedWeightedPseudograph<String, DefaultWeightedEdge<String>>({=> DefaultWeightedEdge<String>()})
        g.addVertex("1");
        g.addVertex("2");
        g.addVertex("3");
        g.addVertex("4");

        g.setEdgeWeight(g.addEdge("1", "2").getOrThrow(), 1.0);
        g.setEdgeWeight(g.addEdge("2", "3").getOrThrow(), 1.0);
        g.setEdgeWeight(g.addEdge("3", "4").getOrThrow(), 1.0);
        g.setEdgeWeight(g.addEdge("4", "1").getOrThrow(), -5.0);

        let maxHops = 3
        let alg = BellmanFordShortestPath<String, DefaultWeightedEdge<String>>(g, 1e-16, maxHops)
        let path1 = alg.getPaths("1").getPath("3")
        @Expect(2.0, path1.getOrThrow().getWeight())

        let alg1 = BellmanFordShortestPath<String, DefaultWeightedEdge<String>>(g, 1e-16, maxHops + 1)
        try {
            alg1.getPaths("1")
            @Fail("Graph contains a negative-weight cycle")
        } catch (e: NegativeCycleDetectedException<String, DefaultWeightedEdge<String>>) {
            var cycle = e.getCycle()
            @Expect("1",cycle.getStartVertex())
            @Expect("1",cycle.getEndVertex())
            @Expect(-2.0, cycle.getWeight())
            @Expect(4,cycle.getLength())
        }
    }
}
