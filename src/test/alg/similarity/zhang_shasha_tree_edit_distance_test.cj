package cjgrapht.test.alg.similarity

import cjgrapht.graph.Graph
import cjgrapht.graph.Graphs
import cjgrapht.graph.DefaultEdge
import cjgrapht.graph.SimpleGraph
import cjgrapht.alg.similarity.*
import std.collection.*
import std.unittest.*
import std.unittest.mock.*
import std.unittest.mock.mockmacro.*
import std.unittest.testmacro.*

@Test
public class ZhangShashaTreeEditDistanceTest {
    // 部分测试用图
    let articleTree1 = ArrayList<ArrayList<Int64>>([ArrayList<Int64>([1, 2]), ArrayList<Int64>([1, 3]),
        ArrayList<Int64>([2, 4]), ArrayList<Int64>([2, 5]), ArrayList<Int64>([5, 6])])
    let articleTree2 = ArrayList<ArrayList<Int64>>([ArrayList<Int64>([1, 5]), ArrayList<Int64>([1, 3]), 
        ArrayList<Int64>([5, 2]), ArrayList<Int64>([2, 4]), ArrayList<Int64>([2, 6])])
    let tree1 = ArrayList<ArrayList<Int64>>([ArrayList<Int64>([1, 2]), ArrayList<Int64>([1, 4]), 
        ArrayList<Int64>([2, 5]), ArrayList<Int64>([3, 6]), ArrayList<Int64>([4, 10]), ArrayList<Int64>([5, 6]), 
        ArrayList<Int64>([5, 7]), ArrayList<Int64>([5, 9]), ArrayList<Int64>([7, 8]), ArrayList<Int64>([10, 4])])
    let tree2 = ArrayList<ArrayList<Int64>>([ArrayList<Int64>([0, 1]), ArrayList<Int64>([0, 3]), 
        ArrayList<Int64>([1, 4]), ArrayList<Int64>([1, 0]), ArrayList<Int64>([2, 5]), ArrayList<Int64>([3, 0]), 
        ArrayList<Int64>([3, 9]), ArrayList<Int64>([4, 5]), ArrayList<Int64>([4, 6]), ArrayList<Int64>([4, 8]), 
        ArrayList<Int64>([4, 1]), ArrayList<Int64>([5, 2]), ArrayList<Int64>([5, 4]), ArrayList<Int64>([6, 7]), 
        ArrayList<Int64>([6, 4]), ArrayList<Int64>([7, 6]), ArrayList<Int64>([8, 4]), ArrayList<Int64>([9, 3])])
    let tree3 = ArrayList<ArrayList<Int64>>([ArrayList<Int64>([0, 3]), ArrayList<Int64>([0, 6]), 
        ArrayList<Int64>([0, 4]), ArrayList<Int64>([0, 9]), ArrayList<Int64>([1, 8]), ArrayList<Int64>([1, 2]), 
        ArrayList<Int64>([2, 5]), ArrayList<Int64>([2, 1]), ArrayList<Int64>([2, 4]), ArrayList<Int64>([3, 0]), 
        ArrayList<Int64>([4, 7]), ArrayList<Int64>([4, 2]), ArrayList<Int64>([4, 0]), ArrayList<Int64>([5, 2]), 
        ArrayList<Int64>([6, 0]), ArrayList<Int64>([7, 4]), ArrayList<Int64>([8, 1]), ArrayList<Int64>([9, 0])])

    @TestCase
    public func testTEDTreeWithOneVertexToTreeWithOneVertex() {
        let expectedEditOperations = HashSet<EditOperation<Int64>>()
        expectedEditOperations.put(EditOperation<Int64>(OperationType.CHANGE, 1, 1))
        testOnTrees(
            getGraphWithOneVertex(), 1, getGraphWithOneVertex(), 1, 0.0, expectedEditOperations
        )
    }

