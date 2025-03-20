package cjgrapht.test.graph

import cjgrapht.graph.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class GraphsTest {
    private let a: String = "A"
    private let b: String = "B"
    private let c: String = "C"
    private let d: String = "D"
    private let x: String = "X"

    @TestCase
    public func failAddEdge1(): Unit {
        let graph: Graph<String, String> = SimpleGraph<String, String>({=> String()})

        graph.addVertex(a)
        graph.addVertex(b)

        let _ = @ExpectThrows[UnsupportedException](Graphs.addEdge(graph,a,b,10.0))
    }

    @TestCase
    public func failAddEdge2(): Unit {
        let graph: WeightedPseudograph<String, DefaultWeightedEdge<String>> = WeightedPseudograph<String, DefaultWeightedEdge<String>>(
            {=> DefaultWeightedEdge<String>()})

        graph.addVertex(a)
        graph.addVertex(b)
        graph.addVertex(c)

        // 两端顶点必须均存在，否则报错
        let _ = @ExpectThrows(Graphs.addEdge(graph,a,d,10.0))
    }

    @TestCase
    public func testAddEdge(): Unit {
        let graph: WeightedPseudograph<String, DefaultWeightedEdge<String>> = WeightedPseudograph<String, DefaultWeightedEdge<String>>(
            {=> DefaultWeightedEdge<String>()})

        graph.addVertex(a)
        graph.addVertex(b)

        // 添加边的返回结果可能为空，此处使用Option类型
        let eOption: ?DefaultWeightedEdge<String> = Graphs.addEdge(graph, a, b, 10.0)
        let e = eOption.getOrThrow()

        @Expect(graph.getEdgeSource(e),"A")
        @Expect(graph.getEdgeTarget(e),"B")
        @Expect(graph.getEdgeWeight(e),10.0)
    }

    @TestCase
    public func failAddEdgeWithVertices1(): Unit {
        let graph: Graph<String, DefaultEdge<String>> = SimpleGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        // 图的类型不支持添加自环边
        let _ = @ExpectThrows(Graphs.addEdgeWithVertices(graph, a, a))
    }

    @TestCase
    public func failAddEdgeWithVertices2(): Unit {
        let graph: Graph<String, String> = SimpleGraph<String, String>({=> String()})

        // edgeSupplier为空
        let _ = @ExpectThrows[IllegalArgumentException](Graphs.addEdgeWithVertices(graph, a, a))
    }

    @TestCase
    public func testAddEdgeWithVertices1(): Unit {
        let graph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        let eOption = Graphs.addEdgeWithVertices(graph, a, b)
        let e = eOption.getOrThrow()

        @Expect(graph.getEdgeSource(e),"A")
        @Expect(graph.getEdgeTarget(e),"B")
    }

    @TestCase
    public func failAddEdgeWithVertices3(): Unit {
        let targetGraph: Graph<String, DefaultEdge<String>> = SimpleGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        let sourceGraph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        sourceGraph.addVertex(a)

        let eOption = Graphs.addEdgeWithVertices(sourceGraph, a, a)
        let e = eOption.getOrThrow()

        // 目标图为简单图，不可添加源图的自环边
        let _ = @ExpectThrows(Graphs.addEdgeWithVertices(targetGraph, sourceGraph, e))
    }

    @TestCase
    public func testAddEdgeWithVertices2(): Unit {
        let targetGraph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        let sourceGraph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        sourceGraph.addVertex(a)

        let eOption = Graphs.addEdgeWithVertices(sourceGraph, a, a)
        let e = eOption.getOrThrow()

        @Expect(Graphs.addEdgeWithVertices(targetGraph, sourceGraph, e))
        @Expect(targetGraph.getEdgeSource(e),"A")
        @Expect(targetGraph.getEdgeTarget(e),"A")
    }

    @TestCase
    public func failAddGraph(): Unit {
        let sourceGraph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        let targetGraph: Graph<String, DefaultEdge<String>> = SimpleGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        // 暂无点或边可以进行添加，返回false
        @Expect(!Graphs.addGraph(targetGraph,sourceGraph))
    }

    @TestCase
    public func testAddGraph(): Unit {
        let sourceGraph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        let targetGraph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        sourceGraph.addVertex(a)
        sourceGraph.addVertex(b)
        sourceGraph.addVertex(c)

        sourceGraph.addEdge(a, a)
        sourceGraph.addEdge(a, b)

        @Expect(Graphs.addGraph(targetGraph,sourceGraph))
    }

    @TestCase
    public func failAddGraphReversed1(): Unit {
        let targetGraph: Graph<String, DefaultEdge<String>> = SimpleGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        let sourceGraph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        // 暂无点或边可以进行添加，返回false
        let _ = @ExpectThrows[IllegalArgumentException](Graphs.addGraphReversed(targetGraph, sourceGraph))
    }

    @TestCase
    public func failAddGraphReversed2(): Unit {
        let targetGraph: Graph<String, DefaultEdge<String>> = SimpleGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        let sourceGraph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        sourceGraph.addVertex(a)
        sourceGraph.addVertex(b)
        sourceGraph.addVertex(c)

        sourceGraph.addEdge(a, a)
        sourceGraph.addEdge(a, b)

        // 目标图的类型不允许加入自环
        let _ = @ExpectThrows(Graphs.addGraphReversed(targetGraph, sourceGraph))
    }

    @TestCase
    public func testAddGraphReversed(): Unit {
        let targetGraph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        let sourceGraph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        sourceGraph.addVertex(a)
        sourceGraph.addVertex(b)
        sourceGraph.addVertex(c)

        sourceGraph.addEdge(a, b)

        let resultGraph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        resultGraph.addVertex(a)
        resultGraph.addVertex(b)
        resultGraph.addVertex(c)

        resultGraph.addEdge(b, a)

        Graphs.addGraphReversed(targetGraph, sourceGraph)
        @Expect(judge(targetGraph, resultGraph))
    }

    @TestCase
    public func failAddAllEdges(): Unit {
        let targetGraph: Graph<String, DefaultEdge<String>> = SimpleGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        let sourceGraph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        @Expect(!Graphs.addAllEdges(targetGraph, sourceGraph,sourceGraph.edgeSet()))
    }

    @TestCase
    public func testAddAllEdges(): Unit {
        let targetGraph: Graph<String, DefaultEdge<String>> = SimpleGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        let sourceGraph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        sourceGraph.addVertex(a)
        sourceGraph.addVertex(b)
        sourceGraph.addVertex(c)

        sourceGraph.addEdge(a, b)
        sourceGraph.addEdge(a, c)

        @Expect(Graphs.addAllEdges(targetGraph, sourceGraph,sourceGraph.edgeSet()))
    }

    @TestCase
    public func failAddAllVertices(): Unit {
        let targetGraph: Graph<String, DefaultEdge<String>> = SimpleGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        let sourceGraph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        @Expect(!Graphs.addAllVertices(targetGraph, sourceGraph.vertexSet()))
    }

    @TestCase
    public func testAddAllVertices(): Unit {
        let targetGraph: Graph<String, DefaultEdge<String>> = SimpleGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        let sourceGraph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        sourceGraph.addVertex(a)
        sourceGraph.addVertex(b)
        sourceGraph.addVertex(c)

        sourceGraph.addEdge(a, b)
        sourceGraph.addEdge(a, c)

        @Expect(Graphs.addAllVertices(targetGraph, sourceGraph.vertexSet()))
    }

    @TestCase
    public func testNeighborListOf(): Unit {
        let graph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        let expectNeighbors = ArrayList<String>([b, c])

        graph.addVertex(a)
        graph.addVertex(b)
        graph.addVertex(c)

        graph.addEdge(a, b)
        graph.addEdge(a, c)

        @Expect(Graphs.neighborListOf(graph, a) == expectNeighbors)
    }

    @TestCase
    public func testNeighborSetOf(): Unit {
        let graph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        let expectNeighbors = HashSet<String>([b, c])
        let actualNeighbors = HashSet<String>()

        graph.addVertex(a)
        graph.addVertex(b)
        graph.addVertex(c)

        graph.addEdge(a, b)
        graph.addEdge(a, c)

        let result = Graphs.neighborSetOf(graph, a)
        for (i in result) {
            actualNeighbors.put(i)
        }
        @Expect(actualNeighbors == expectNeighbors)
    }

    @TestCase
    public func failTestIncidence(): Unit {
        let graph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        graph.addVertex(a)
        graph.addVertex(b)
        graph.addVertex(d)

        let eOption = graph.addEdge(a, b)
        let e = eOption.getOrThrow()

        @Expect(!Graphs.testIncidence(graph,e,d))
    }

    @TestCase
    public func testTestIncidence(): Unit {
        let graph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        graph.addVertex(a)
        graph.addVertex(b)
        graph.addVertex(d)

        let eOption = graph.addEdge(a, b)
        let e = eOption.getOrThrow()

        @Expect(Graphs.testIncidence(graph,e,b))
    }

    @TestCase
    public func failGetOppositeVertex(): Unit {
        let graph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        graph.addVertex(a)
        graph.addVertex(b)
        graph.addVertex(d)

        let eOption = graph.addEdge(a, b)
        let e = eOption.getOrThrow()

        @Expect(d != Graphs.getOppositeVertex(graph,e,a))
        @Expect(d != Graphs.getOppositeVertex(graph,e,b))
    }

    @TestCase
    public func testGetOppositeVertex(): Unit {
        let graph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        graph.addVertex(a)
        graph.addVertex(b)
        graph.addVertex(d)

        let eOption = graph.addEdge(a, b)
        let e = eOption.getOrThrow()

        @Expect(b == Graphs.getOppositeVertex(graph,e,a))
        @Expect(a == Graphs.getOppositeVertex(graph,e,b))
    }

    @TestCase
    public func testPredecessorListOf(): Unit {
        let graph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        let expectPredecessor = ArrayList<String>([b, c])

        graph.addVertex(a)
        graph.addVertex(b)
        graph.addVertex(c)

        graph.addEdge(b, a)
        graph.addEdge(c, a)

        let Predecessor = Graphs.predecessorListOf(graph, a)
        @Expect(Predecessor == expectPredecessor)
    }

    @TestCase
    public func testSuccessorListOf(): Unit {
        let graph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        let expectSuccessor = ArrayList<String>([b, c])

        graph.addVertex(a)
        graph.addVertex(b)
        graph.addVertex(c)

        graph.addEdge(a, b)
        graph.addEdge(a, c)

        let Successor = Graphs.successorListOf(graph, a)
        @Expect(Successor == expectSuccessor)
    }

    @TestCase
    public func removeVertex_vertexNotFound(): Unit {
        let graph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        graph.addVertex(a)
        graph.addVertex(b)
        graph.addVertex(c)
        graph.addVertex(d)

        graph.addEdge(a, b)
        graph.addEdge(b, c)
        graph.addEdge(b, d)

        let expectedGraph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        expectedGraph.addVertex(a)
        expectedGraph.addVertex(b)
        expectedGraph.addVertex(c)
        expectedGraph.addVertex(d)

        expectedGraph.addEdge(a, b)
        expectedGraph.addEdge(b, c)
        expectedGraph.addEdge(b, d)

        let vertexHasBeenRemoved = Graphs.removeVertexAndPreserveConnectivity(graph, x)
        @Expect(judge(expectedGraph, graph))
        @Expect(!vertexHasBeenRemoved)
    }

    @TestCase
    public func removeVertex00(): Unit {
        let graph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        graph.addVertex(a)
        graph.addVertex(b)
        graph.addVertex(c)
        graph.addVertex(d)

        graph.addEdge(a, b)
        graph.addEdge(b, c)
        graph.addEdge(b, d)

        let expectedGraph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        expectedGraph.addVertex(a)
        expectedGraph.addVertex(c)
        expectedGraph.addVertex(d)

        expectedGraph.addEdge(a, c)
        expectedGraph.addEdge(a, d)

        let vertexHasBeenRemoved = Graphs.removeVertexAndPreserveConnectivity(graph, b)
        @Expect(judge(expectedGraph, graph))
        @Expect(vertexHasBeenRemoved)
    }

    @TestCase
    public func removeVertex01(): Unit {
        let graph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        graph.addVertex(a)
        graph.addVertex(b)

        graph.addEdge(a, b)

        let expectedGraph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        expectedGraph.addVertex(b)

        let vertexHasBeenRemoved = Graphs.removeVertexAndPreserveConnectivity(graph, a)
        @Expect(judge(expectedGraph, graph))
        @Expect(vertexHasBeenRemoved)
    }

    @TestCase
    public func removeVertex02(): Unit {
        let graph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        graph.addVertex(a)
        graph.addVertex(b)

        graph.addEdge(a, b)

        let expectedGraph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        expectedGraph.addVertex(a)

        let vertexHasBeenRemoved = Graphs.removeVertexAndPreserveConnectivity(graph, b)
        @Expect(judge(expectedGraph, graph))
        @Expect(vertexHasBeenRemoved)
    }

    @TestCase
    public func removeVertex_Iterable(): Unit {
        let graph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        let vertices = ArrayList<String>([b, c])

        graph.addVertex(a)
        graph.addVertex(b)
        graph.addVertex(c)
        graph.addVertex(d)

        graph.addEdge(a, b)
        graph.addEdge(a, c)
        graph.addEdge(c, d)

        let expectedGraph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        expectedGraph.addVertex(a)
        expectedGraph.addVertex(d)
        expectedGraph.addEdge(a, d)

        let vertexHasBeenRemoved = Graphs.removeVertexAndPreserveConnectivity(graph, vertices)
        @Expect(judge(expectedGraph, graph))
        @Expect(vertexHasBeenRemoved)
    }

    @TestCase
    public func testAddOutgoingEdges(): Unit {
        let graph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        graph.addVertex(b)

        let expectedGraph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        expectedGraph.addVertex(a)
        expectedGraph.addVertex(b)
        expectedGraph.addVertex(c)

        expectedGraph.addEdge(a, b)
        expectedGraph.addEdge(a, c)

        let targets = ArrayList<String>()
        targets.append(b)
        targets.append(c)

        Graphs.addOutgoingEdges(graph, a, targets)

        @Expect(judge(expectedGraph, graph))
    }

    @TestCase
    public func testAddIncomingEdges(): Unit {
        let graph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        graph.addVertex(b)

        let expectedGraph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        expectedGraph.addVertex(a)
        expectedGraph.addVertex(b)
        expectedGraph.addVertex(c)

        expectedGraph.addEdge(b, a)
        expectedGraph.addEdge(c, a)

        let targets = ArrayList<String>()
        targets.append(b)
        targets.append(c)

        Graphs.addIncomingEdges(graph, a, targets)

        @Expect(judge(expectedGraph, graph))
    }

    @TestCase
    public func testVertexHasSuccessors(): Unit {
        let graph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        graph.addVertex(a)
        graph.addVertex(b)
        graph.addVertex(c)

        graph.addEdge(a, a)
        graph.addEdge(a, c)

        let testGraph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        testGraph.addVertex(a)
        testGraph.addVertex(b)
        testGraph.addVertex(c)

        testGraph.addEdge(a, a)
        testGraph.addEdge(a, c)

        @Expect(judge(graph, testGraph))
    }

    @TestCase
    public func failVertexHasSuccessors(): Unit {
        let graph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        graph.addVertex(a)
        graph.addVertex(b)

        graph.addEdge(a, b)

        @Expect(!Graphs.vertexHasSuccessors(graph,b))
    }

    @TestCase
    public func failVertexHasPredecessors(): Unit {
        let graph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        graph.addVertex(a)
        graph.addVertex(b)

        graph.addEdge(a, b)

        @Expect(!Graphs.vertexHasPredecessors(graph,a))
    }

    @TestCase
    public func testVertexHasPredecessors(): Unit {
        let graph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        graph.addVertex(a)
        graph.addVertex(b)

        graph.addEdge(a, b)

        @Expect(Graphs.vertexHasPredecessors(graph,b))
    }

    @TestCase
    public func testJudge(): Unit {
        let graph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        graph.addVertex(a)
        graph.addVertex(b)
        graph.addVertex(c)

        graph.addEdge(a, a)
        graph.addEdge(a, c)

        let testGraph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        testGraph.addVertex(a)
        testGraph.addVertex(b)
        testGraph.addVertex(c)

        testGraph.addEdge(a, a)
        testGraph.addEdge(a, c)

        @Expect(judge(graph, testGraph))
    }

    @TestCase
    public func failJudge(): Unit {
        let graph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        graph.addVertex(a)
        graph.addVertex(b)

        graph.addEdge(a, a)
        graph.addEdge(a, b)

        let testGraph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        testGraph.addVertex(a)
        testGraph.addVertex(b)
        testGraph.addVertex(c)
        testGraph.addEdge(c, b)
        testGraph.addEdge(a, c)

        @Expect(!judge(graph, testGraph))
    }

    private func judge(graph: Graph<String, DefaultEdge<String>>, expectedGraph: Graph<String, DefaultEdge<String>>): Bool {
        // 检查两个图的节点数以及边数是否一致
        if (!graph.vertexSet().size == expectedGraph.vertexSet().size || !graph.edgeSet().size == expectedGraph
            .edgeSet()
            .size) {
            return false
        }

        let actualVertexs = HashSet<String>()
        let expectedVertexs = HashSet<String>()
        let actualEdges = HashSet<String>()
        let expectedEdges = HashSet<String>()

        // 将两个图点的集合进行比较
        for (vertex in graph.vertexSet()) {
            let key = "${vertex}"
            actualVertexs.put(key)
        }
        for (vertex in expectedGraph.vertexSet()) {
            let key = "${vertex}"
            expectedVertexs.put(key)
        }

        // 若点集不一致则说明两图不相等
        if (actualVertexs != expectedVertexs) {
            return false
        }

        // 将两个图边的集合进行比较
        for (edge in graph.edgeSet()) {
            let s = graph.getEdgeSource(edge)
            let t = graph.getEdgeTarget(edge)

            let key = "${s},${t}"
            actualEdges.put(key)
        }
        for (edge in expectedGraph.edgeSet()) {
            let s = expectedGraph.getEdgeSource(edge)
            let t = expectedGraph.getEdgeTarget(edge)

            let key = "${s},${t}"
            expectedEdges.put(key)
        }

        // 若边的集合也相等则可以说明两图相等
        return actualEdges == expectedEdges
    }

    // TODO 测试：AsUndirectedGraph、VertexToIntegerMapping类以及predicate接口相关的方法
}
