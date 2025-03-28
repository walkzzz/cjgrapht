package cjgrapht.test.alg.shortestpath

import cjgrapht.alg.shortestpath.*
import cjgrapht.graph.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class TreeMeasurerTest {

    // 测试没有中心节点的树
    @TestCase
    public func testNoCenters() {
        // 创建一个空的树图
        let tree = SimpleGraph<Int, DefaultEdge<String>>({ => DefaultEdge() })
        let treeMeasurer = TreeMeasurer<Int, DefaultEdge<String>>(tree)

        // 预期没有中心节点
        let expected = HashSet<Int>()

        // 验证树的中心节点为空集合
        @Expect(expected, treeMeasurer.getGraphCenter())
    }

    // 测试有两个中心节点的树
    @TestCase
    public func testTwoCenters() {
        // 创建一棵树
        let tree = SimpleGraph<Int, DefaultEdge<String>>({ => DefaultEdge() })

        // 添加顶点和边
        tree.addVertex(1)
        tree.addVertex(2)
        tree.addVertex(3)
        tree.addVertex(4)

        tree.addEdge(1, 2)
        tree.addEdge(2, 3)
        tree.addEdge(3, 4)

        let treeMeasurer = TreeMeasurer<Int, DefaultEdge<String>>(tree)

        // 预期中心节点为 2 和 3
        let expected = HashSet<Int>()
        expected.put(2) 
        expected.put(3)

        // 验证树的中心节点是 2 和 3
        @Expect(expected, treeMeasurer.getGraphCenter())
    }

    // 测试有一个中心节点的树，并进行基准测试
    @TestCase
    public func testOneCenter() {
        // 创建一棵树
        let tree = SimpleGraph<Int, DefaultEdge<String>>({ => DefaultEdge() })

        // 添加顶点和边
        tree.addVertex(1)
        tree.addVertex(2)
        tree.addVertex(3)
        tree.addVertex(4)
        tree.addVertex(5)

        tree.addEdge(1, 2)
        tree.addEdge(2, 3)
        tree.addEdge(3, 4)
        tree.addEdge(4, 5)

        let treeMeasurer = TreeMeasurer<Int, DefaultEdge<String>>(tree)

        // 预期中心节点为 3
        let expected = HashSet<Int>()
        expected.put(3)

        // 验证树的中心节点是 3
        @Expect(expected, treeMeasurer.getGraphCenter())
    }
}
