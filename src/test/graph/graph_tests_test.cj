package cjgrapht.test.graph

import cjgrapht.graph.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class GraphTestsTest {
    private let v1: String = "v1"
    private let v2: String = "v2"
    private let v3: String = "v3"

    @TestCase
    public func testIsEmpty(): Unit {
        let g: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        @Expect(GraphTests.isEmpty(g))
        g.addVertex(v1)
        @Expect(GraphTests.isEmpty(g))
        g.addVertex(v2)
        @Expect(GraphTests.isEmpty(g))

        let e: ?DefaultEdge<String> = g.addEdge(v1, v2)
        @Expect(!GraphTests.isEmpty(g))

        g.removeEdge(e.getOrThrow())
        @Expect(GraphTests.isEmpty(g))
    }

    @TestCase
    public func testIsSimple(): Unit {
        let g1: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        @Expect(GraphTests.isSimple(g1))

        let g2: Graph<String, DefaultEdge<String>> = SimpleGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        @Expect(GraphTests.isSimple(g2))

        let g3: Graph<String, DefaultEdge<String>> = DirectedPseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        @Expect(GraphTests.isSimple(g3))

        Graphs.addAllVertices(g3, ArrayList<String>(v1, v2))
        g3.addEdge(v2, v1)
        g3.addEdge(v1, v2)
        @Expect(GraphTests.isSimple(g3))

        let g3e11: ?DefaultEdge<String> = g3.addEdge(v1, v1)
        @Expect(!GraphTests.isSimple(g3))
        g3.removeEdge(g3e11.getOrThrow())
        @Expect(GraphTests.isSimple(g3))
        g3.addEdge(v2, v1)
        @Expect(!GraphTests.isSimple(g3))

        let g4: Graph<String, DefaultEdge<String>> = Pseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        Graphs.addAllVertices(g4, ArrayList<String>(v1, v2))
        @Expect(GraphTests.isSimple(g4))

        let g4e12: ?DefaultEdge<String> = g4.addEdge(v1, v2)
        g4.addEdge(v2, v1)
        @Expect(!GraphTests.isSimple(g4))
        g4.removeEdge(g4e12.getOrThrow())
        @Expect(GraphTests.isSimple(g4))
        g4.addEdge(v1, v1)
        @Expect(!GraphTests.isSimple(g4))
    }

    @TestCase
    public func testHasSelfLoops(): Unit {
        let g1: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        @Expect(!GraphTests.hasSelfLoops(g1))

        let g2: Graph<String, DefaultEdge<String>> = SimpleGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        @Expect(!GraphTests.hasSelfLoops(g2))

        let g3: Graph<String, DefaultEdge<String>> = DirectedPseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        @Expect(!GraphTests.hasSelfLoops(g3))

        Graphs.addAllVertices(g3, ArrayList(v1, v2))
        g3.addEdge(v1, v2)
        g3.addEdge(v2, v1)
        @Expect(!GraphTests.hasSelfLoops(g3))
        g3.addEdge(v2, v2)
        @Expect(GraphTests.hasSelfLoops(g3))

        let g4: Graph<String, DefaultEdge<String>> = Pseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        Graphs.addAllVertices(g4, ArrayList<String>(v1, v2))
        @Expect(!GraphTests.hasSelfLoops(g4))

        let g4e12: ?DefaultEdge<String> = g4.addEdge(v1, v2)
        g4.addEdge(v2, v1)
        @Expect(!GraphTests.hasSelfLoops(g4))
        g4.removeEdge(g4e12.getOrThrow())
        @Expect(!GraphTests.hasSelfLoops(g4))
        g4.addEdge(v1, v1)
        @Expect(GraphTests.hasSelfLoops(g4))
    }

    @TestCase
    public func testHasMultipleEdges(): Unit {
        let g1: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        @Expect(!GraphTests.hasMultipleEdges(g1))

        let g2: Graph<String, DefaultEdge<String>> = SimpleGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        @Expect(!GraphTests.hasMultipleEdges(g2))

        let g3: Graph<String, DefaultEdge<String>> = DirectedPseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        @Expect(!GraphTests.hasMultipleEdges(g3))

        Graphs.addAllVertices(g3, ArrayList(v1, v2))
        g3.addEdge(v1, v2)
        g3.addEdge(v2, v1)
        g3.addEdge(v1, v1)
        @Expect(!GraphTests.hasMultipleEdges(g3))

        g3.addEdge(v2, v2)
        @Expect(!GraphTests.hasMultipleEdges(g3))
        g3.addEdge(v2, v1)
        @Expect(GraphTests.hasMultipleEdges(g3))

        let g4: Graph<String, DefaultEdge<String>> = Pseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        Graphs.addAllVertices(g4, ArrayList<String>(v1, v2))
        g4.addEdge(v2, v1)
        g4.addEdge(v1, v1)
        @Expect(!GraphTests.hasMultipleEdges(g4))

        g4.addEdge(v2, v1)
        @Expect(GraphTests.hasMultipleEdges(g4))

        let g5: Graph<String, DefaultEdge<String>> = Pseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        Graphs.addAllVertices(g5, ArrayList<String>(v1, v2))
        g5.addEdge(v2, v1)
        g5.addEdge(v1, v1)
        @Expect(!GraphTests.hasMultipleEdges(g5))

        g5.addEdge(v1, v1)
        @Expect(GraphTests.hasMultipleEdges(g5))
    }

    @TestCase
    public func testIsCompleteDirected(): Unit {
        let g: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        @Expect(GraphTests.isComplete(g))

        g.addVertex(v1)
        @Expect(GraphTests.isComplete(g)) // true, 只有一个顶点
        g.addVertex(v2)
        @Expect(!GraphTests.isComplete(g)) // false, 两个顶点时应有 2*(2-1)=2 条边
        g.addEdge(v1, v2)
        @Expect(!GraphTests.isComplete(g)) // false, 当前边数为1，不等于2
        g.addEdge(v2, v1)
        @Expect(GraphTests.isComplete(g)) // true, 边数为2，符合完全图
        g.addVertex(v3)
        @Expect(!GraphTests.isComplete(g)) // false, 3个顶点应有 3*(3-1)=6 条边
        g.addEdge(v1, v3)
        @Expect(!GraphTests.isComplete(g)) // false, 边数不足6
        g.addEdge(v3, v1)
        @Expect(!GraphTests.isComplete(g)) // false
        g.addEdge(v2, v3)
        @Expect(!GraphTests.isComplete(g)) // false
        g.addEdge(v3, v2)
        @Expect(GraphTests.isComplete(g)) // true, 边数达到6，满足完全图要求

        // check loops
        let g1: Graph<String, DefaultEdge<String>> = DirectedPseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        @Expect(GraphTests.isComplete(g1))
        g1.addVertex(v1)
        @Expect(GraphTests.isComplete(g1))
        g1.addVertex(v2)
        @Expect(!GraphTests.isComplete(g1))

        g1.addEdge(v1, v1)
        g1.addEdge(v2, v2)
        @Expect(!GraphTests.isComplete(g1))

        // check multiple edges
        let g2: Graph<String, DefaultEdge<String>> = DirectedPseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        @Expect(GraphTests.isComplete(g2))
        Graphs.addAllVertices(g2, ArrayList(v1, v2, v3))
        @Expect(!GraphTests.isComplete(g2))

        g2.addEdge(v1, v2)
        g2.addEdge(v1, v3)
        g2.addEdge(v2, v3)
        g2.addEdge(v1, v1)
        g2.addEdge(v2, v2)
        g2.addEdge(v3, v3)
        @Expect(!GraphTests.isComplete(g2))
    }

    @TestCase
    public func testMultiplyExact(): Unit {
        let a = 20
        let b = 20
        let product = GraphTests<String, String>.multiplyExact(a, b)
        @Expect(product,400)

        let c = 9223372036854775807
        let d = 2
        let _ = @ExpectThrows(GraphTests<String,String>.multiplyExact(c,d))
    }

    @TestCase
    public func testIsCompleteUndirected(): Unit {
        let g: Graph<String, DefaultEdge<String>> = SimpleGraph<String, DefaultEdge<String>>({=> DefaultEdge<String>()});
        @Expect(GraphTests.isComplete(g))

        g.addVertex(v1)
        @Expect(GraphTests.isComplete(g)) // true, 只有一个顶点
        g.addVertex(v2)
        @Expect(!GraphTests.isComplete(g)) // false, 两个顶点时应有 2*(2-1)=2 条边
        g.addEdge(v1, v2)
        @Expect(GraphTests.isComplete(g)) // true, 边数为1，符合完全图
        g.addVertex(v3)
        @Expect(!GraphTests.isComplete(g)) // false, 3个顶点应有 3*(3-1)=6 条边
        g.addEdge(v1, v3)
        @Expect(!GraphTests.isComplete(g)) // false, 边数不足6
        g.addEdge(v2, v3)
        @Expect(GraphTests.isComplete(g)) // true, 边数达到6，满足完全图要求

        // check loops
        let g1: Graph<String, DefaultEdge<String>> = Pseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()});
        @Expect(GraphTests.isComplete(g1))
        g1.addVertex(v1)
        @Expect(GraphTests.isComplete(g1))
        g1.addVertex(v2)
        @Expect(!GraphTests.isComplete(g1))
        g1.addEdge(v1, v1)
        @Expect(!GraphTests.isComplete(g1))

        // check multiple edges
        let g2: Graph<String, DefaultEdge<String>> = Pseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        @Expect(GraphTests.isComplete(g2))
        g2.addVertex(v1)
        @Expect(GraphTests.isComplete(g2))
        g2.addVertex(v2)
        @Expect(!GraphTests.isComplete(g2))
        g2.addEdge(v1, v2)
        @Expect(GraphTests.isComplete(g2))
        g2.addEdge(v1, v2)
        @Expect(!GraphTests.isComplete(g2))
        g2.addVertex(v3)
        g2.addEdge(v1, v3)
        @Expect(!GraphTests.isComplete(g2))
    }

    @TestCase
    public func testIsK33Subdivision1(): Unit {
        let edges: Array<Array<Int>> = [[1, 4], [1, 5], [1, 6], [2, 4], [2, 5], [2, 6], [3, 4], [3, 5], [3, 6]]
        let graph: Graph<Int, DefaultEdge<Int>> = getGraph(edges)

        @Expect(GraphTests.isK33Subdivision(graph))
    }

    @TestCase
    public func testIsK33Subdivision2(): Unit {
        let edges: Array<Array<Int>> = [[1, 5], [1, 6], [2, 4], [2, 6], [3, 4], [3, 5], [1, 7], [7, 4], [2, 8], [8, 5],
            [3, 9], [9, 6]]
        let graph: Graph<Int, DefaultEdge<Int>> = getGraph(edges)

        @Expect(GraphTests.isK33Subdivision(graph))
    }

    @TestCase
    public func testIsK5Subdivision1(): Unit {
        let edges: Array<Array<Int>> = [[1, 2], [1, 3], [1, 4], [1, 5], [2, 3], [2, 4], [2, 5], [3, 4], [3, 5], [4, 5]]
        let graph: Graph<Int, DefaultEdge<Int>> = getGraph(edges)

        @Expect(GraphTests.isK5Subdivision(graph))
    }

    @TestCase
    public func testIsK5Subdivision2(): Unit {
        let edges: Array<Array<Int>> = [[1, 2], [2, 3], [3, 4], [4, 5], [5, 6], [6, 7], [7, 8], [8, 9], [9, 10], [10, 1],
            [1, 5], [1, 7], [3, 7], [3, 9], [5, 9]]
        let graph: Graph<Int, DefaultEdge<Int>> = getGraph(edges)

        @Expect(GraphTests.isK5Subdivision(graph))
    }

    @TestCase
    public func testIsKuratowskiSubdivision1(): Unit {
        let edges: Array<Array<Int>> = [[1, 2], [2, 3], [3, 4], [4, 5], [5, 6], [6, 7], [7, 8], [8, 9], [9, 10], [10, 1],
            [1, 5], [1, 7], [3, 7], [3, 9], [5, 9]]
        let graph: Graph<Int, DefaultEdge<Int>> = getGraph(edges)

        @Expect(GraphTests.isKuratowskiSubdivision(graph))
    }

    @TestCase
    public func testIsKuratowskiSubdivision2(): Unit {
        let edges: Array<Array<Int>> = [[1, 2], [1, 3], [1, 4], [1, 5], [2, 3], [2, 4], [2, 5], [3, 4], [3, 5], [4, 5]]
        let graph: Graph<Int, DefaultEdge<Int>> = getGraph(edges)

        @Expect(GraphTests.isKuratowskiSubdivision(graph))
    }

    private func getGraph(edges: Array<Array<Int>>): Graph<Int, DefaultEdge<Int>> {
        let graph: Graph<Int, DefaultEdge<Int>> = DefaultUndirectedGraph<Int, DefaultEdge<Int>>({=> DefaultEdge<Int>()})

        for (edge in edges) {
            Graphs.addEdgeWithVertices(graph, edge[0], edge[1])
        }
        return graph
    }

    @TestCase
    public func testGetGraph(): Unit {
        let edges: Array<Array<Int>> = [[1, 2], [1, 3], [2, 3]]
        let graph: Graph<Int, DefaultEdge<Int>> = getGraph(edges)
        @Expect(graph.vertexSet().size == 3)
        @Expect(graph.edgeSet().size == 3)
        let expectedEdges = HashSet<String>();

        expectedEdges.put("1,2")
        expectedEdges.put("1,3")
        expectedEdges.put("2,3")

        let expectedVertex = HashSet<String>()
        let actualEdges = HashSet<String>()

        for (edge in graph.edgeSet()) {
            let s = graph.getEdgeSource(edge)
            let t = graph.getEdgeTarget(edge)
            let key = "${s},${t}"
            actualEdges.put(key)
        }
        @Expect(actualEdges==expectedEdges)
    }

    @TestCase
    public func failHasOreProperty(): Unit {
        let graph: Graph<Int, DefaultEdge<Int>> = DefaultUndirectedGraph<Int, DefaultEdge<Int>>({=> DefaultEdge<Int>()})

        Graphs.addAllVertices(graph, ArrayList<Int64>([1, 2, 3, 4]));
        graph.addEdge(1, 2)

        @Expect(!GraphTests.hasOreProperty(graph))

        let graph1: Graph<Int, DefaultEdge<Int>> = Pseudograph<Int, DefaultEdge<Int>>({=> DefaultEdge<Int>()})

        Graphs.addAllVertices(graph1, ArrayList<Int64>([1, 2, 3, 4]));
        graph.addEdge(1, 1)
        graph.addEdge(1, 2)
        graph.addEdge(1, 3)
        graph.addEdge(1, 4)
        graph.addEdge(2, 3)
        graph.addEdge(2, 4)

        @Expect(!GraphTests.hasOreProperty(graph))
    }

    @TestCase
    public func testHasOreProperty(): Unit {
        let graph: SimpleGraph<Int, DefaultEdge<Int>> = SimpleGraph<Int, DefaultEdge<Int>>({=> DefaultEdge<Int>()})

        Graphs.addAllVertices(graph, ArrayList<Int64>([1, 2, 3, 4]));
        graph.addEdge(1, 2)
        graph.addEdge(1, 3)
        graph.addEdge(1, 4)
        graph.addEdge(2, 3)
        graph.addEdge(2, 4)

        @Expect(GraphTests.hasOreProperty(graph))
    }

    @TestCase
    public func failRequireDirected1(): Unit {
        // 无向图抛出异常（传入message）
        let g1: Graph<String, DefaultEdge<String>> = Pseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        let _ = @ExpectThrows(GraphTests.requireDirected(g1, "GRAPH_MUST_BE_DIRECTED"))
    }

    @TestCase
    public func failRequireDirected2(): Unit {
        // 无向图抛出异常（不传入message）
        let g2: Graph<String, DefaultEdge<String>> = Pseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        let _ = @ExpectThrows(GraphTests.requireDirected(g2))
    }

    @TestCase
    public func testRequireDirected1(): Unit {
        // 判断返回的有向图是否与原来的图地址一致：改变原来的图，查看此改变是否传递到返回的图上
        // 传入message判断
        let g3: Graph<Int, DefaultEdge<Int>> = DirectedPseudograph<Int, DefaultEdge<Int>>({=> DefaultEdge<Int>()})

        Graphs.addEdgeWithVertices(g3, 1, 2)
        Graphs.addEdgeWithVertices(g3, 1, 1)
        Graphs.addEdgeWithVertices(g3, 2, 3)

        let graph = GraphTests.requireDirected(g3, "GRAPH_MUST_BE_DIRECTED")
        @Expect(graph.edgeSet().size == 3)
        @Expect(graph.vertexSet().size == 3)

        Graphs.addEdgeWithVertices(g3, 1, 4)
        @Expect(graph.edgeSet().size == 4)
        @Expect(graph.vertexSet().size == 4)
    }

    @TestCase
    public func testRequireDirected2(): Unit {
        // 不传入message判断
        let g4: Graph<Int, DefaultEdge<Int>> = DirectedPseudograph<Int, DefaultEdge<Int>>({=> DefaultEdge<Int>()})

        Graphs.addEdgeWithVertices(g4, 1, 2)
        Graphs.addEdgeWithVertices(g4, 1, 1)
        Graphs.addEdgeWithVertices(g4, 2, 3)

        let graph = GraphTests.requireDirected(g4)
        @Expect(graph.edgeSet().size == 3)
        @Expect(graph.vertexSet().size == 3)

        Graphs.addEdgeWithVertices(g4, 1, 4)
        @Expect(graph.edgeSet().size == 4)
        @Expect(graph.vertexSet().size == 4)
    }

    @TestCase
    public func failRequireUndirected1(): Unit {
        // 有向图抛出异常（传入message）
        let g1: Graph<String, DefaultEdge<String>> = DirectedPseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        let _ = @ExpectThrows(GraphTests.requireUndirected(g1, "GRAPH_MUST_BE_UNDIRECTED"))
    }

    @TestCase
    public func failRequireUndirected2(): Unit {
        // 有向图抛出异常（不传入message）
        let g2: Graph<String, DefaultEdge<String>> = DirectedPseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        let _ = @ExpectThrows(GraphTests.requireUndirected(g2))
    }

    @TestCase
    public func testRequireUndirected1(): Unit {
        // 判断返回的无向图是否与原来的图地址一致：改变原来的图，查看此改变是否传递到返回的图上
        // 传入message判断
        let g3: Graph<Int, DefaultEdge<Int>> = Pseudograph<Int, DefaultEdge<Int>>({=> DefaultEdge<Int>()})
        Graphs.addEdgeWithVertices(g3, 1, 2)
        Graphs.addEdgeWithVertices(g3, 1, 1)
        Graphs.addEdgeWithVertices(g3, 2, 3)

        let graph = GraphTests.requireUndirected(g3, "Undirected")
        @Expect(graph.edgeSet().size == 3)
        @Expect(graph.vertexSet().size == 3)

        Graphs.addEdgeWithVertices(g3, 1, 4)
        @Expect(graph.edgeSet().size == 4)
        @Expect(graph.vertexSet().size == 4)
    }

    @TestCase
    public func testRequireUndirected2(): Unit {
        // 不传入message判断
        let g4: Graph<Int, DefaultEdge<Int>> = Pseudograph<Int, DefaultEdge<Int>>({=> DefaultEdge<Int>()})
        Graphs.addEdgeWithVertices(g4, 1, 2)
        Graphs.addEdgeWithVertices(g4, 1, 1)
        Graphs.addEdgeWithVertices(g4, 2, 3)

        let graph = GraphTests.requireUndirected(g4)
        @Expect(graph.edgeSet().size == 3)
        @Expect(graph.vertexSet().size == 3)

        Graphs.addEdgeWithVertices(g4, 1, 4)
        @Expect(graph.edgeSet().size == 4)
        @Expect(graph.vertexSet().size == 4)
    }

    @TestCase
    public func testRequireDirectedOrUndirected1(): Unit {
        // 判断返回的图是否与原来的图地址一致：改变原来的图，查看此改变是否传递到返回的图上
        // 有向图返回其本身（传入message）
        let g: Graph<Int, DefaultEdge<Int>> = DirectedPseudograph<Int, DefaultEdge<Int>>({=> DefaultEdge<Int>()})
        Graphs.addEdgeWithVertices(g, 1, 2)

        let graph = GraphTests.requireDirectedOrUndirected(g, "RequireDirectedOrUndirected")
        @Expect(graph.edgeSet().size == 1)
        @Expect(graph.vertexSet().size == 2)

        Graphs.addEdgeWithVertices(g, 1, 4)
        @Expect(graph.edgeSet().size == 2)
        @Expect(graph.vertexSet().size == 3)
    }

    @TestCase
    public func testRequireDirectedOrUndirected2(): Unit {
        // 有向图返回其本身（不传入message）
        let g: Graph<Int, DefaultEdge<Int>> = DirectedPseudograph<Int, DefaultEdge<Int>>({=> DefaultEdge<Int>()})
        Graphs.addEdgeWithVertices(g, 1, 2)

        let graph = GraphTests.requireDirectedOrUndirected(g)
        @Expect(graph.edgeSet().size == 1)
        @Expect(graph.vertexSet().size == 2)

        Graphs.addEdgeWithVertices(g, 1, 4)
        @Expect(graph.edgeSet().size == 2)
        @Expect(graph.vertexSet().size == 3)
    }

    @TestCase
    public func testRequireDirectedOrUndirected3(): Unit {
        // 无向图返回其本身（不传入message）
        let g: Graph<Int, DefaultEdge<Int>> = Pseudograph<Int, DefaultEdge<Int>>({=> DefaultEdge<Int>()})
        Graphs.addEdgeWithVertices(g, 1, 2)

        let graph = GraphTests.requireDirectedOrUndirected(g)
        @Expect(graph.edgeSet().size == 1)
        @Expect(graph.vertexSet().size == 2)

        Graphs.addEdgeWithVertices(g, 1, 4)
        @Expect(graph.edgeSet().size == 2)
        @Expect(graph.vertexSet().size == 3)
    }

    @TestCase
    public func testRequireDirectedOrUndirected4(): Unit {
        // 无向图返回其本身（传入message）
        let g: Graph<Int, DefaultEdge<Int>> = Pseudograph<Int, DefaultEdge<Int>>({=> DefaultEdge<Int>()})
        Graphs.addEdgeWithVertices(g, 1, 2)

        let graph = GraphTests.requireDirectedOrUndirected(g, "RequireDirectedOrUndirected")
        @Expect(graph.edgeSet().size == 1)
        @Expect(graph.vertexSet().size == 2)

        Graphs.addEdgeWithVertices(g, 1, 4)
        @Expect(graph.edgeSet().size == 2)
        @Expect(graph.vertexSet().size == 3)
    }

    @TestCase
    public func failRequireDirectedOrUndirected(): Unit {
        //TODO 暂无既不是有向图又不是无向图的类别，无法进行测试
    }

    @TestCase
    public func failRequireIsWeightedOnUnweightedGraph(): Unit {
        let g: Graph<String, DefaultEdge<String>> = Pseudograph<String, DefaultEdge<String>>({=> DefaultEdge<String>()})

        let _ = @ExpectThrows(GraphTests.requireWeighted(g))
    }

    @TestCase
    public func testRequireWeighted(): Unit {
        // 判断返回的图是否与原来的图地址一致：改变原来的图，查看此改变是否传递到返回的图上
        // 权重图返回其本身
        let g: Graph<String, DefaultWeightedEdge<String>> = DefaultUndirectedWeightedGraph<String, DefaultWeightedEdge<String>>(
            {=> DefaultWeightedEdge<String>()})

        g.addVertex(v1)
        g.addVertex(v2)

        g.addEdge(v1, v2)

        let graph = GraphTests.requireWeighted(g)
        @Expect(graph.edgeSet().size == 1)
        @Expect(graph.vertexSet().size == 2)

        g.addVertex(v3)

        g.addEdge(v1, v3)
        @Expect(graph.edgeSet().size == 2)
        @Expect(graph.vertexSet().size == 3)
    }

        @TestCase
    public func testIsConnectedUndireccted(){
        let g: Graph<Int, DefaultEdge<Int>> = Pseudograph<Int, DefaultEdge<Int>>({=> DefaultEdge<Int>()})
        g.addVertex(1)
        @Expect(GraphTests.isConnectedUnDirected(g))
        g.addVertex(2)
        @Expect(false,GraphTests.isConnectedUnDirected(g))
        g.addEdge(1,2)
        @Expect(GraphTests.isConnectedUnDirected(g))
        g.addVertex(3)
        @Expect(false,GraphTests.isConnectedUnDirected(g))
        g.addEdge(1,3)
        @Expect(GraphTests.isConnectedUnDirected(g))
        
    }

    @TestCase
    public func testIsTree(){
        let g: Graph<Int, DefaultEdge<Int>> = Pseudograph<Int, DefaultEdge<Int>>(
            SupplierUtil<Int>.createIntegerSupplier(), SupplierUtil<Int>.createDefaultEdgeSupplier(), false)

        g.addVertex(1)
        @Expect(GraphTests.isTree(g))
        g.addVertex(2)
        @Expect(false,GraphTests.isTree(g))
        g.addEdge(1,2)
        @Expect(GraphTests.isTree(g))
        g.addVertex(3)
        @Expect(false,GraphTests.isTree(g))
        g.addEdge(1,3)
        @Expect(GraphTests.isTree(g))
        g.addEdge(2,3)
        @Expect(false,GraphTests.isTree(g))
    }
    // TODO 测试：GraphListener、testIsConnected,其他图生成器相关方法等
}
