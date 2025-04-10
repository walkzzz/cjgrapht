package cjgrapht.test.alg.shortestpath

import cjgrapht.*
import cjgrapht.generate.*
import cjgrapht.alg.interfaces.*
import cjgrapht.alg.shortestpath.*
import cjgrapht.graph.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class BhandariKDisjointShortestPathsTest {
    /**
     * Tests two joint paths from 1 to 4, negative edges exist in path.
     * 
     * Edges expected in path 1 --------------- {@literal 1 --> 2}, w=-1 {@literal 2 --> 6}, w=-3
     * {@literal 6 --> 4}, w= 3
     * 
     * Edges expected in path 2 --------------- {@literal 1 --> 5}, w=-2 {@literal 5 --> 3}, w= 2
     * {@literal 3 --> 4}, w=-1
     * 
     * Edges expected in no path --------------- {@literal 2 --> 3}, w=-1
     * 
     */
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

    protected func getKShortestPathAlgorithm<V, E>(graph: Graph<V, E>):
        KShortestPathAlgorithm<V, E> where E <: Equatable<E> & ToString & Hashable, V <: Equatable<V> & ToString & Hashable {
        return BhandariKDisjointShortestPaths<V, E>(graph)
    }

    // 以下为原抽象测试类 KDisjointShortestPathsTestCase 内容（cangjie不支持抽象测试类，故放入此子类中）
    
    /**
     * Tests single path
     * 
     * Edges expected in path --------------- {@literal 1 --> 2}
     */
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

    /**
     * Tests two disjoint paths traversing common vertex.
     * 
     * Expected path 1 --------------- {@literal 1 --> 2 --> 3 --> 4 --> 5}
     * 
     * Expected path 2 --------------- {@literal 1 --> 7 --> 3 --> 6 --> 5}
     * 
     */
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

    /**
     * Tests two disjoint paths from 1 to 3
     * 
     * Edges expected in path 1 --------------- {@literal 1 --> 3}
     * 
     * Edges expected in path 2 --------------- {@literal 1 --> 2} {@literal 2 --> 3}
     * 
     */
    @TestCase
    public func testTwoDisjointPaths() {
        let graph: DefaultDirectedWeightedGraph<Int64, DefaultWeightedEdge<Int64>> =
            DefaultDirectedWeightedGraph<Int64, DefaultWeightedEdge<Int64>>({=> DefaultWeightedEdge<Int64>()})
        
        graph.addVertex(1)
        graph.addVertex(2)
        graph.addVertex(3)
        graph.addEdge(1, 2)
        graph.addEdge(2, 3)
        graph.addEdge(1, 3)

        let alg: KShortestPathAlgorithm<Int64, DefaultWeightedEdge<Int64>> = getKShortestPathAlgorithm(graph)

        let pathList: ArrayList<GraphPath<Int64, DefaultWeightedEdge<Int64>>> = alg.getPaths(1, 3, 5)

        @Expect(2, pathList.size)

        let expectedP1: GraphPath<Int64, DefaultWeightedEdge<Int64>>  =
            GraphWalk<Int64, DefaultWeightedEdge<Int64>>(graph, ArrayList(1, 3), 1.0)
        @Expect(expectedP1.getEdgeList() , pathList[0].getEdgeList())
        @Expect(expectedP1.getVertexList() , pathList[0].getVertexList())
        @Expect(1, pathList[0].getLength())
        let difference3 = 1.0 - pathList[0].getWeight()
        let absoluteDifference3 = if (difference3 < 0.0) {
            -difference3
        } else {
            difference3
        }
        @Expect(absoluteDifference3 <= 0.0)

        let expectedP2: GraphPath<Int64, DefaultWeightedEdge<Int64>> =
            GraphWalk<Int64, DefaultWeightedEdge<Int64>>(graph, ArrayList(1, 2, 3), 2.0)
        @Expect(expectedP2.getEdgeList() , pathList[1].getEdgeList())
        @Expect(expectedP2.getVertexList() , pathList[1].getVertexList())
        @Expect(2, pathList[1].getLength())
        let difference4 = 2.0 - pathList[1].getWeight()
        let absoluteDifference4 = if (difference4 < 0.0) {
            -difference4
        } else {
            difference4
        }
        @Expect(absoluteDifference4 <= 0.0)
    }

    @TestCase
    public func testDisconnectedGraph() {
        let graph: Graph<Int64, DefaultWeightedEdge<Int64>> = createDisconnectedGraph()

        let alg: KShortestPathAlgorithm<Int64, DefaultWeightedEdge<Int64>> = getKShortestPathAlgorithm(graph)

        let pathList: ArrayList<GraphPath<Int64, DefaultWeightedEdge<Int64>>> = alg.getPaths(1, 3, 5)

        @Expect(2, pathList.size)

        let expectedP1: GraphPath<Int64, DefaultWeightedEdge<Int64>> =
            GraphWalk<Int64, DefaultWeightedEdge<Int64>>(graph, ArrayList(1, 2, 3), 3.0)
        @Expect(expectedP1.getEdgeList(), pathList[0].getEdgeList())
        @Expect(expectedP1.getVertexList(), pathList[0].getVertexList())
        @Expect(2, pathList[0].getLength())
        let difference5 = 3.0 - pathList[0].getWeight()
        let absoluteDifference5 = if (difference5 < 0.0) {
            -difference5
        } else {
            difference5
        }
        @Expect(absoluteDifference5 <= 0.0)

        let expectedP2: GraphPath<Int64, DefaultWeightedEdge<Int64>> =
            GraphWalk<Int64, DefaultWeightedEdge<Int64>>(graph, ArrayList(1, 3), 4.0)
        @Expect(expectedP2.getEdgeList(), pathList[1].getEdgeList())
        @Expect(expectedP2.getVertexList(), pathList[1].getVertexList())
        @Expect(1, pathList[1].getLength())
        let difference6 = 4.0 - pathList[1].getWeight()
        let absoluteDifference6 = if (difference6 < 0.0) {
            -difference6
        } else {
            difference6
        }
        @Expect(absoluteDifference6 <= 0.0)
    }

    private func createDisconnectedGraph(): Graph<Int64, DefaultWeightedEdge<Int64>> {
        let graph: DefaultDirectedWeightedGraph<Int64, DefaultWeightedEdge<Int64>> =
            DefaultDirectedWeightedGraph<Int64, DefaultWeightedEdge<Int64>>({=> DefaultWeightedEdge<Int64>()})
        
        graph.addVertex(1)
        graph.addVertex(2)
        graph.addVertex(3)
        graph.addVertex(4)
        graph.addVertex(5)
        graph.addVertex(6)

        let edge1 = graph.addEdge(1, 2)
        graph.setEdgeWeight(edge1.getOrThrow(), 2.0)
        let edge2 = graph.addEdge(2, 1)
        graph.setEdgeWeight(edge2.getOrThrow(), 2.0)

        let edge3 = graph.addEdge(2, 3)
        graph.setEdgeWeight(edge3.getOrThrow(), 1.0)
        let edge4 = graph.addEdge(3, 2)
        graph.setEdgeWeight(edge4.getOrThrow(), 1.0)

        let edge5 = graph.addEdge(3, 1)
        graph.setEdgeWeight(edge5.getOrThrow(), 4.0)
        let edge6 = graph.addEdge(1, 3)
        graph.setEdgeWeight(edge6.getOrThrow(), 4.0)

        let edge7 = graph.addEdge(4, 5)
        graph.setEdgeWeight(edge7.getOrThrow(), 7.0)
        let edge8 = graph.addEdge(5, 6)
        graph.setEdgeWeight(edge8.getOrThrow(), 8.0)
        let edge9 = graph.addEdge(6, 4)
        graph.setEdgeWeight(edge9.getOrThrow(), 9.0)

        return graph
    }

    /**
     * Tests two joint paths from 1 to 4, merge paths is not required.
     * 
     * Edges expected in path 1 --------------- {@literal 1 --> 2}, w=1 {@literal 2 --> 6}, w=1
     * {@literal 6 --> 4}, w=1
     * 
     * Edges expected in path 2 --------------- {@literal 1 --> 5}, w=2 {@literal 5 --> 3}, w=2
     * {@literal 3 --> 4}, w=2
     * 
     * Edges expected in no path --------------- {@literal 2 --> 3}, w=3
     * 
     */
    @TestCase
    public func testTwoDisjointPathsNoNeedToMerge() {
        let graph: DefaultDirectedWeightedGraph<Int64, DefaultWeightedEdge<Int64>> =
            DefaultDirectedWeightedGraph<Int64, DefaultWeightedEdge<Int64>>({=> DefaultWeightedEdge<Int64>()})
        
        graph.addVertex(1)
        graph.addVertex(2)
        graph.addVertex(3)
        graph.addVertex(4)
        graph.addVertex(5)
        graph.addVertex(6)

        let e12 = graph.addEdge(1, 2)
        // this edge should not be used
        let e23 = graph.addEdge(2, 3)
        let e34 = graph.addEdge(3, 4)
        let e15 = graph.addEdge(1, 5)
        let e53 = graph.addEdge(5, 3)
        let e26 = graph.addEdge(2, 6)
        let e64 = graph.addEdge(6, 4)

        graph.setEdgeWeight(e12.getOrThrow(), 1.0)
        graph.setEdgeWeight(e23.getOrThrow(), 3.0)
        graph.setEdgeWeight(e34.getOrThrow(), 2.0)
        graph.setEdgeWeight(e15.getOrThrow(), 2.0)
        graph.setEdgeWeight(e53.getOrThrow(), 2.0)
        graph.setEdgeWeight(e26.getOrThrow(), 1.0)
        graph.setEdgeWeight(e64.getOrThrow(), 1.0)

        let alg: KShortestPathAlgorithm<Int64, DefaultWeightedEdge<Int64>> = getKShortestPathAlgorithm(graph)

        let pathList: ArrayList<GraphPath<Int64, DefaultWeightedEdge<Int64>>> = alg.getPaths(1, 4, 5)

        @Expect(2, pathList.size)

        let expectedP1: GraphPath<Int64, DefaultWeightedEdge<Int64>> =
            GraphWalk<Int64, DefaultWeightedEdge<Int64>>(graph, ArrayList(1, 2, 6, 4), 3.0)
        @Expect(expectedP1.getEdgeList(), pathList[0].getEdgeList())
        @Expect(expectedP1.getVertexList(), pathList[0].getVertexList())
        @Expect(3, pathList[0].getLength())
        let difference7 = 3.0 - pathList[0].getWeight()
        let absoluteDifference7 = if (difference7 < 0.0) {
            -difference7
        } else {
            difference7
        }
        @Expect(absoluteDifference7 <= 0.0)

        let expectedP2: GraphPath<Int64, DefaultWeightedEdge<Int64>> =
            GraphWalk<Int64, DefaultWeightedEdge<Int64>>(graph, ArrayList(1, 5, 3, 4), 6.0)
        @Expect(expectedP2.getEdgeList(), pathList[1].getEdgeList())
        @Expect(expectedP2.getVertexList(), pathList[1].getVertexList())
        @Expect(3, pathList[1].getLength())
        let difference8 = 6.0 - pathList[1].getWeight()
        let absoluteDifference8 = if (difference8 < 0.0) {
            -difference8
        } else {
            difference8
        }
        @Expect(absoluteDifference8 <= 0.0)
    }

    /**
     * Tests two joint paths from 1 to 4, merge paths is required.
     * 
     * Edges expected in path 1 --------------- {@literal 1 --> 2}, w=1 {@literal 2 --> 6}, w=2
     * {@literal 6 --> 4}, w=2
     * 
     * Edges expected in path 2 --------------- {@literal 1 --> 5}, w=1 {@literal 5 --> 3}, w=3
     * {@literal 3 --> 4}, w=3
     * 
     * Edges expected in no path --------------- {@literal 2 --> 3}, w=1
     * 
     */
    @TestCase
    public func testTwoDisjointPathsNeedToMerge() {
        let graph: DefaultDirectedWeightedGraph<Int64, DefaultWeightedEdge<Int64>> =
            DefaultDirectedWeightedGraph<Int64, DefaultWeightedEdge<Int64>>({=> DefaultWeightedEdge<Int64>()})

        graph.addVertex(1)
        graph.addVertex(2)
        graph.addVertex(3)
        graph.addVertex(4)
        graph.addVertex(5)
        graph.addVertex(6)

        let e12 = graph.addEdge(1, 2)
        // this edge should not be used
        let e23 = graph.addEdge(2, 3)
        let e34 = graph.addEdge(3, 4)
        let e15 = graph.addEdge(1, 5)
        let e53 = graph.addEdge(5, 3)
        let e26 = graph.addEdge(2, 6)
        let e64 = graph.addEdge(6, 4)

        graph.setEdgeWeight(e12.getOrThrow(), 1.0)
        graph.setEdgeWeight(e23.getOrThrow(), 1.0)
        graph.setEdgeWeight(e34.getOrThrow(), 1.0)
        graph.setEdgeWeight(e15.getOrThrow(), 3.0)
        graph.setEdgeWeight(e53.getOrThrow(), 3.0)
        graph.setEdgeWeight(e26.getOrThrow(), 2.0)
        graph.setEdgeWeight(e64.getOrThrow(), 2.0)

        let alg: KShortestPathAlgorithm<Int64, DefaultWeightedEdge<Int64>> = getKShortestPathAlgorithm(graph)

        let pathList: ArrayList<GraphPath<Int64, DefaultWeightedEdge<Int64>>> = alg.getPaths(1, 4, 5)

        @Expect(2, pathList.size)

        let expectedP1: GraphPath<Int64, DefaultWeightedEdge<Int64>> =
            GraphWalk<Int64, DefaultWeightedEdge<Int64>>(graph, ArrayList(1, 2, 6, 4), 5.0)
        @Expect(expectedP1.getEdgeList(), pathList[0].getEdgeList())
        @Expect(expectedP1.getVertexList(), pathList[0].getVertexList())
        @Expect(3, pathList[0].getLength())
        let difference1 = 5.0 - pathList[0].getWeight()
        let absoluteDifference1 = if (difference1 < 0.0) {
            -difference1
        } else {
            difference1
        }
        @Expect(absoluteDifference1 <= 0.0)

        let expectedP2: GraphPath<Int64, DefaultWeightedEdge<Int64>> =
            GraphWalk<Int64, DefaultWeightedEdge<Int64>>(graph, ArrayList(1, 5, 3, 4), 7.0)
        @Expect(expectedP2.getEdgeList(), pathList[1].getEdgeList())
        @Expect(expectedP2.getVertexList(), pathList[1].getVertexList())
        @Expect(3, pathList[1].getLength())
        let difference2 = 7.0 - pathList[1].getWeight()
        let absoluteDifference2 = if (difference2 < 0.0) {
            -difference2
        } else {
            difference2
        }
        @Expect(absoluteDifference2 <= 0.0)
    }

    /**
     * Tests two joint paths from 1 to 4, reversed edges already exist in graph so not added when
     * preparing for next phase.
     * 
     * Edges expected in path 1 --------------- {@literal 1 --> 2}, w=1 {@literal 2 --> 6}, w=2
     * {@literal 6 --> 4}, w=2
     * 
     * Edges expected in path 2 --------------- {@literal 1 --> 5}, w=1 {@literal 5 --> 3}, w=3
     * {@literal 3 --> 4}, w=3
     * 
     * Edges expected in no path --------------- {@literal 2 --> 3}, w=1
     * 
     */
    @TestCase
    public func testTwoDisjointPathsWithReversedEdgesExist() {
        let graph: DefaultDirectedWeightedGraph<Int64, DefaultWeightedEdge<Int64>> =
            DefaultDirectedWeightedGraph<Int64, DefaultWeightedEdge<Int64>>({=> DefaultWeightedEdge<Int64>()})
        
        graph.addVertex(1)
        graph.addVertex(2)
        graph.addVertex(3)
        graph.addVertex(4)
        graph.addVertex(5)
        graph.addVertex(6)

        let e12 = graph.addEdge(1, 2)
        // this edge should not be used
        let e23 = graph.addEdge(2, 3)
        let e34 = graph.addEdge(3, 4)
        let e15 = graph.addEdge(1, 5)
        let e53 = graph.addEdge(5, 3)
        let e26 = graph.addEdge(2, 6)
        let e64 = graph.addEdge(6, 4)

        let e21 = graph.addEdge(2, 1)
        // this edge should not be used
        let e32 = graph.addEdge(3, 2)
        let e43 = graph.addEdge(4, 3)
        let e51 = graph.addEdge(5, 1)
        let e35 = graph.addEdge(3, 5)
        let e62 = graph.addEdge(6, 2)
        let e46 = graph.addEdge(4, 6)

        graph.setEdgeWeight(e12.getOrThrow(), 1.0)
        graph.setEdgeWeight(e23.getOrThrow(), 1.0)
        graph.setEdgeWeight(e34.getOrThrow(), 1.0)
        graph.setEdgeWeight(e15.getOrThrow(), 3.0)
        graph.setEdgeWeight(e53.getOrThrow(), 3.0)
        graph.setEdgeWeight(e26.getOrThrow(), 2.0)
        graph.setEdgeWeight(e64.getOrThrow(), 2.0)

        graph.setEdgeWeight(e21.getOrThrow(), 1.0)
        graph.setEdgeWeight(e32.getOrThrow(), 1.0)
        graph.setEdgeWeight(e43.getOrThrow(), 1.0)
        graph.setEdgeWeight(e51.getOrThrow(), 3.0)
        graph.setEdgeWeight(e35.getOrThrow(), 3.0)
        graph.setEdgeWeight(e62.getOrThrow(), 2.0)
        graph.setEdgeWeight(e46.getOrThrow(), 2.0)

        let alg: KShortestPathAlgorithm<Int64, DefaultWeightedEdge<Int64>> = getKShortestPathAlgorithm(graph)

        let pathList: ArrayList<GraphPath<Int64, DefaultWeightedEdge<Int64>>> = alg.getPaths(1, 4, 5)

        @Expect(2, pathList.size)

        let expectedP1: GraphPath<Int64, DefaultWeightedEdge<Int64>> =
            GraphWalk<Int64, DefaultWeightedEdge<Int64>>(graph, ArrayList(1, 2, 6, 4), 5.0)
        @Expect(expectedP1.getEdgeList(), pathList[0].getEdgeList())
        @Expect(expectedP1.getVertexList(), pathList[0].getVertexList())
        @Expect(3, pathList[0].getLength())
        let difference1 = 5.0 - pathList[0].getWeight()
        let absoluteDifference1 = if (difference1 < 0.0) {
            -difference1
        } else {
            difference1
        }
        @Expect(absoluteDifference1 <= 0.0)

        let expectedP2: GraphPath<Int64, DefaultWeightedEdge<Int64>> =
            GraphWalk<Int64, DefaultWeightedEdge<Int64>>(graph, ArrayList(1, 5, 3, 4), 7.0)
        @Expect(expectedP2.getEdgeList(), pathList[1].getEdgeList())
        @Expect(expectedP2.getVertexList(), pathList[1].getVertexList())
        @Expect(3, pathList[1].getLength())
        let difference2 = 7.0 - pathList[1].getWeight()
        let absoluteDifference2 = if (difference2 < 0.0) {
            -difference2
        } else {
            difference2
        }
        @Expect(absoluteDifference2 <= 0.0)
    }

    private func createThreeDisjointPathsGraph(): Graph<Int64, DefaultWeightedEdge<Int64>> {
        let graph: DefaultDirectedWeightedGraph<Int64, DefaultWeightedEdge<Int64>> =
            DefaultDirectedWeightedGraph<Int64, DefaultWeightedEdge<Int64>>({=> DefaultWeightedEdge<Int64>()})

        graph.addVertex(1)
        graph.addVertex(2)
        graph.addVertex(3)
        graph.addVertex(4)
        graph.addVertex(5)

        let e12 = graph.addEdge(1, 2)
        let e25 = graph.addEdge(2, 5)
        let e13 = graph.addEdge(1, 3)
        let e35 = graph.addEdge(3, 5)
        let e14 = graph.addEdge(1, 4)
        let e45 = graph.addEdge(4, 5)
        let e23 = graph.addEdge(2, 3)
        let e34 = graph.addEdge(3, 4)

        graph.setEdgeWeight(e12.getOrThrow(), 1.0)
        graph.setEdgeWeight(e25.getOrThrow(), 6.0)
        graph.setEdgeWeight(e13.getOrThrow(), 4.0)
        graph.setEdgeWeight(e35.getOrThrow(), 5.0)
        graph.setEdgeWeight(e14.getOrThrow(), 4.0)
        graph.setEdgeWeight(e45.getOrThrow(), 1.0)
        graph.setEdgeWeight(e23.getOrThrow(), 1.0)
        graph.setEdgeWeight(e34.getOrThrow(), 1.0)

        return graph
    }

    /**
     * Tests three joint paths from 1 to 5.
     * <p>
     * Edges expected in path 1 --------------- {@literal 1 --> 4}, w=4 {@literal 4 --> 5}, w=1
     * <p>
     * Edges expected in path 2 --------------- {@literal 1 --> 2}, w=1 {@literal 2 --> 5}, w=6
     * <p>
     * Edges expected in path 3 --------------- {@literal 1 --> 3}, w=4 {@literal 3 --> 5}, w=5
     * <p>
     * Edges expected in no path --------------- {@literal 2 --> 3}, w=1 {@literal 3 --> 4}, w=1
     */
    @TestCase
    public func testThreeDisjointPaths() {
        let graph: Graph<Int64, DefaultWeightedEdge<Int64>> = createThreeDisjointPathsGraph()

        let alg: KShortestPathAlgorithm<Int64, DefaultWeightedEdge<Int64>> = getKShortestPathAlgorithm(graph)

        let pathList: ArrayList<GraphPath<Int64, DefaultWeightedEdge<Int64>>> = alg.getPaths(1, 5, 5)

        @Expect(3, pathList.size)

        let expectedP1: GraphPath<Int64, DefaultWeightedEdge<Int64>> =
            GraphWalk<Int64, DefaultWeightedEdge<Int64>>(graph, ArrayList(1, 4, 5), 5.0)
        @Expect(expectedP1.getEdgeList(), pathList[0].getEdgeList())
        @Expect(expectedP1.getVertexList(), pathList[0].getVertexList())
        @Expect(2, pathList[0].getLength())
        let difference1 = 5.0 - pathList[0].getWeight()
        let absoluteDifference1 = if (difference1 < 0.0) {
            -difference1
        } else {
            difference1
        }
        @Expect(absoluteDifference1 <= 0.0)

        let expectedP2: GraphPath<Int64, DefaultWeightedEdge<Int64>> =
            GraphWalk<Int64, DefaultWeightedEdge<Int64>>(graph, ArrayList(1, 2, 5), 7.0)
        @Expect(expectedP2.getEdgeList(), pathList[1].getEdgeList())
        @Expect(expectedP2.getVertexList(), pathList[1].getVertexList())
        @Expect(2, pathList[1].getLength())
        let difference2 = 7.0 - pathList[1].getWeight()
        let absoluteDifference2 = if (difference2 < 0.0) {
            -difference2
        } else {
            difference2
        }
        @Expect(absoluteDifference2 <= 0.0)

        let expectedP3: GraphPath<Int64, DefaultWeightedEdge<Int64>> =
            GraphWalk<Int64, DefaultWeightedEdge<Int64>>(graph, ArrayList(1, 3, 5), 9.0)
        @Expect(expectedP3.getEdgeList(), pathList[2].getEdgeList())
        @Expect(expectedP3.getVertexList(), pathList[2].getVertexList())
        @Expect(2, pathList[2].getLength())
        let difference3 = 9.0 - pathList[2].getWeight()
        let absoluteDifference3 = if (difference3 < 0.0) {
            -difference3
        } else {
            difference3
        }
        @Expect(absoluteDifference3 <= 0.0)
    }

    private func createThreeDisjointPathsGraphBidirectional(): Graph<Int64, DefaultWeightedEdge<Int64>> {
        let graph: DefaultDirectedWeightedGraph<Int64, DefaultWeightedEdge<Int64>> =
            DefaultDirectedWeightedGraph<Int64, DefaultWeightedEdge<Int64>>({=> DefaultWeightedEdge<Int64>()})

        graph.addVertex(1)
        graph.addVertex(2)
        graph.addVertex(3)
        graph.addVertex(4)
        graph.addVertex(5)

        let e12 = graph.addEdge(1, 2)
        let e21 = graph.addEdge(2, 1)

        let e25 = graph.addEdge(2, 5)
        let e52 = graph.addEdge(5, 2)

        let e13 = graph.addEdge(1, 3)
        let e31 = graph.addEdge(3, 1)

        let e35 = graph.addEdge(3, 5)
        let e53 = graph.addEdge(5, 3)

        let e14 = graph.addEdge(1, 4)
        let e41 = graph.addEdge(4, 1)

        let e45 = graph.addEdge(4, 5)
        let e54 = graph.addEdge(5, 4)

        let e23 = graph.addEdge(2, 3)
        let e32 = graph.addEdge(3, 2)

        let e34 = graph.addEdge(3, 4)
        let e43 = graph.addEdge(4, 3)

        graph.setEdgeWeight(e12.getOrThrow(), 1.0)
        graph.setEdgeWeight(e21.getOrThrow(), 1.0)

        graph.setEdgeWeight(e25.getOrThrow(), 6.0)
        graph.setEdgeWeight(e52.getOrThrow(), 6.0)

        graph.setEdgeWeight(e13.getOrThrow(), 4.0)
        graph.setEdgeWeight(e31.getOrThrow(), 4.0)

        graph.setEdgeWeight(e35.getOrThrow(), 5.0)
        graph.setEdgeWeight(e53.getOrThrow(), 5.0)

        graph.setEdgeWeight(e14.getOrThrow(), 4.0)
        graph.setEdgeWeight(e41.getOrThrow(), 4.0)

        graph.setEdgeWeight(e45.getOrThrow(), 1.0)
        graph.setEdgeWeight(e54.getOrThrow(), 1.0)

        graph.setEdgeWeight(e23.getOrThrow(), 1.0)
        graph.setEdgeWeight(e32.getOrThrow(), 1.0)

        graph.setEdgeWeight(e34.getOrThrow(), 1.0)
        graph.setEdgeWeight(e43.getOrThrow(), 1.0)

        return graph
    }

    @TestCase
    public func testThreeDisjointPathsReverseEdgeExist() {
        let graph: Graph<Int64, DefaultWeightedEdge<Int64>> = createThreeDisjointPathsGraphBidirectional()

        let alg: KShortestPathAlgorithm<Int64, DefaultWeightedEdge<Int64>> = getKShortestPathAlgorithm(graph)

        let pathList: ArrayList<GraphPath<Int64, DefaultWeightedEdge<Int64>>> = alg.getPaths(1, 5, 5)

        @Expect(3, pathList.size)

        let expectedP1: GraphPath<Int64, DefaultWeightedEdge<Int64>> =
            GraphWalk<Int64, DefaultWeightedEdge<Int64>>(graph, ArrayList(1, 4, 5), 5.0)
        @Expect(expectedP1.getEdgeList(), pathList[0].getEdgeList())
        @Expect(expectedP1.getVertexList(), pathList[0].getVertexList())
        @Expect(2, pathList[0].getLength())
        let difference1 = 5.0 - pathList[0].getWeight()
        let absoluteDifference1 = if (difference1 < 0.0) {
            -difference1
        } else {
            difference1
        }
        @Expect(absoluteDifference1 <= 0.0)

        let expectedP2: GraphPath<Int64, DefaultWeightedEdge<Int64>> =
            GraphWalk<Int64, DefaultWeightedEdge<Int64>>(graph, ArrayList(1, 2, 5), 7.0)
        @Expect(expectedP2.getEdgeList(), pathList[1].getEdgeList())
        @Expect(expectedP2.getVertexList(), pathList[1].getVertexList())
        @Expect(2, pathList[1].getLength())
        let difference2 = 7.0 - pathList[1].getWeight()
        let absoluteDifference2 = if (difference2 < 0.0) {
            -difference2
        } else {
            difference2
        }
        @Expect(absoluteDifference2 <= 0.0)

        let expectedP3: GraphPath<Int64, DefaultWeightedEdge<Int64>> =
            GraphWalk<Int64, DefaultWeightedEdge<Int64>>(graph, ArrayList(1, 3, 5), 9.0)
        @Expect(expectedP3.getEdgeList(), pathList[2].getEdgeList())
        @Expect(expectedP3.getVertexList(), pathList[2].getVertexList())
        @Expect(2, pathList[2].getLength())
        let difference3 = 9.0 - pathList[2].getWeight()
        let absoluteDifference3 = if (difference3 < 0.0) {
            -difference3
        } else {
            difference3
        }
        @Expect(absoluteDifference3 <= 0.0)
    }

    @TestCase
    public func testMaximumKPathsAreReturned() {
        let graph: Graph<Int64, DefaultWeightedEdge<Int64>> = createThreeDisjointPathsGraph()

        let alg: KShortestPathAlgorithm<Int64, DefaultWeightedEdge<Int64>> = getKShortestPathAlgorithm(graph)

        let pathList1: ArrayList<GraphPath<Int64, DefaultWeightedEdge<Int64>>> = alg.getPaths(1, 5, 1)
        @Expect(1, pathList1.size)

        let pathList2: ArrayList<GraphPath<Int64, DefaultWeightedEdge<Int64>>> = alg.getPaths(1, 5, 2)
        @Expect(2, pathList2.size)

        let pathList3: ArrayList<GraphPath<Int64, DefaultWeightedEdge<Int64>>> = alg.getPaths(1, 5, 3)
        @Expect(3, pathList3.size)
    }

    /**
     * Tests that sequential calls return the same result.
     */
    @TestCase
    public func testSequentialCallsSanity() {
        let graph: DefaultDirectedWeightedGraph<Int64, DefaultWeightedEdge<Int64>> =
            DefaultDirectedWeightedGraph<Int64, DefaultWeightedEdge<Int64>>({=> DefaultWeightedEdge<Int64>()})
        
        graph.addVertex(1)
        graph.addVertex(2)

        let edge = graph.addEdge(1, 2)
        graph.setEdgeWeight(edge.getOrThrow(), 8.0)
        let alg: KShortestPathAlgorithm<Int64, DefaultWeightedEdge<Int64>> = getKShortestPathAlgorithm(graph)

        let pathList_1: ArrayList<GraphPath<Int64, DefaultWeightedEdge<Int64>>> = alg.getPaths(1, 2, 5)
        let pathList_2: ArrayList<GraphPath<Int64, DefaultWeightedEdge<Int64>>> = alg.getPaths(1, 2, 5)

        @Expect(pathList_1.size, pathList_2.size)
        @Expect(pathList_1[0].getEdgeList(), pathList_2[0].getEdgeList())
        @Expect(pathList_1[0].getVertexList(), pathList_2[0].getVertexList())
    }

    public func checkGraphIsNotChanged(source: Graph<Int64, DefaultWeightedEdge<Int64>>) {
        let destination: Graph<Int64, DefaultWeightedEdge<Int64>> = DefaultDirectedWeightedGraph<Int64, DefaultWeightedEdge<Int64>>(
            source.getVertexSupplier(), source.getEdgeSupplier())
        Graphs.addGraph(destination, source)

        let originalWeightMap: Map<DefaultWeightedEdge<Int64>, Float64> = HashMap<DefaultWeightedEdge<Int64>, Float64>()
        for (e in source.edgeSet()) {
            originalWeightMap.put(e, source.getEdgeWeight(e))
        }

        getKShortestPathAlgorithm(source).getPaths(1, 5, 5)

        @Expect(destination.edgeSet().size, source.edgeSet().size)
        @Expect(destination.edgeSet().toArray(), source.edgeSet().toArray())
        @Expect(destination.vertexSet().size, source.vertexSet().size)
        @Expect(destination.vertexSet().toArray(), source.vertexSet().toArray())

        let weightMap: Map<DefaultWeightedEdge<Int64>, Float64> = HashMap<DefaultWeightedEdge<Int64>, Float64>()
        for (e in source.edgeSet()) {
            weightMap.put(e, source.getEdgeWeight(e))
        }

        // 逐个比较键值对
        for (edge in originalWeightMap.keys()) {
            @Expect(originalWeightMap[edge], weightMap[edge])
        }
    }

    @TestCase
    public func testThreeDisjointPathsGraphIsNotChanged() {
        checkGraphIsNotChanged(createThreeDisjointPathsGraph())
    }

    @TestCase
    public func testDisconnectedGraphIsNotChanged() {
        checkGraphIsNotChanged(createDisconnectedGraph())
    }

    private func createUnweightedGraph(): Graph<Int64, DefaultEdge<Int64>> {
        let graph: DefaultDirectedGraph<Int64, DefaultEdge<Int64>> =
            DefaultDirectedGraph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})

        graph.addVertex(1)
        graph.addVertex(2)
        graph.addVertex(3)
        graph.addVertex(4)
        graph.addVertex(5)
        graph.addVertex(6)
        graph.addVertex(7)
        graph.addVertex(8)

        graph.addEdge(1, 2)
        graph.addEdge(2, 5)
        graph.addEdge(1, 3)
        graph.addEdge(3, 6)
        graph.addEdge(6, 5)
        graph.addEdge(1, 4)
        graph.addEdge(4, 7)
        graph.addEdge(7, 8)
        graph.addEdge(8, 5)
        graph.addEdge(2, 3)
        graph.addEdge(3, 4)

        return graph
    }

    @TestCase
    public func testUnweightedGraphIsNotChanged() {
        let source: Graph<Int64, DefaultEdge<Int64>> = createUnweightedGraph()
        let destination: Graph<Int64, DefaultEdge<Int64>> =
            DefaultDirectedGraph<Int64, DefaultEdge<Int64>>(source.getVertexSupplier(), source.getEdgeSupplier(), false)
        Graphs.addGraph(destination, source)

        let originalWeightMap: Map<DefaultEdge<Int64>, Float64> = HashMap<DefaultEdge<Int64>, Float64>()
        for (e in source.edgeSet()) {
            originalWeightMap.put(e, source.getEdgeWeight(e))
        }

        getKShortestPathAlgorithm(source).getPaths(1, 5, 5)

        @Expect(destination.edgeSet().size, source.edgeSet().size)
        @Expect(destination.edgeSet().toArray(), source.edgeSet().toArray())
        @Expect(destination.vertexSet().size, source.vertexSet().size)
        @Expect(destination.vertexSet().toArray(), source.vertexSet().toArray())

        let weightMap: Map<DefaultEdge<Int64>, Float64> = HashMap<DefaultEdge<Int64>, Float64>()
        for (e in source.edgeSet()) {
            weightMap.put(e, source.getEdgeWeight(e))
        }

        // 逐个比较键值对
        for (edge in originalWeightMap.keys()) {
            @Expect(originalWeightMap[edge], weightMap[edge])
        }
    }

    @TestCase
    public func testUnweightedGraph() {
        let graph: Graph<Int64, DefaultEdge<Int64>> = createUnweightedGraph()

        let alg: KShortestPathAlgorithm<Int64, DefaultEdge<Int64>> = getKShortestPathAlgorithm(graph)

        let pathList: ArrayList<GraphPath<Int64, DefaultEdge<Int64>>> = alg.getPaths(1, 5, 5)

        @Expect(3, pathList.size)

        let expectedP1: GraphPath<Int64, DefaultEdge<Int64>> =
            GraphWalk<Int64, DefaultEdge<Int64>>(graph, ArrayList(1, 2, 5), 2.0)
        @Expect(expectedP1.getEdgeList(), pathList[0].getEdgeList())
        @Expect(expectedP1.getVertexList(), pathList[0].getVertexList())
        @Expect(2, pathList[0].getLength())
        let difference1 = 2.0 - pathList[0].getWeight()
        let absoluteDifference1 = if (difference1 < 0.0) {
            -difference1
        } else {
            difference1
        }
        @Expect(absoluteDifference1 <= 0.0)

        let expectedP2: GraphPath<Int64, DefaultEdge<Int64>> =
            GraphWalk<Int64, DefaultEdge<Int64>>(graph, ArrayList(1, 3, 6, 5), 3.0)
        @Expect(expectedP2.getEdgeList(), pathList[1].getEdgeList())
        @Expect(expectedP2.getVertexList(), pathList[1].getVertexList())
        @Expect(3, pathList[1].getLength())
        let difference2 = 3.0 - pathList[1].getWeight()
        let absoluteDifference2 = if (difference2 < 0.0) {
            -difference2
        } else {
            difference2
        }
        @Expect(absoluteDifference2 <= 0.0)

        let expectedP3: GraphPath<Int64, DefaultEdge<Int64>> =
            GraphWalk<Int64, DefaultEdge<Int64>>(graph, ArrayList(1, 4, 7, 8, 5), 4.0)
        @Expect(expectedP3.getEdgeList(), pathList[2].getEdgeList())
        @Expect(expectedP3.getVertexList(), pathList[2].getVertexList())
        @Expect(4, pathList[2].getLength())
        let difference3 = 4.0 - pathList[2].getWeight()
        let absoluteDifference3 = if (difference3 < 0.0) {
            -difference3
        } else {
            difference3
        }
        @Expect(absoluteDifference3 <= 0.0)
    }

    private func buildWikipediaGraph(): Graph<String, DefaultWeightedEdge<Int64>> {
        let graph: DefaultDirectedWeightedGraph<String, DefaultWeightedEdge<Int64>> =
            DefaultDirectedWeightedGraph<String, DefaultWeightedEdge<Int64>>({=> DefaultWeightedEdge<Int64>()})

        graph.addVertex("A")
        graph.addVertex("B")
        graph.addVertex("C")
        graph.addVertex("D")
        graph.addVertex("E")
        graph.addVertex("F")

        var e: DefaultWeightedEdge<Int64>
        e = graph.addEdge("A", "B").getOrThrow()
        graph.setEdgeWeight(e, 1.0)
        e = graph.addEdge("B", "A").getOrThrow()
        graph.setEdgeWeight(e, 1.0)

        e = graph.addEdge("A", "C").getOrThrow()
        graph.setEdgeWeight(e, 2.0)
        e = graph.addEdge("C", "A").getOrThrow()
        graph.setEdgeWeight(e, 2.0)

        e = graph.addEdge("B", "D").getOrThrow()
        graph.setEdgeWeight(e, 1.0)
        e = graph.addEdge("D", "B").getOrThrow()
        graph.setEdgeWeight(e, 1.0)

        e = graph.addEdge("B", "E").getOrThrow()
        graph.setEdgeWeight(e, 2.0)
        e = graph.addEdge("E", "B").getOrThrow()
        graph.setEdgeWeight(e, 2.0)

        e = graph.addEdge("D", "C").getOrThrow()
        graph.setEdgeWeight(e, 2.0)
        e = graph.addEdge("C", "D").getOrThrow()
        graph.setEdgeWeight(e, 2.0)

        e = graph.addEdge("D", "F").getOrThrow()
        graph.setEdgeWeight(e, 1.0)
        e = graph.addEdge("F", "D").getOrThrow()
        graph.setEdgeWeight(e, 1.0)

        e = graph.addEdge("E", "F").getOrThrow()
        graph.setEdgeWeight(e, 2.0)
        e = graph.addEdge("F", "E").getOrThrow()
        graph.setEdgeWeight(e, 2.0)

        return graph
    }

    @TestCase
    public func testWikipediaGraph() {
        let graph: Graph<String, DefaultWeightedEdge<Int64>> = buildWikipediaGraph()

        let alg: KShortestPathAlgorithm<String, DefaultWeightedEdge<Int64>> = getKShortestPathAlgorithm(graph)

        let pathList: ArrayList<GraphPath<String, DefaultWeightedEdge<Int64>>> = alg.getPaths("A", "F", 3)

        @Expect(2, pathList.size)

        let expectedP1: GraphPath<String, DefaultWeightedEdge<Int64>> =
            GraphWalk<String, DefaultWeightedEdge<Int64>>(graph, ArrayList("A", "C", "D", "F"), 5.0)

        let expectedP2: GraphPath<String, DefaultWeightedEdge<Int64>> =
            GraphWalk<String, DefaultWeightedEdge<Int64>>(graph, ArrayList("A", "B", "E", "F"), 5.0)

        if (pathList[0].getEdgeList() == expectedP1.getEdgeList() && pathList[0].getVertexList() == expectedP1.getVertexList()) {
            @Expect(expectedP2.getEdgeList(), pathList[1].getEdgeList())
            @Expect(expectedP2.getVertexList(), pathList[1].getVertexList())
        } else if (pathList[0].getEdgeList() == expectedP2.getEdgeList() && pathList[0].getVertexList() == expectedP2.getVertexList()) {
            @Expect(expectedP1.getEdgeList(), pathList[1].getEdgeList())
            @Expect(expectedP1.getVertexList(), pathList[1].getVertexList())
        } else {
            fail("Unexpected result")
        }
    }

    /**
     * Only one disjoint path should exist on the line
     */
    @TestCase
    public func testLinear() {
        let graph: Graph<Int64, DefaultWeightedEdge<Int64>> = DefaultDirectedWeightedGraph<Int64, DefaultWeightedEdge<Int64>>(
            SupplierUtil<Int64>.createIntegerSupplier(1),
            SupplierUtil.createDefaultWeightedEdgeSupplier())
        let graphGenerator: GraphGenerator<Int64, DefaultWeightedEdge<Int64>, Int64> =
            LinearGraphGenerator<Int64, DefaultWeightedEdge<Int64>>(20)
        graphGenerator.generateGraph(graph)

        let alg: KShortestPathAlgorithm<Int64, DefaultWeightedEdge<Int64>> = getKShortestPathAlgorithm(graph)
        let pathList: ArrayList<GraphPath<Int64, DefaultWeightedEdge<Int64>>> = alg.getPaths(1, 20, 2)

        @Expect(1, pathList.size)
        @Expect(19, pathList[0].getLength())
        let difference1 = 19.0 - pathList[0].getWeight()
        let absoluteDifference1 = if (difference1 < 0.0) {
            -difference1
        } else {
            difference1
        }
        @Expect(absoluteDifference1 <= 0.0)

        for (i in 1..21) {
            @Expect(pathList[0].getVertexList().contains(i))
        }
    }

    /**
     * Exactly one disjoint path should exist on the ring
     */
    @TestCase
    public func testRing() {
        let graph: Graph<Int64, DefaultWeightedEdge<Int64>> = DefaultDirectedWeightedGraph<Int64, DefaultWeightedEdge<Int64>>(
            SupplierUtil<Int64>.createIntegerSupplier(1),
            SupplierUtil.createDefaultWeightedEdgeSupplier())
        let graphGenerator: GraphGenerator<Int64, DefaultWeightedEdge<Int64>, Int64> =
            RingGraphGenerator<Int64, DefaultWeightedEdge<Int64>>(20)
        graphGenerator.generateGraph(graph)

        let alg: KShortestPathAlgorithm<Int64, DefaultWeightedEdge<Int64>> = getKShortestPathAlgorithm(graph)
        let pathList: ArrayList<GraphPath<Int64, DefaultWeightedEdge<Int64>>> = alg.getPaths(1, 10, 2)

        @Expect(1, pathList.size)
        @Expect(9, pathList[0].getLength())
        let difference1 = 9.0 - pathList[0].getWeight()
        let absoluteDifference1 = if (difference1 < 0.0) {
            -difference1
        } else {
            difference1
        }
        @Expect(absoluteDifference1 <= 0.0)

        for (i in 1..10) {
            @Expect(pathList[0].getVertexList().contains(i))
        }
    }

    /**
     * Exactly one disjoint path should exist in a clique
     */
    @TestCase
    public func testClique() {
        let graph: Graph<Int64, DefaultWeightedEdge<Int64>> = DefaultDirectedWeightedGraph<Int64, DefaultWeightedEdge<Int64>>(
            SupplierUtil<Int64>.createIntegerSupplier(1),
            SupplierUtil.createDefaultWeightedEdgeSupplier())
        let graphGenerator: GraphGenerator<Int64, DefaultWeightedEdge<Int64>, Int64> =
            CompleteGraphGenerator<Int64, DefaultWeightedEdge<Int64>>(20)
        graphGenerator.generateGraph(graph)

        let alg: KShortestPathAlgorithm<Int64, DefaultWeightedEdge<Int64>> = getKShortestPathAlgorithm(graph)

        for (i in 2..20) {
            let pathList: ArrayList<GraphPath<Int64, DefaultWeightedEdge<Int64>>> = alg.getPaths(1, i, 2)
            @Expect(2, pathList.size)
        }
    }

    /**
     * Exactly one disjoint path should exist is a star graph.
     */
    @TestCase
    public func testStar() {
        let graph: Graph<Int64, DefaultWeightedEdge<Int64>> = DefaultDirectedWeightedGraph<Int64, DefaultWeightedEdge<Int64>>(
            SupplierUtil<Int64>.createIntegerSupplier(1),
            SupplierUtil.createDefaultWeightedEdgeSupplier());
        let graphGenerator: GraphGenerator<Int64, DefaultWeightedEdge<Int64>, Int64> =
            StarGraphGenerator<Int64, DefaultWeightedEdge<Int64>>(20)
        graphGenerator.generateGraph(graph)

        let alg: KShortestPathAlgorithm<Int64, DefaultWeightedEdge<Int64>> = getKShortestPathAlgorithm(graph)

        for (i in 2..20) {
            let pathList: ArrayList<GraphPath<Int64, DefaultWeightedEdge<Int64>>> = alg.getPaths(i, 1, 2)
            @Expect(1, pathList.size)
        }
    }

    /**
     * A complex test case with the goal of finding the three shortest paths from vertex 1 to vertex 2 through the following weighted directed graph. Vertices are numbers in boxes, i.e., 1, 3, 4, 5, 6, 7, 8, 2.
     * Weights are numbers close to an edge. Each edge has its origin to the left, and destination to the right
     * The source is node 1. Sink is node 2.
     * The weight of each edge is the unboxed number close to the edge.
     *
     * @formatter:off
     *
     *                         +-+        2        +-+
     *                        /|3|-----------------|6|-
     *                     /-- +-+ \--          /- +-+ \-
     *                  /--           \-     /--5        \--
     *              /---                \-/--             1 \-
     *           /--  1                 /- \--                \-
     *        /--                    /--    1 \-                \--
     * +-+ /--                 +-+ /-           \  +-+             \- +-+
     * |1|---------------------|4|-----------------|7|----------------|2|
     * +-+ \---        1       +-+       6     /-  +-+      1     /-- +-+
     *         \---                         /--                /--
     *             \--                   --/                 /-
     *              1 \---            /-- 3               /-- 1
     *                    \--- +-+ /--             +-+ /--
     *                        \|5|-----------------|8|-
     *                         +-+         6       +-+
     *
     * @formatter:on
     *
     * The expected result is the three paths through vertices:
     * p1 = 1, 3, 7, 2
     * p2 = 1, 4, 6, 2
     * p3 = 1, 5, 8, 2
     *
     */
    @TestCase
    public func testThreeDisjointPathsWithMultiHitsOnEdge() {
        let builder: GraphBuilder<Int64, DefaultWeightedEdge<Int64>,
            SimpleDirectedWeightedGraph<Int64, DefaultWeightedEdge<Int64>>> =
                SimpleDirectedWeightedGraph.createBuilder({=> DefaultWeightedEdge<Int64>()})
        builder.addEdge(1, 3, 1.0)
        builder.addEdge(1, 4, 1.0)
        builder.addEdge(1, 5, 1.0)

        builder.addEdge(3, 6, 2.0)
        builder.addEdge(3, 7, 1.0)
        builder.addEdge(4, 7, 6.0)
        builder.addEdge(4, 6, 5.0)
        builder.addEdge(5, 7, 3.0)
        builder.addEdge(5, 8, 6.0)

        builder.addEdge(6, 2, 1.0)
        builder.addEdge(7, 2, 1.0)
        builder.addEdge(8, 2, 1.0)

        let graph: SimpleDirectedWeightedGraph<Int64, DefaultWeightedEdge<Int64>> = builder.build()
        let ksp: KShortestPathAlgorithm<Int64, DefaultWeightedEdge<Int64>> = getKShortestPathAlgorithm(graph)
        let paths: ArrayList<GraphPath<Int64, DefaultWeightedEdge<Int64>>> = ksp.getPaths(1, 2, 3)

        let p1 = [ 1, 3, 7, 2 ]
        let p2 = [ 1, 4, 6, 2 ]
        let p3 = [ 1, 5, 8, 2 ]

        let expectedPaths = ArrayList(p1, p2, p3)

        let resultPaths = ArrayList<Array<Int64>>()

        for(path in paths) {
            let vertexList = path.getVertexList() // 获取顶点列表
            let vertexArray = Array<Int64>(vertexList.size, item: 0) // 创建一个数组来存储顶点
            for(i in 0..vertexList.size) {
                vertexArray[i] = vertexList[i] // 将顶点列表中的元素复制到数组中
            }
            resultPaths.append(vertexArray) // 将数组添加到结果列表中
        }

        @Expect(expectedPaths.size, resultPaths.size)
        for (expectedPath in expectedPaths) {
            var isIncluded = false
            for (result in resultPaths) {
                if (result == expectedPath) {
                    isIncluded = true
                    break
                }
            }
            @Expect(isIncluded)
        }
    }

    @TestCase
    public func testFirstPathEdgesFirst() {
        let builder: GraphBuilder<Int64, DefaultWeightedEdge<Int64>,
            SimpleDirectedWeightedGraph<Int64, DefaultWeightedEdge<Int64>>> =
                SimpleDirectedWeightedGraph.createBuilder({=> DefaultWeightedEdge<Int64>()})
        
        builder.addEdge(1, 2, 1.0)
        builder.addEdge(2, 1, 1.0)
        builder.addEdge(2, 3, 1.0)
        builder.addEdge(3, 2, 1.0)

        builder.addEdge(1, 4, 1.0)
        builder.addEdge(4, 1, 1.0)
        builder.addEdge(1, 5, 1.0)
        builder.addEdge(5, 1, 1.0)

        builder.addEdge(2, 5, 1.0)
        builder.addEdge(5, 2, 1.0)
        builder.addEdge(2, 6, 1.0)
        builder.addEdge(6, 2, 1.0)

        builder.addEdge(3, 6, 1.0)
        builder.addEdge(6, 3, 1.0)
        builder.addEdge(3, 7, 1.0)
        builder.addEdge(7, 3, 1.0)

        builder.addEdge(4, 5, 1.0)
        builder.addEdge(5, 4, 1.0)
        builder.addEdge(6, 7, 1.0)
        builder.addEdge(7, 6, 1.0)

        builder.addEdge(5, 8, 1.0)
        builder.addEdge(8, 5, 1.0)
        builder.addEdge(6, 9, 1.0)
        builder.addEdge(9, 6, 1.0)

        builder.addEdge(8, 9, 1.0)
        builder.addEdge(9, 8, 1.0)

        let graph: SimpleDirectedWeightedGraph<Int64, DefaultWeightedEdge<Int64>> = builder.build()
        let ksp: KShortestPathAlgorithm<Int64, DefaultWeightedEdge<Int64>> = getKShortestPathAlgorithm(graph)
        let paths: ArrayList<GraphPath<Int64, DefaultWeightedEdge<Int64>>> = ksp.getPaths(1, 3, 3)

        let expectedP1: GraphPath<Int64, DefaultWeightedEdge<Int64>> =
            GraphWalk<Int64, DefaultWeightedEdge<Int64>>(graph, ArrayList(1, 2, 3), 2.0)
        @Expect(expectedP1.getEdgeList(), paths[0].getEdgeList())
        @Expect(expectedP1.getVertexList(), paths[0].getVertexList())
        @Expect(2, paths[0].getLength())
        let difference1 = 2.0 - paths[0].getWeight()
        let absoluteDifference1 = if (difference1 < 0.0) {
            -difference1
        } else {
            difference1
        }
        @Expect(absoluteDifference1 <= 0.0)

        let expectedP2: GraphPath<Int64, DefaultWeightedEdge<Int64>> =
            GraphWalk<Int64, DefaultWeightedEdge<Int64>>(graph, ArrayList(1, 5, 2, 6, 3), 4.0)
        @Expect(expectedP2.getEdgeList(), paths[1].getEdgeList())
        @Expect(expectedP2.getVertexList(), paths[1].getVertexList())
        @Expect(4, paths[1].getLength())
        let difference2 = 4.0 - paths[1].getWeight()
        let absoluteDifference2 = if (difference2 < 0.0) {
            -difference2
        } else {
            difference2
        }
        @Expect(absoluteDifference2 <= 0.0)

        let expectedP3: GraphPath<Int64, DefaultWeightedEdge<Int64>> =
            GraphWalk<Int64, DefaultWeightedEdge<Int64>>(graph, ArrayList(1, 4, 5, 8, 9, 6, 7, 3), 7.0)
        @Expect(expectedP3.getEdgeList(), paths[2].getEdgeList())
        @Expect(expectedP3.getVertexList(), paths[2].getVertexList())
        @Expect(7, paths[2].getLength())
        let difference3 = 7.0 - paths[2].getWeight()
        let absoluteDifference3 = if (difference3 < 0.0) {
            -difference3
        } else {
            difference3
        }
        @Expect(absoluteDifference3 <= 0.0)
    }
    
} 