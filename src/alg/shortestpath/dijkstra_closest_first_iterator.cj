package cjgrapht.alg.shortestpath

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import std.collection.*
import cjgrapht.util.*
import std.math.*

public class DijkstraClosestFirstIterator<V, E> 
    <: Iterator<V> where E <: Equatable<E> & ToString, V <: Equatable<V> & Hashable & ToString { 

    protected let graph: Graph<V, E>  // 图对象
    private let source: V  // 源点
    private let radius: Float64  // 搜索半径
    private var seen: Map<V, (Float64, ?E)>  // 存储节点到 (距离, 前驱边) 的映射
    private var heap: MinimumHeap<(V, Float64)>  // 最小堆，存储 (距离, 节点)

    // 比较元组 (V, Float64) 用于最小堆排序
    private static func compareTuples(a: (V, Float64), b: (V, Float64)): Int64 {
        let (_, valueA) = a
        let (_, valueB) = b

        if (valueA < valueB) {
            return -1
        } else if (valueA == valueB) {
            return 0
        } else {
            return 1
        }
    }

    // 构造函数
    public DijkstraClosestFirstIterator(graph: Graph<V, E>, source: V, radius: Float64) {
        this.graph = graph
        this.source = source

        if (radius < 0.0) {
            throw IllegalArgumentException("Radius must be non-negative")
        }
        this.radius = radius

        this.seen = HashMap<V, (Float64, ?E)>()
        this.heap = MinimumHeap<(V, Float64)>(compareTuples)

        // 初始化源节点
        updateDistance(source, None, 0.0)
    }

    // 检查是否还有下一个节点
    public func hasNext(): Bool {
        // 清理堆中所有超过 radius 的元素
        while (!heap.isEmpty()) {
            let vNode = heap.peek().getOrThrow()
            let (_, vDistance) = vNode

            if (vDistance <= radius) {
                return true
            }
            heap.extractMin()  // 弹出超出范围的元素
        }
        return false
    }

    // 获取下一个节点
    public func next(): ?V {
        if (!hasNext()) {
            throw Exception("NoSuchElement")
        }

        let vNode = heap.extractMin().getOrThrow()
        let (v, vDistance) = vNode

        // 遍历 v 的所有出边
        for (e in graph.outgoingEdgesOf(v)) {
            let u: V
            if (graph.getEdgeSource(e) == v) {
                u = graph.getEdgeTarget(e)
            } else {
                u = graph.getEdgeSource(e)
            }

            let eWeight = graph.getEdgeWeight(e)

            if (eWeight < 0.0) {
                throw Exception("Negative edge weight not allowed")
            }

            let newDistance = vDistance + eWeight
            updateDistance(u, e, newDistance)
        }

        return v
    }

    // 获取距离和前驱节点的映射
    public func getDistanceAndPredecessorMap(): Map<V, (Float64, ?E)> {
        var distanceAndPredecessorMap = HashMap<V, (Float64, ?E)>()

        for ((v, vData) in seen) {
            let (vDistance, _) = vData  // 正确解构元组

            if (radius < vDistance) {
                continue
            }

            distanceAndPredecessorMap.put(v, vData)
        }

        return distanceAndPredecessorMap
    }

    // 更新节点 v 的距离信息
    private func updateDistance(v: V, e: ?E, newDistance: Float64) {
        let shouldUpdate: Bool

        if (seen.contains(v)) {
            let (existingDistance, _) = seen.get(v).getOrThrow()
            shouldUpdate = newDistance < existingDistance
        } else {
            shouldUpdate = true
        }

        if (shouldUpdate) {
            seen.put(v, (newDistance, e))

            // 只有当 newDistance 小于等于 radius，才进行堆操作
            if (newDistance <= radius) {
                var indexToRemove: ?Int64 = None  // 记录要删除的索引

                // 遍历堆找到该节点的索引
                for (i in 0..heap.size()) {
                    let (vertex, _) = heap[i]  // 解构 tuple
                    if (vertex == v) {  // 如果找到匹配的 v
                        indexToRemove = i
                        break
                    }
                }

                // 如果找到了索引，则从堆中删除旧元素
                if (!indexToRemove.isNone()) {
                    heap.removeAt(indexToRemove.getOrThrow())
                }

                // 插入新的节点
                heap.insert((v, newDistance))
            }
        }
    }
}
