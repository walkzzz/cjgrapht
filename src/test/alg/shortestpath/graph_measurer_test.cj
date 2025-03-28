package cjgrapht.test.alg.shortestpath

import cjgrapht.alg.interfaces.*
import cjgrapht.alg.shortestpath.*
import cjgrapht.generate.*
import cjgrapht.graph.*
import std.collection.*
import std.math.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class GraphMeasurerTest {

    private func getGraph1() : Graph<Int64, DefaultEdge<Int>> {
        let g: SimpleGraph<Int, DefaultEdge<Int>> = SimpleGraph<Int, DefaultEdge<Int>>({=> DefaultEdge<Int>()})
        
        // 添加顶点 0-6
        for (i in 0..7) {
            g.addVertex(Int64(i))
        }
        
        // 添加边
        g.addEdge(0, 1)
        g.addEdge(1, 2)
        g.addEdge(1, 3)
        g.addEdge(1, 5)
        g.addEdge(3, 4)
        g.addEdge(5, 6)
        
        return g
    }

    private func getGraph2() : Graph<Int64, DefaultEdge<Int>> { 
        let g: SimpleGraph<Int, DefaultEdge<Int>> = SimpleGraph<Int, DefaultEdge<Int>>({=> DefaultEdge<Int>()})

        for (i in 0..7) {
            g.addVertex(Int64(i))
        }

        g.addEdge(0, 1)
        g.addEdge(1, 2)
        g.addEdge(1, 3)
        g.addEdge(1, 4)
        g.addEdge(1, 5)
        g.addEdge(5, 6)

        return g
    }

    @TestCase
    public func testVertexEccentricityG1() {
        let g1 = getGraph1()
        let fw = FloydWarshallShortestPaths<Int64, DefaultEdge<Int>>(g1)
        let spAlgs = ArrayList<ShortestPathAlgorithm<Int64, DefaultEdge<Int>>>([fw])

        for (spAlg in spAlgs) {
            let gdm = GraphMeasurer(g1, spAlg)
            let vertexEccentricity = gdm.getVertexEccentricityMap()

            @Expect(vertexEccentricity.get(0).getOrThrow(), 3.0)
            @Expect(vertexEccentricity.get(1).getOrThrow(), 2.0)
            @Expect(vertexEccentricity.get(2).getOrThrow(), 3.0)
            @Expect(vertexEccentricity.get(3).getOrThrow(), 3.0)
            @Expect(vertexEccentricity.get(4).getOrThrow(), 4.0)
            @Expect(vertexEccentricity.get(5).getOrThrow(), 3.0)
            @Expect(vertexEccentricity.get(6).getOrThrow(), 4.0)
        }
    }

    @TestCase
    public func testVertexEccentricityG2() {
        let g2 = getGraph2()
        let fw = FloydWarshallShortestPaths<Int64, DefaultEdge<Int>>(g2)
        let spAlgs = ArrayList<ShortestPathAlgorithm<Int64, DefaultEdge<Int>>>([fw])

        for (spAlg in spAlgs) {
            let gdm = GraphMeasurer(g2, spAlg)
            let vertexEccentricity = gdm.getVertexEccentricityMap()

            @Expect(vertexEccentricity.get(0).getOrThrow(), 3.0)
            @Expect(vertexEccentricity.get(1).getOrThrow(), 2.0)
            @Expect(vertexEccentricity.get(2).getOrThrow(), 3.0)
            @Expect(vertexEccentricity.get(3).getOrThrow(), 3.0)
            @Expect(vertexEccentricity.get(4).getOrThrow(), 3.0)
            @Expect(vertexEccentricity.get(5).getOrThrow(), 2.0)
            @Expect(vertexEccentricity.get(6).getOrThrow(), 3.0)
        }
    }

    @TestCase
    public func testDiameterEmptyGraph() {
        let g = SimpleGraph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
        
        // 使用 Floyd-Warshall 最短路径算法
        let fw = FloydWarshallShortestPaths<Int64, DefaultEdge<Int64>>(g)
        let gdm = GraphMeasurer(g, fw)
        
        let diameter = gdm.getDiameter()
        
        @Expect(diameter, 0.0)
    }

    @TestCase
    public func testDiameterDisconnectedGraph() {
        let g = SimpleGraph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
        
        // 添加顶点
        g.addVertex(0)
        g.addVertex(1)
        
        // 使用 Floyd-Warshall 最短路径算法
        let fw = FloydWarshallShortestPaths<Int64, DefaultEdge<Int64>>(g)
        let gdm = GraphMeasurer(g, fw)
        
        // 获取直径
        let diameter = gdm.getDiameter()
        
        // 断言直径为无穷大
        @Expect(Float64.Inf, diameter)
    }

    @TestCase
    public func testDiameterDirectedGraph1() {
        let g = SimpleDirectedWeightedGraph<Int64, DefaultWeightedEdge<Int64>>({=> DefaultWeightedEdge<Int64>()})
        
        // 添加带权重的边
        g.addVertex(0)
        g.addVertex(1)
        g.addEdge(0, 1)
        g.setEdgeWeight(g.getEdge(0, 1).getOrThrow(), 10.0)
        
        // 使用默认最短路径算法
        let fw = FloydWarshallShortestPaths<Int64, DefaultWeightedEdge<Int64>>(g)
        let gdm = GraphMeasurer(g, fw)
        
        // 获取图的直径
        let diameter = gdm.getDiameter()
        
        // 断言直径为无穷大
        @Expect(Float64.Inf, diameter)
    }

    @TestCase
    public func testDiameterDirectedGraph2() {
        let g = SimpleDirectedWeightedGraph<Int64, DefaultWeightedEdge<Int64>>({=> DefaultWeightedEdge<Int64>()})
        
        // 添加带权重的边
        g.addVertex(0)
        g.addVertex(1)
        g.addEdge(0, 1)
        g.setEdgeWeight(g.getEdge(0, 1).getOrThrow(), 10.0)
        
        g.addEdge(1, 0)
        g.setEdgeWeight(g.getEdge(1, 0).getOrThrow(), 12.0)
        
        // 使用默认最短路径算法
        let fw = FloydWarshallShortestPaths<Int64, DefaultWeightedEdge<Int64>>(g)
        let gdm = GraphMeasurer(g, fw)
        
        // 获取图的直径
        let diameter = gdm.getDiameter()
        
        // 断言直径为 12.0
        @Expect(diameter, 12.0)
    }

    @TestCase
    public func testRadiusEmptyGraph() {
        let g = SimpleGraph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
        
        // 使用默认最短路径算法
        let fw = FloydWarshallShortestPaths<Int64, DefaultEdge<Int64>>(g)
        let gdm = GraphMeasurer(g, fw)
        
        // 获取图的半径
        let radius = gdm.getRadius()
        
        // 断言半径为 0.0
        @Expect(radius, 0.0)
    }

    @TestCase
    public func testRadiusDisconnectedGraph() {
        let g = SimpleGraph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
        
        // 添加顶点
        g.addVertex(0)
        g.addVertex(1)
        
        // 使用默认最短路径算法
        let fw = FloydWarshallShortestPaths<Int64, DefaultEdge<Int64>>(g)
        let gdm = GraphMeasurer(g, fw)
        
        // 获取图的半径
        let radius = gdm.getRadius()
        
        // 断言图的半径为无限大
        @Expect(Float64.Inf, radius)
    }

    @TestCase
    public func testGraphCenterG1() {
        let g1 = getGraph1()
        let fw = FloydWarshallShortestPaths<Int64, DefaultEdge<Int64>>(g1)
        let gdm = GraphMeasurer(g1, fw)
        
        // 获取图的中心
        let graphCenter1: HashSet<Int64> = HashSet<Int64>(gdm.getGraphCenter())
        
        // 创建包含元素 1 的集合
        let expectedCenter: HashSet<Int64> = HashSet<Int64>([1])
        
        // 断言 graphCenter1 和 expectedCenter 相等
        @Expect(graphCenter1, expectedCenter)
    }

    @TestCase
    public func testGraphPeripheryG2() {
        let g2 = getGraph2()
        let fw = FloydWarshallShortestPaths<Int64, DefaultEdge<Int64>>(g2)
        let gdm = GraphMeasurer(g2, fw)
        
        // 获取图的外周点并转换为 HashSet 类型
        let graphPeriphery2: HashSet<Int64> = HashSet<Int64>(gdm.getGraphPeriphery())
        
        // 期望的外周点集合
        let expectedPeriphery: HashSet<Int64> = HashSet<Int64>([0, 2, 3, 4, 6])
        
        // 断言 graphPeriphery2 和 expectedPeriphery 相等
        @Expect(graphPeriphery2, expectedPeriphery)
    }

    @TestCase
    public func testGraphPseudoPeripheryG1() {
        let g1 = getGraph1()
        let fw = FloydWarshallShortestPaths<Int64, DefaultEdge<Int64>>(g1)
        let gdm = GraphMeasurer(g1, fw)
        
        // 获取伪外周点并转换为 HashSet 类型
        let graphPseudoPeriphery1: HashSet<Int64> = HashSet<Int64>(gdm.getGraphPseudoPeriphery())
        
        // 期望的伪外周点集合
        let expectedPseudoPeriphery: HashSet<Int64> = HashSet<Int64>([4, 6])
        
        // 断言 graphPseudoPeriphery1 是否等于 expectedPseudoPeriphery
        @Expect(graphPseudoPeriphery1, expectedPseudoPeriphery)
    }

    @TestCase
    public func testGraphPseudoPeripheryG2() {
        let g2 = getGraph2()
        let fw = FloydWarshallShortestPaths<Int64, DefaultEdge<Int64>>(g2)
        let gdm = GraphMeasurer(g2, fw)
        
        // 获取伪外周点并转换为 HashSet 类型
        let graphPseudoPeriphery2: HashSet<Int64> = HashSet<Int64>(gdm.getGraphPseudoPeriphery())
        
        // 期望的伪外周点集合
        let expectedPseudoPeriphery: HashSet<Int64> = HashSet<Int64>([0, 2, 3, 4, 6])
        
        // 断言 graphPseudoPeriphery2 是否等于 expectedPseudoPeriphery
        @Expect(graphPseudoPeriphery2, expectedPseudoPeriphery)
    }

}