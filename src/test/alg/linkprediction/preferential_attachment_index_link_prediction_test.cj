package cjgrapht.test.alg.linkprediction

import cjgrapht.alg.interfaces.*
import cjgrapht.alg.linkprediction.*
import cjgrapht.graph.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class PreferentialAttachmentIndexLinkPredictionTest {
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

        // 创建 PreferentialAttachmentLinkPrediction 算法实例
        let alg: PreferentialAttachmentLinkPrediction<Int, DefaultEdge<String>> = PreferentialAttachmentLinkPrediction<Int, DefaultEdge<String>>(graph)

        // 计算预测分数
        let scores: Array<Float64> = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
        var pos: Int = 0

        for (u in graph.vertexSet()) {
            for (v in graph.vertexSet()) {
                if (u >= v || graph.containsEdge(u, v)) {
                    continue
                }
                let score: Float64 = alg.predict(u, v)
                scores[pos] = score
                pos += 1
            }
        }

        // 预期结果
        let expected: Array<Float64> = [6.0, 8.0, 4.0, 12.0, 6.0, 6.0]

        // 验证结果
        @Expect(expected, scores)
    }
}