package cjgrapht.test.alg.shortestpath

import cjgrapht.alg.shortestpath.*
import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import std.collection.*
import std.math.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class DijkstraManyToManyShortestPathsTest {
    protected func getAlgorithm(graph: Graph<Int, DefaultWeightedEdge<String>>): ManyToManyShortestPathsAlgorithm<Int64, DefaultWeightedEdge<String>> {
        return DijkstraManyToManyShortestPaths(graph)
    }

    @TestCase
    protected func testNoPath() {
        // 创建一个有向加权多重图
        let graph = DirectedMultigraph<Int64, DefaultWeightedEdge<String>>({=> DefaultWeightedEdge<String>()})

        // 添加顶点
        graph.addVertex(1)
        graph.addVertex(2)

        // 获取多对多最短路径算法并计算最短路径
        let sources = ArrayList<Int64>()
        sources.append(1)

        let targets = ArrayList<Int64>()
        targets.append(2)

        let shortestPaths = getAlgorithm(graph).getManyToManyPaths(sources, targets)

        // 断言最短路径的权重为无穷大
        @Expect(shortestPaths.getWeight(1, 2), Float64.Inf)

        // 断言最短路径不存在
        @Expect(shortestPaths.getPath(1, 2).isNone(), true)
    }

    @TestCase
    protected func testDifferentSourcesAndTargetsSimpleGraph() {
        // 获取多对多最短路径算法
        let algorithm = getAlgorithm(getSimpleGraph())

        // 计算从源节点集合到目标节点集合的最短路径
        let shortestPaths = algorithm.getManyToManyPaths(ArrayList(4, 1, 2), ArrayList(8, 9, 6))

        // 断言最短路径的权重和路径
        @Expect(shortestPaths.getWeight(4, 8), 2.0)
        match (shortestPaths.getPath(4, 8)) {
            case Some(path) => @Expect(path.getVertexList(), ArrayList(4, 5, 8))
            case None => fail("Path from 4 to 8 not found!")
        }

        @Expect(shortestPaths.getWeight(4, 9), 3.0)
        if (let Some(path) <- shortestPaths.getPath(4, 9)) {
            @Expect(path.getVertexList(), ArrayList(4, 5, 6, 9))
        } else {
            fail("Path from 4 to 9 not found!")
        }

        @Expect(shortestPaths.getWeight(4, 6), 2.0)
        if (let Some(path) <- shortestPaths.getPath(4, 6)) {
            @Expect(path.getVertexList(), ArrayList(4, 5, 6))
        } else {
            fail("Path from 4 to 6 not found!")
        }

        @Expect(shortestPaths.getWeight(1, 8), 3.0)
        if (let Some(path) <- shortestPaths.getPath(1, 8)) {
            @Expect(path.getVertexList(), ArrayList(1, 4, 5, 8))
        } else {
            fail("Path from 1 to 8 not found!")
        }

        @Expect(shortestPaths.getWeight(1, 9), 4.0)
        if (let Some(path) <- shortestPaths.getPath(1, 9)) {
            @Expect(path.getVertexList(), ArrayList(1, 4, 5, 6, 9))
        } else {
            fail("Path from 1 to 9 not found!")
        }

        @Expect(shortestPaths.getWeight(1, 6), 3.0)
        if (let Some(path) <- shortestPaths.getPath(1, 6)) {
            @Expect(path.getVertexList(), ArrayList(1, 4, 5, 6))
        } else {
            fail("Path from 1 to 6 not found!")
        }

        @Expect(shortestPaths.getWeight(2, 8), 2.0)
        if (let Some(path) <- shortestPaths.getPath(2, 8)) {
            @Expect(path.getVertexList(), ArrayList(2, 5, 8))
        } else {
            fail("Path from 2 to 8 not found!")
        }

        @Expect(shortestPaths.getWeight(2, 9), 3.0)
        if (let Some(path) <- shortestPaths.getPath(2, 9)) {
            @Expect(path.getVertexList(), ArrayList(2, 5, 6, 9))
        } else {
            fail("Path from 2 to 9 not found!")
        }

        @Expect(shortestPaths.getWeight(2, 6), 2.0)
        if (let Some(path) <- shortestPaths.getPath(2, 6)) {
            @Expect(path.getVertexList(), ArrayList(2, 5, 6))
        } else {
            fail("Path from 2 to 6 not found!")
        }
    }

    /**
     * 使用相同的源和目标顶点在由getSimpleGraph生成的图上测试提供的算法。
     */
    @TestCase
    protected func testSourcesEqualTargetsSimpleGraph() {
        // 获取多对多最短路径算法
        let algorithm = getAlgorithm(getSimpleGraph())

        // 计算从源节点集合到目标节点集合的最短路径
        let shortestPaths = algorithm.getManyToManyPaths(ArrayList(1, 5, 9), ArrayList(1, 5, 9))

        @Expect(shortestPaths.getWeight(1, 1), 0.0)
        if (let Some(path) <- shortestPaths.getPath(1, 1)) {
            @Expect(path.getVertexList(), ArrayList(1))
        } else {
            fail("Path from 1 to 1 not found!")
        }

        @Expect(shortestPaths.getWeight(5, 5), 0.0)
        if (let Some(path) <- shortestPaths.getPath(5, 5)) {
            @Expect(path.getVertexList(), ArrayList(5))
        } else {
            fail("Path from 5 to 5 not found!")
        }

        @Expect(shortestPaths.getWeight(9, 9), 0.0)
        if (let Some(path) <- shortestPaths.getPath(9, 9)) {
            @Expect(path.getVertexList(), ArrayList(9))
        } else {
            fail("Path from 9 to 9 not found!")
        }

        @Expect(shortestPaths.getWeight(1, 5), 2.0)
        if (let Some(path) <- shortestPaths.getPath(1, 5)) {
            @Expect(path.getVertexList(), ArrayList(1, 4, 5))
        } else {
            fail("Path from 1 to 5 not found!")
        }

        @Expect(shortestPaths.getWeight(5, 1), 2.0)
        if (let Some(path) <- shortestPaths.getPath(5, 1)) {
            @Expect(path.getVertexList(), ArrayList(5, 4, 1))
        } else {
            fail("Path from 5 to 1 not found!")
        }

        @Expect(shortestPaths.getWeight(1, 9), 4.0)
        if (let Some(path) <- shortestPaths.getPath(1, 9)) {
            @Expect(path.getVertexList(), ArrayList(1, 4, 5, 6, 9))
        } else {
            fail("Path from 1 to 9 not found!")
        }

        @Expect(shortestPaths.getWeight(9, 1), 4.0)
        if (let Some(path) <- shortestPaths.getPath(9, 1)) {
            @Expect(path.getVertexList(), ArrayList(9, 6, 5, 4, 1))
        } else {
            fail("Path from 9 to 1 not found!")
        }

        @Expect(shortestPaths.getWeight(5, 9), 2.0)
        if (let Some(path) <- shortestPaths.getPath(5, 9)) {
            @Expect(path.getVertexList(), ArrayList(5, 6, 9))
        } else {
            fail("Path from 5 to 9 not found!")
        }

        @Expect(shortestPaths.getWeight(9, 5), 2.0)
        if (let Some(path) <- shortestPaths.getPath(9, 5)) {
            @Expect(path.getVertexList(), ArrayList(9, 6, 5))
        } else {
            fail("Path from 9 to 5 not found!")
        }
    }

    /**
     * 为测试用例生成简单图。
     */
    protected func getSimpleGraph() : Graph<Int64, DefaultWeightedEdge<String>> {
        let graph = SimpleWeightedGraph<Int64, DefaultWeightedEdge<String>>({=> DefaultWeightedEdge<String>()})

        // 添加边和顶点，并设置边的权重
        Graphs.addEdgeWithVertices(graph, 1, 2, 3.0)
        Graphs.addEdgeWithVertices(graph, 1, 4, 1.0)

        Graphs.addEdgeWithVertices(graph, 2, 3, 3.0)
        Graphs.addEdgeWithVertices(graph, 2, 5, 1.0)

        Graphs.addEdgeWithVertices(graph, 3, 6, 1.0)

        Graphs.addEdgeWithVertices(graph, 4, 5, 1.0)
        Graphs.addEdgeWithVertices(graph, 4, 7, 1.0)

        Graphs.addEdgeWithVertices(graph, 5, 6, 1.0)
        Graphs.addEdgeWithVertices(graph, 5, 8, 1.0)

        Graphs.addEdgeWithVertices(graph, 6, 9, 1.0)

        Graphs.addEdgeWithVertices(graph, 7, 8, 3.0)
        Graphs.addEdgeWithVertices(graph, 8, 9, 3.0)

        return graph
    }
}