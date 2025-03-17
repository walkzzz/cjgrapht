package cjgrapht.alg.matching

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import cjgrapht.util.*
import std.collection.*
import std.sort.*

public class GreedyWeightedMatching<V, E> <: MatchingAlgorithm<V, E> where E <: Equatable<E> & Hashable & ToString,
    V <: Equatable<V> & Hashable & ToString {
    private let graph: ?Graph<V, E>
    private let comparator: ToleranceDoubleComparator
    private let normalizeEdgeCosts: Bool

    public init(graph: ?Graph<V, E>, normalizeEdgeCosts: Bool) {
        this(graph, normalizeEdgeCosts, DEFAULT_EPSILON)
    }

    public GreedyWeightedMatching(graph: ?Graph<V, E>, normalizeEdgeCosts: Bool, epsilon: Float64) {
        if (graph.isNone()) {
            throw Exception("Input graph cannot be null")
        }
        this.graph = graph
        this.comparator = ToleranceDoubleComparator(epsilon)
        this.normalizeEdgeCosts = normalizeEdgeCosts
    }

    public func getMatching(): Matching<V, E> {
        // graph 肯定不为空,后面解构放心用
        let graphUnWarp = graph.getOrThrow()

        var allEdges = Array<E>(graphUnWarp.edgeSet())
        // 重写排序
        allEdges.sortBy(stable: true) {
            e1: E, e2: E => if (normalizeEdgeCosts) {
                // 计算边e1两端顶点的度数之和
                let sourceE1 = graphUnWarp.getEdgeSource(e1)
                let targetE1 = graphUnWarp.getEdgeTarget(e1)
                let degreeE1 = graphUnWarp.degreeOf(sourceE1) + graphUnWarp.degreeOf(targetE1)

                // 计算边e2两端顶点的度数之和
                let sourceE2 = graphUnWarp.getEdgeSource(e2)
                let targetE2 = graphUnWarp.getEdgeTarget(e2)
                let degreeE2 = graphUnWarp.degreeOf(sourceE2) + graphUnWarp.degreeOf(targetE2)

                // 计算归一化权重并进行比较
                let normalizedWeightE2 = graphUnWarp.getEdgeWeight(e2) / Float64(degreeE2)
                let normalizedWeightE1 = graphUnWarp.getEdgeWeight(e1) / Float64(degreeE1)

                if (normalizedWeightE2 > normalizedWeightE1) {
                    return Ordering.GT // e2权重大于e1，降序排列
                } else if (normalizedWeightE2 < normalizedWeightE1) {
                    return Ordering.LT
                } else {
                    return Ordering.EQ // 保持稳定排序
                }
            } else {
                // 直接比较原始权重
                let weightE2 = graphUnWarp.getEdgeWeight(e2)
                let weightE1 = graphUnWarp.getEdgeWeight(e1)

                if (weightE2 > weightE1) {
                    return Ordering.GT // 降序排列
                } else if (weightE2 < weightE1) {
                    return Ordering.LT
                } else {
                    return Ordering.EQ
                }
            }
        }

        var machingWeighted: Float64 = 0.0
        let matching = HashSet<E>()
        let matchedVertices = HashSet<V>()
        for (e in allEdges) {
            let edgeWeight = graphUnWarp.getEdgeWeight(e)
            let s: V = graphUnWarp.getEdgeSource(e)
            let t: V = graphUnWarp.getEdgeTarget(e)
            if (s != t && comparator.compare(edgeWeight, 0.0) > 0) {
                if (!matchedVertices.contains(s) && !matchedVertices.contains(t)) {
                    matching.put(e)
                    matchedVertices.put(s)
                    matchedVertices.put(t)
                    machingWeighted += edgeWeight
                }
            }
        }

        return MatchingImpl<V, E>(graphUnWarp, matching, machingWeighted)
    }
}
