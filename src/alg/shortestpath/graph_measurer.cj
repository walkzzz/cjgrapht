package cjgrapht.alg.shortestpath

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import cjgrapht.util.*
import std.collection.*
import std.math.*

public class GraphMeasurer<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {

    // 输入图
    private let graph: Graph<V, E>
    // 所有点对最短路径算法
    private let shortestPathAlgorithm: ShortestPathAlgorithm<V, E>

    // 顶点离心率映射
    private var eccentricityMap: Map<V, Float64> = HashMap<V, Float64>()
    // 图的直径
    private var diameter: Float64 = 0.0
    // 图的半径
    private var radius: Float64 = Float64.Inf

    // GraphMeasurer 构造函数
    public init(graph: Graph<V, E>, shortestPathAlgorithm: ShortestPathAlgorithm<V, E>) {
        this.graph = graph
        this.shortestPathAlgorithm = shortestPathAlgorithm
    }

    // 获取图的直径
    public func getDiameter() : Float64 {
        this.computeEccentricityMap()  // 计算离心率映射

        return this.diameter
    }

    // 获取图的半径
    public func getRadius() : Float64 {
        this.computeEccentricityMap()  // 计算离心率映射

        return this.radius
    }

    // 获取顶点离心率映射
    public func getVertexEccentricityMap() : Map<V, Float64> {
        this.computeEccentricityMap()  // 计算离心率映射

        return this.eccentricityMap
    }

    // 获取图的中心（离心率为半径的顶点）
    public func getGraphCenter() : Set<V> {
        this.computeEccentricityMap()  // 计算离心率映射
        var graphCenter: HashSet<V> = HashSet<V>()  // 初始化图的中心集合
        let comp = ToleranceDoubleComparator()  // 初始化比较器

        // 遍历离心率映射
        for ((key, value) in this.eccentricityMap) {
            if (comp.compare(value, this.radius) == 0) {  // 如果离心率等于半径
                graphCenter.put(key)  // 将该顶点加入图的中心
            }
        }

        return graphCenter  // 返回图的中心集合
    }

    // 获取图的边缘（离心率为直径的顶点）
    public func getGraphPeriphery() : Set<V> {
        this.computeEccentricityMap()  // 计算离心率映射
        var graphPeriphery: HashSet<V> = HashSet<V>()  // 初始化图的边缘集合
        let comp = ToleranceDoubleComparator()  // 初始化比较器

        // 遍历离心率映射
        for ((key, value) in this.eccentricityMap) {
            if (comp.compare(value, this.diameter) == 0) {  // 如果离心率等于直径
                graphPeriphery.put(key)  // 将该顶点加入图的边缘
            }
        }

        return graphPeriphery  // 返回图的边缘集合
    }

    // 获取图的伪边缘（离心率相同且路径权重相同的顶点）
    public func getGraphPseudoPeriphery() : Set<V> {
        this.computeEccentricityMap()  // 计算离心率映射
        var graphPseudoPeriphery: HashSet<V> = HashSet<V>()  // 初始化伪边缘集合
        let comp = ToleranceDoubleComparator()  // 初始化比较器

        // 遍历离心率映射
        for ((u, eccentricity) in this.eccentricityMap) {
            for (v in this.graph.vertexSet()) {
                // 获取顶点 v 的离心率
                if(let vEccentricity <- this.eccentricityMap[v] ){

                    if (comp.compare(this.shortestPathAlgorithm.getPathWeight(u, v), eccentricity) == 0 && comp.compare(eccentricity, vEccentricity) == 0) {
                        graphPseudoPeriphery.put(u)  // 满足条件的顶点加入伪边缘
                    }
                }
            }
        }

        return graphPseudoPeriphery  // 返回伪边缘集合
    }

    // 懒加载方法，计算每个顶点的离心率
    private func computeEccentricityMap() {
        if (!this.eccentricityMap.isEmpty() ){
            return  // 如果已经计算过离心率映射，则直接返回
        }

        // 计算离心率映射
        this.eccentricityMap = HashMap<V, Float64>()
        if (this.graph.getType().isUndirected() ){  // 无向图
            let vertices: ArrayList<V> = ArrayList<V>(this.graph.vertexSet())
            // 创建一个 ArrayList 来存储离心率
            var eccentricityVector: ArrayList<Float64> = ArrayList<Float64>()

            // 遍历所有顶点，初始化每个离心率为 0.0
            for (_ in 0..vertices.size) {
                eccentricityVector.append(0.0)  // 添加 0.0 到 ArrayList 中
            }

            for( i in 0..vertices.size) {
                for( j in i + 1..vertices.size) {
                    let dist: Float64 = this.shortestPathAlgorithm.getPathWeight(vertices[i], vertices[j])
                    
                    // 比较并更新离心率，使用最基本的 if 语句
                    if (eccentricityVector[i] < dist) {
                        eccentricityVector[i] = dist  // 更新为较大的值
                    }

                    if (eccentricityVector[j] < dist) {
                        eccentricityVector[j] = dist  // 更新为较大的值
                    }
                }
            }

            for( i in 0..vertices.size) {
                this.eccentricityMap.put(vertices[i], eccentricityVector[i])  // 将计算的离心率存入映射
            }
        } else {  // 有向图
            for( u in this.graph.vertexSet()) {
                var eccentricity: Float64 = 0.0
                for( v in this.graph.vertexSet()) {
                    if (eccentricity < this.shortestPathAlgorithm.getPathWeight(u, v)) {
                        eccentricity = this.shortestPathAlgorithm.getPathWeight(u, v)
                    }
                }
                this.eccentricityMap.put(u, eccentricity)  // 将离心率存入映射
            }
        }

        // 计算图的直径和半径
        if (this.eccentricityMap.isEmpty()) {
            this.diameter = 0.0
            this.radius = 0.0
        } else {
            for( v in this.graph.vertexSet() ){
                // 更新直径
                if (let eccentricity <- this.eccentricityMap[v]) { 
                    if (this.diameter < eccentricity) {
                        this.diameter = eccentricity
                    }
                    
                    // 更新半径
                    if (this.radius > eccentricity) {
                        this.radius = eccentricity
                    }
                }
            }
        }
    }
}
