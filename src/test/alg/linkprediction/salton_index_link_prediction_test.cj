package cjgrapht.test.alg.linkprediction

import cjgrapht.alg.interfaces.*
import cjgrapht.alg.linkprediction.*
import cjgrapht.graph.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class SaltonIndexLinkPredictionTest {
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

        // 创建 SaltonIndexLinkPrediction 算法实例
        let alg: SaltonIndexLinkPrediction<Int, DefaultEdge<String>> = SaltonIndexLinkPrediction<Int, DefaultEdge<String>>(graph)

        // 计算预测分数
        let score: Array<Float64> = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]

        var pos: Int64 = 0
        for (u in graph.vertexSet()) {
            for (v in graph.vertexSet()) {
                if (u >= v || graph.containsEdge(u, v)) {
                    continue
                }
                let result = alg.predict(u, v)
                score[pos] = result
                pos += 1
            }
        }

        // 预期结果
        let expected: Array<Float64> = [
            0.8164965809277261,
            0.7071067811865475,
            0.5,
            0.8660254037844387,
            0.4082482904638631,
            0.8164965809277261
        ]

        // 验证结果
        @Expect(expected, score)
    }

    @TestCase
    public func testInvalidPrediction(): Unit {
        // 创建一个有向图
        let graph: Graph<Int64, DefaultEdge<String>> = GraphTypeBuilder<Int64, DefaultEdge<String>>
            .unDirected<Int64, DefaultEdge<String>>()
            .weighted(false)
            .vertexSupplier(SupplierUtil<Int64>.createIntegerSupplier())
            .edgeSupplier(SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER)
            .buildGraph()

        graph.addVertex(0)
        graph.addVertex(1)

        // 创建 SaltonIndexLinkPrediction 算法实例
        let alg: SaltonIndexLinkPrediction<Int, DefaultEdge<String>> = SaltonIndexLinkPrediction<Int, DefaultEdge<String>>(graph)

        // 测试异常情况
        try {
            alg.predict(0, 1)
            // 如果未抛出异常，测试失败
            @Assert(false)
        } catch (e : Exception) {
            // 验证异常消息是否匹配
            @Assert(e.message == "Query vertex with zero neighbors")
        }
    }
}