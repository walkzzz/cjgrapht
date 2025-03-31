package cjgrapht.test.alg.shortestpath

import cjgrapht.*
import cjgrapht.alg.interfaces.*
import cjgrapht.alg.shortestpath.*
import cjgrapht.graph.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class BhandariKDisjointShortestPathsTest {
    @TestCase
    public func testTwoDisjointPathsNegative() {
        let graph: DefaultDirectedWeightedGraph<Int64, DefaultWeightedEdge<Int64>>
            = DefaultDirectedWeightedGraph<Int64, DefaultWeightedEdge<Int64>>({=> DefaultWeightedEdge<Int64>()})

        graph.addVertex(1)
        graph.addVertex(2)
        graph.addVertex(3)
        graph.addVertex(4)
        graph.addVertex(5)
        graph.addVertex(6)

        let e12 = graph.addEdge(1, 2)
        let e23 = graph.addEdge(2, 3)
        let e34 = graph.addEdge(3, 4)
        let e15 = graph.addEdge(1, 5)
        let e53 = graph.addEdge(5, 3)
        let e26 = graph.addEdge(2, 6)
        let e64 = graph.addEdge(6, 4)

        graph.setEdgeWeight(e12.getOrThrow(), -20.0)
        graph.setEdgeWeight(e23.getOrThrow(), -1.0)
        graph.setEdgeWeight(e34.getOrThrow(), -10.0)
        graph.setEdgeWeight(e15.getOrThrow(), -2.0)
        graph.setEdgeWeight(e53.getOrThrow(), 2.0)
        graph.setEdgeWeight(e26.getOrThrow(), -3.0)
        graph.setEdgeWeight(e64.getOrThrow(), 3.0)

        let alg: BhandariKDisjointShortestPaths<Int64, DefaultWeightedEdge<Int64>>
            = BhandariKDisjointShortestPaths<Int64, DefaultWeightedEdge<Int64>>(graph)
        let pathList = alg.getPaths(1, 4, 5)

        @Expect(2, pathList.size)
        let expectedP1: GraphPath<Int64, DefaultWeightedEdge<Int64>> =
            GraphWalk<Int64, DefaultWeightedEdge<Int64>>(graph, ArrayList(1, 2, 6, 4), -20.0)
        @Expect(expectedP1.getEdgeList(), pathList[0].getEdgeList())
        @Expect(expectedP1.getVertexList(), pathList[0].getVertexList())
        @Expect(3, pathList[0].getLength())

        let pathWeight = pathList[0].getWeight()
        let difference1 = -20.0 - pathWeight
        @Expect(difference1 == 0.0)

        let expectedP2: GraphPath<Int64, DefaultWeightedEdge<Int64>> =
            GraphWalk<Int64, DefaultWeightedEdge<Int64>>(graph, ArrayList(1, 5, 3, 4), -10.0)
        @Expect(expectedP2.getEdgeList(), pathList[1].getEdgeList())
        @Expect(expectedP2.getVertexList(), pathList[1].getVertexList())
        @Expect(3, pathList[1].getLength())
        
        let actualWeight = pathList[1].getWeight()
        let difference2 = -10.0 - actualWeight
        @Expect(difference2 == 0.0)
    }

    protected func getKShortestPathAlgorithm(graph: Graph<Int64, DefaultWeightedEdge<Int64>>):
        KShortestPathAlgorithm<Int64, DefaultWeightedEdge<Int64>> {
        return BhandariKDisjointShortestPaths<Int64, DefaultWeightedEdge<Int64>>(graph)
    }

    // 以下为原抽象测试类 KDisjointShortestPathsTestCase 内容（cangjie不支持抽象测试类，故放入此子类中）
    @TestCase
    public func testSinglePath() {
        let graph: DefaultDirectedWeightedGraph<Int64, DefaultWeightedEdge<Int64>> =
            DefaultDirectedWeightedGraph<Int64, DefaultWeightedEdge<Int64>>({=> DefaultWeightedEdge<Int64>()})
        graph.addVertex(1)
        graph.addVertex(2)

        let edge = graph.addEdge(1, 2)
        graph.setEdgeWeight(edge.getOrThrow(), 8.0)
        let alg: KShortestPathAlgorithm<Int64, DefaultWeightedEdge<Int64>> = getKShortestPathAlgorithm(graph)
        let pathList: ArrayList<GraphPath<Int64, DefaultWeightedEdge<Int64>>> = alg.getPaths(1, 2, 5)

        @Expect(1, pathList.size)
        @Expect(1, pathList[0].getLength())

        var containsEdge = false
        for (e in pathList[0].getEdgeList()) {
            if (e == edge.getOrThrow()) {
                containsEdge = true
                break
            }
        }

        @Expect(containsEdge)
        @Expect(2, pathList[0].getEndVertex())
        @Expect(1, pathList[0].getStartVertex())
        @Expect(2, pathList[0].getVertexList().size)
        @Expect(pathList[0].getVertexList().contains(1))
        @Expect(pathList[0].getVertexList().contains(2))

        let difference = 8.0 - pathList[0].getWeight()
        let absoluteDifference = if (difference < 0.0) {
            -difference
        } else {
            difference
        }
        @Expect(absoluteDifference <= 0.0)
    }

    @TestCase
    public func testTwoDisjointPathsJointNode() {
        let graph: DefaultDirectedWeightedGraph<Int64, DefaultWeightedEdge<Int64>> =
            DefaultDirectedWeightedGraph<Int64, DefaultWeightedEdge<Int64>>({=> DefaultWeightedEdge<Int64>()})
        
        graph.addVertex(1)
        graph.addVertex(2)
        graph.addVertex(3)
        graph.addVertex(4)
        graph.addVertex(5)
        graph.addVertex(6)
        graph.addVertex(7)
        graph.addEdge(1, 2)
        graph.addEdge(1, 7)
        graph.addEdge(2, 3)
        graph.addEdge(7, 3)
        graph.addEdge(3, 4)
        graph.addEdge(3, 6)
        graph.addEdge(4, 5)
        graph.addEdge(6, 5)

        let alg: KShortestPathAlgorithm<Int64, DefaultWeightedEdge<Int64>> = getKShortestPathAlgorithm(graph)
        let pathList: ArrayList<GraphPath<Int64, DefaultWeightedEdge<Int64>>> = alg.getPaths(1, 5, 2)
        @Expect(2, pathList.size)
        @Expect(4, pathList[0].getLength())

        let difference1 = 4.0 - pathList[0].getWeight()
        let absoluteDifference1 = if (difference1 < 0.0) {
            -difference1
        } else {
            difference1
        }
        @Expect(absoluteDifference1 <= 0.0)
        @Expect(4, pathList[1].getLength())

        let difference2 = 4.0 - pathList[1].getWeight()
        let absoluteDifference2 = if (difference2 < 0.0) {
            -difference2
        } else {
            difference2
        }
        @Expect(absoluteDifference2 <= 0.0)

        let potentialP1_1: GraphPath<Int64, DefaultWeightedEdge<Int64>> =
            GraphWalk<Int64, DefaultWeightedEdge<Int64>>(graph, ArrayList(1, 2, 3, 4, 5), 4.0)
        let potentialP1_2: GraphPath<Int64, DefaultWeightedEdge<Int64>> =
            GraphWalk<Int64, DefaultWeightedEdge<Int64>>(graph, ArrayList(1, 2, 3, 6, 5), 4.0)
        let potentialP1_3: GraphPath<Int64, DefaultWeightedEdge<Int64>> =
            GraphWalk<Int64, DefaultWeightedEdge<Int64>>(graph, ArrayList(1, 7, 3, 4, 5), 4.0)
        let potentialP1_4: GraphPath<Int64, DefaultWeightedEdge<Int64>> =
            GraphWalk<Int64, DefaultWeightedEdge<Int64>>(graph, ArrayList(1, 7, 3, 6, 5), 4.0)

        if (pathList[0].getEdgeList() == potentialP1_1.getEdgeList() && pathList[0].getVertexList() == potentialP1_1.getVertexList()) {
            @Expect(potentialP1_4.getEdgeList(), pathList[1].getEdgeList())
            @Expect(potentialP1_4.getVertexList(), pathList[1].getVertexList())
        } else if (pathList[0].getEdgeList() == potentialP1_2.getEdgeList() && pathList[0].getVertexList() == potentialP1_2.getVertexList()) {
            @Expect(potentialP1_3.getEdgeList(), pathList[1].getEdgeList())
            @Expect(potentialP1_3.getVertexList(), pathList[1].getVertexList())
        } else if (pathList[0].getEdgeList() == potentialP1_3.getEdgeList() && pathList[0].getVertexList() == potentialP1_3.getVertexList()) {
            @Expect(potentialP1_2.getEdgeList(), pathList[1].getEdgeList())
            @Expect(potentialP1_2.getVertexList(), pathList[1].getVertexList())
        } else if (pathList[0].getEdgeList() == potentialP1_4.getEdgeList() && pathList[0].getVertexList() == potentialP1_4.getVertexList()) {
            @Expect(potentialP1_1.getEdgeList(), pathList[1].getEdgeList())
            @Expect(potentialP1_1.getVertexList(), pathList[1].getVertexList())
        } else {
            fail("Unexpected path")
        }
    }

    //TODO: 其他测试用例
} 