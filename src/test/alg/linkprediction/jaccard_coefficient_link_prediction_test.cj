package cjgrapht.test.alg.linkprediction

import cjgrapht.alg.interfaces.*
import cjgrapht.alg.linkprediction.*
import cjgrapht.graph.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class JaccardCoefficientLinkPredictionTest {
    @TestCase
    public func testPrediction(): Unit {
        // 创建一个无向图
        let graph: Graph<Int64, DefaultEdge<String>> = GraphTypeBuilder<Int64, DefaultEdge<String>>
            .unDirected<Int64, DefaultEdge<String>>()
            .weighted(false)
            .vertexSupplier(SupplierUtil<Int64>.createIntegerSupplier())
            .edgeSupplier(SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER)
            .buildGraph()

        // 添加边到图中
        let edges: Array<Array<Int64>> = [[0, 1], [0, 3], [1, 2], [1, 4], [2, 3], [2, 4], [3, 4], [3, 5], [4, 5]]
        TestUtil.constructGraph(graph, edges)

        // 创建 JaccardCoefficientLinkPrediction 算法实例
        let alg: JaccardCoefficientLinkPrediction<Int64, DefaultEdge<String>> = JaccardCoefficientLinkPrediction<Int64, DefaultEdge<String>>(
            graph)

        // 测试预测结果
        @Expect(2.0 / 3.0 == alg.predict(0, 2))
        @Expect(2.0 / 4.0 == alg.predict(0, 4))
        @Expect(1.0 / 6.0 == alg.predict(3, 2))
    }

    @TestCase
    public func testInvalidPrediction(): Unit {
        // 创建一个无向图
        let graph: Graph<Int64, DefaultEdge<String>> = GraphTypeBuilder<Int64, DefaultEdge<String>>
            .unDirected<Int64, DefaultEdge<String>>()
            .weighted(false)
            .vertexSupplier(SupplierUtil<Int64>.createIntegerSupplier())
            .edgeSupplier(SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER)
            .buildGraph()

        graph.addVertex(0)
        graph.addVertex(1)

        // 创建 JaccardCoefficientLinkPrediction 算法实例
        let alg: JaccardCoefficientLinkPrediction<Int64, DefaultEdge<String>> = JaccardCoefficientLinkPrediction<Int64, DefaultEdge<String>>(
            graph)

        // 测试异常情况
        try {
            alg.predict(0, 1)
            // 如果未抛出异常，测试失败
            @Assert(false)
        } catch (e : Exception) {
            // 验证异常消息是否匹配
            @Assert(e.message == "Query nodes have no neighbor in common")
        }
    }
}
