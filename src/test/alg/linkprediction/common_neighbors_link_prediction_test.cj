package cjgrapht.test.alg.linkprediction

import cjgrapht.alg.interfaces.*
import cjgrapht.alg.linkprediction.*
import cjgrapht.graph.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class CommonNeighborsLinkPredictionTest {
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
        let edges: Array<Array<Int>> = [[0, 1], [0, 3], [1, 2], [1, 4], [2, 3], [2, 4], [3, 4], [3, 5], [4, 5]]
        TestUtil.constructGraph(graph, edges)

        // 创建 CommonNeighborsLinkPrediction 算法实例
        let alg: CommonNeighborsLinkPrediction<Int, DefaultEdge<String>> = CommonNeighborsLinkPrediction<Int, DefaultEdge<String>>(
            graph)

        // 测试预测结果
        @Expect(2.0 == alg.predict(0, 2))
        @Expect(2.0 == alg.predict(0, 4))
        @Expect(1.0 == alg.predict(3, 2))
    }
}