    @TestCase
    public func testTEDtreeWithOneVertexToArticleTree2() {
        let expectedEditOperations = HashSet<EditOperation<Int64>>()
        expectedEditOperations.put(EditOperation<Int64>(OperationType.CHANGE, 1, 1))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.INSERT, 2, None))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.INSERT, 3, None))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.INSERT, 4, None))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.INSERT, 5, None))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.INSERT, 6, None))

        testOnTrees(
            getGraphWithOneVertex(), 1, readGraph(articleTree2), 1, 5.0, expectedEditOperations
        )
    }

    @TestCase
    public func testTEDArticleTree1ToTreeWithOneVertex() {
        let expectedEditOperations = HashSet<EditOperation<Int64>>()
        expectedEditOperations.put(EditOperation<Int64>(OperationType.CHANGE, 1, 1))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.REMOVE, 2, None))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.REMOVE, 3, None))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.REMOVE, 4, None))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.REMOVE, 5, None))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.REMOVE, 6, None))

        testOnTrees(
            readGraph(articleTree1), 1, getGraphWithOneVertex(), 1, 5.0, expectedEditOperations
        )
    }

    @TestCase
    public func testTEDArticleTree1ToArticleTree2() {
        let expectedEditOperations = HashSet<EditOperation<Int64>>()
        expectedEditOperations.put(EditOperation<Int64>(OperationType.REMOVE, 5, None))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.INSERT, 5, None))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.CHANGE, 1, 1))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.CHANGE, 2, 2))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.CHANGE, 3, 3))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.CHANGE, 4, 4))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.CHANGE, 6, 6))

        testOnTrees(
            readGraph(articleTree1), 1, readGraph(articleTree2), 1, 2.0, expectedEditOperations
        )
    }

    @TestCase
    public func testTEDTree1ToArticleTree2() {
        let expectedEditOperations = HashSet<EditOperation<Int64>>()
        expectedEditOperations.put(EditOperation<Int64>(OperationType.CHANGE, 1, 1))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.REMOVE, 4, None))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.CHANGE, 10, 3))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.REMOVE, 2, None))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.CHANGE, 5, 5))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.REMOVE, 9, None))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.REMOVE, 7, None))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.REMOVE, 8, None))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.INSERT, 2, None))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.CHANGE, 6, 6))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.REMOVE, 3, None))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.INSERT, 4, None))
        testOnTrees(
            readGraph(tree1), 1, readGraph(articleTree2), 1, 9.0, expectedEditOperations
        )
    }

    @TestCase
    public func testTEDArticleTree1ToTree1() {
        let expectedEditOperations = HashSet<EditOperation<Int64>>()
        expectedEditOperations.put(EditOperation<Int64>(OperationType.CHANGE, 1, 1))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.INSERT, 4, None))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.CHANGE, 3, 10))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.CHANGE, 2, 2))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.CHANGE, 5, 5))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.INSERT, 9, None))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.INSERT, 7, None))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.INSERT, 8, None))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.CHANGE, 6, 6))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.INSERT, 3, None))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.REMOVE, 4, None))
        testOnTrees(
            readGraph(articleTree1), 1, readGraph(tree1), 1, 7.0, expectedEditOperations
        )
    }

    @TestCase
    public func testTEDTree2ToTree3() {
        let expectedEditOperations = HashSet<EditOperation<Int64>>()
        expectedEditOperations.put(EditOperation<Int64>(OperationType.CHANGE, 0, 0))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.REMOVE, 3, None))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.CHANGE, 9, 9))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.REMOVE, 1, None))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.CHANGE, 4, 4))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.REMOVE, 8, None))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.REMOVE, 6, None))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.CHANGE, 7, 7))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.REMOVE, 5, None))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.CHANGE, 2, 2))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.INSERT, 5, None))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.INSERT, 1, None))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.INSERT, 8, None))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.INSERT, 6, None))
        expectedEditOperations.put(EditOperation<Int64>(OperationType.INSERT, 3, None))
        testOnTrees(
            readGraph(tree2), 0, readGraph(tree3), 0, 10.0, expectedEditOperations
        )
    }
    
    // 测试 ZhangShashaTreeEditDistance 算法在 tree1 和 tree2 实例上的效果。
    // 此方法期望获得的编辑距离值等于 expectedDistance，且编辑操作列表等于 expectedEditOperations
    private static func testOnTrees(
        tree1: Graph<Int64, DefaultEdge<Int64>>, root1: Int64, tree2: Graph<Int64, DefaultEdge<Int64>>, root2: Int64, 
        expectedDistance: Float64, expectedEditOperations: HashSet<EditOperation<Int64>>) {
            let treeEditDistance = ZhangShashaTreeEditDistance(tree1, root1, tree2, root2)

            let distance = treeEditDistance.getDistance()
            let actualEditOperations = treeEditDistance.getEditOperationLists()        
            @Expect(expectedDistance, distance)
            @Expect(expectedEditOperations, HashSet(actualEditOperations))
        }

    // 读取以 representation 格式提供的图
    private static func readGraph(representation: ArrayList<ArrayList<Int64>>): Graph<Int64, DefaultEdge<Int64>> {
        let graph = SimpleGraph<Int64, DefaultEdge<Int64>>({ => DefaultEdge<Int64>()})
        for (ints in representation) {
            graph.addVertex(ints[0])
            graph.addVertex(ints[1])
            graph.addEdge(ints[0], ints[1])
        }
        return graph
    }

    // 返回一个有一个节点的图
    private static func getGraphWithOneVertex(): Graph<Int64, DefaultEdge<Int64>> {
        let graph = SimpleGraph<Int64, DefaultEdge<Int64>>({ => DefaultEdge<Int64>()})
        graph.addVertex(1)
        return graph
    }
}