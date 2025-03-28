package cjgrapht.test.alg.shortestpath

import cjgrapht.alg.shortestpath.*
import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import std.collection.*
import std.math.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class DijkstraShortestPathTest {
    // ~ 静态字段/初始化器 ---------------------------------------------

    static const V1: String = "v1"
    static const V2: String = "v2"
    static const V3: String = "v3"
    static const V4: String = "v4"
    static const V5: String = "v5"

    // ~ 实例字段 --------------------------------------------------------

    var e12: DefaultWeightedEdge<String>
    var e13: DefaultWeightedEdge<String>
    var e15: DefaultWeightedEdge<String>
    var e24: DefaultWeightedEdge<String>
    var e32: DefaultWeightedEdge<String>
    var e34: DefaultWeightedEdge<String>
    var e45: DefaultWeightedEdge<String>

    // **添加构造函数**

    protected DijkstraShortestPathTest() {
        e12 = DefaultWeightedEdge<String>()
        e13 = DefaultWeightedEdge<String>()
        e15 = DefaultWeightedEdge<String>()
        e24 = DefaultWeightedEdge<String>()
        e32 = DefaultWeightedEdge<String>()
        e34 = DefaultWeightedEdge<String>()
        e45 = DefaultWeightedEdge<String>()
    }

    protected func create(): Graph<String, DefaultWeightedEdge<String>> {
        return createWithBias(false)
    }

    protected func createWithBias(negate: Bool): Graph<String, DefaultWeightedEdge<String>> {
        let g: Graph<String, DefaultWeightedEdge<String>>
        var bias: Float64 = 1.0
        if (negate) {
            // 负权边测试，必须使用有向图
            g = SimpleWeightedGraph { return DefaultWeightedEdge<String>() }
            bias = -1.0
        } else {
            // 默认使用无向图
            g = SimpleWeightedGraph { return DefaultWeightedEdge<String>() }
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
    public func testReconstructPath() {
        var path: GraphPath<String, DefaultWeightedEdge<String>>
        let g: Graph<String, DefaultWeightedEdge<String>> = create()

        path = DijkstraShortestPath(g, Float64.Inf).getPath(V3, V4).getOrThrow()
        @Expect(ArrayList(e13, e12, e24), path.getEdgeList())
        @Expect(10.0, path.getWeight())
    }

    @TestCase
    public func testShortestPathTree() {
        let g = DirectedWeightedPseudograph<String, DefaultWeightedEdge<String>>({ => DefaultWeightedEdge<String>() })
        g.addVertex(V1)
        g.addVertex(V2)
        g.addVertex(V3)
        g.addVertex(V4)
        g.addVertex(V5)

        e12 = Graphs.addEdgeWithVertices(g, V1, V2).getOrThrow()
        e24 = Graphs.addEdgeWithVertices(g, V2, V4).getOrThrow()
        e13 = Graphs.addEdgeWithVertices(g, V1, V3).getOrThrow()
        e32 = Graphs.addEdgeWithVertices(g, V3, V2).getOrThrow()
        e34 = Graphs.addEdgeWithVertices(g, V3, V4).getOrThrow()

        g.setEdgeWeight(e12, 3.0)
        g.setEdgeWeight(e24, 1.0)
        g.setEdgeWeight(e13, 1.0)
        g.setEdgeWeight(e32, 1.0)
        g.setEdgeWeight(e34, 3.0)

        let pathsTree: SingleSourcePaths<String, DefaultWeightedEdge<String>> =
            DijkstraShortestPath<String, DefaultWeightedEdge<String>>(g, Float64.Inf).getPaths(V1)

        @Expect(V1, pathsTree.getSourceVertex())
        @Expect(0.0, pathsTree.getWeight(V1))
        @Expect(2.0, pathsTree.getWeight(V2))
        @Expect(1.0, pathsTree.getWeight(V3))
        @Expect(3.0, pathsTree.getWeight(V4))
        @Expect(Float64.Inf, pathsTree.getWeight(V5))

        let p11: ?GraphPath<String, DefaultWeightedEdge<String>> = pathsTree.getPath(V1)
        if (p11.isSome()) {
            let path = p11.getOrThrow()
            @Expect(V1, path.getStartVertex())
            @Expect(V1, path.getEndVertex())
            @Expect(0.0, path.getWeight())
            @Expect(true, path.getEdgeList().isEmpty())
        } else {
            throw Exception("Expected a path from V1 to V1, but got None")
        }

        // 测试从 V1 到 V2 的路径
        let p12: ?GraphPath<String, DefaultWeightedEdge<String>> = pathsTree.getPath(V2)
        if (p12.isSome()) {
            let path12 = p12.getOrThrow()
            @Expect(V1, path12.getStartVertex())
            @Expect(V2, path12.getEndVertex())
            @Expect(2.0, path12.getWeight())
            @Expect(ArrayList(e13, e32), path12.getEdgeList())
        } else {
            throw Exception("Expected a path from V1 to V2, but got None")
        }

        // 测试从 V1 到 V3 的路径
        let p13: ?GraphPath<String, DefaultWeightedEdge<String>> = pathsTree.getPath(V3)
        if (p13.isSome()) {
            let path13 = p13.getOrThrow()
            @Expect(V1, path13.getStartVertex())
            @Expect(V3, path13.getEndVertex())
            @Expect(1.0, path13.getWeight())
            @Expect(ArrayList(e13), path13.getEdgeList())
        } else {
            throw Exception("Expected a path from V1 to V3, but got None")
        }

        // 测试从 V1 到 V4 的路径
        let p14: ?GraphPath<String, DefaultWeightedEdge<String>> = pathsTree.getPath(V4)
        if (p14.isSome()) {
            let path14 = p14.getOrThrow()
            @Expect(V1, path14.getStartVertex())
            @Expect(V4, path14.getEndVertex())
            @Expect(3.0, path14.getWeight())
            @Expect(ArrayList(e13, e32, e24), path14.getEdgeList())
        } else {
            throw Exception("Expected a path from V1 to V4, but got None")
        }
    }

    @TestCase
    public func testGetPathWeight() {
        let g = DirectedWeightedPseudograph<String, DefaultWeightedEdge<String>>({ => DefaultWeightedEdge<String>() })
        g.addVertex(V1)
        g.addVertex(V2)
        g.addVertex(V3)
        g.addVertex(V4)
        g.addVertex(V5)

        e12 = g.addEdge(V1, V2).getOrThrow()
        e24 = g.addEdge(V2, V4).getOrThrow()
        e13 = g.addEdge(V1, V3).getOrThrow()
        e32 = g.addEdge(V3, V2).getOrThrow()
        e34 = g.addEdge(V3, V4).getOrThrow()

        g.setEdgeWeight(e12, 3.0)
        g.setEdgeWeight(e24, 1.0)
        g.setEdgeWeight(e13, 1.0)
        g.setEdgeWeight(e32, 1.0)
        g.setEdgeWeight(e34, 3.0)

        let dijkstra = DijkstraShortestPath<String, DefaultWeightedEdge<String>>(g, Float64.Inf)

        @Expect(0.0, dijkstra.getPathWeight(V1, V1))
        @Expect(2.0, dijkstra.getPathWeight(V1, V2))
        @Expect(1.0, dijkstra.getPathWeight(V1, V3))
        @Expect(3.0, dijkstra.getPathWeight(V1, V4))
        @Expect(Float64.Inf, dijkstra.getPathWeight(V1, V5))
    }

    @TestCase
    public func testNonNegativeWeights() {
        let g = DirectedWeightedPseudograph<String, DefaultWeightedEdge<String>>({ => DefaultWeightedEdge<String>() })
        g.addVertex(V1)
        g.addVertex(V2)

        e12 = g.addEdge(V1, V2).getOrThrow()
        g.setEdgeWeight(e12, -100.0)

        @ExpectThrows[IllegalArgumentException]({
            let dijkstra = DijkstraShortestPath<String, DefaultWeightedEdge<String>>(g, Float64.Inf)
            dijkstra.getPath(V1, V2)
        })
    }
}