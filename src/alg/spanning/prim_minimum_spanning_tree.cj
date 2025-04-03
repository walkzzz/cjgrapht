package cjgrapht.alg.spanning

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import cjgrapht.util.*
import std.collection.*
import std.math.*

public class VertexInfo<E> where E <: Equatable<E> & ToString & Hashable {
    public var id: Int64
    public var spanned: Bool
    public var distance: Float64
    public var edgeFromParent: ?E

    public VertexInfo(id: Int64) {
        this.id = id
        this.spanned = false
        this.distance = Float64.Max
        this.edgeFromParent = None
    }
}

public class PrimMinimumSpanningTree<V, E> <: SpanningTreeAlgorithm<E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    private let g: Graph<V, E>

    public init(graph: Graph<V, E>) {
        this.g = graph
    }

    // 比较函数，比较两个 VertexInfo 对象的距离
    public static func compareVertexInfo(v1: VertexInfo<E>, v2: VertexInfo<E>) {
        if (v1.distance < v2.distance) {
            return -1
        } else if (v1.distance > v2.distance) {
            return 1
        } else {
            return 0
        }
    }

    public override func getSpanningTree(): SpanningTree<E> {
        let minimumSpanningTreeEdgeSet: Set<E> = CollectionUtil.newHashSetWithExpectedSize(g.vertexSet().size)
        var spanningTreeWeight: Float64 = 0.0
        let n: Int64 = g.vertexSet().size

        //顶点映射
        let vertexToIntegerMapping: VertexToIntegerMapping<V> = Graphs.getVertexToIntegerMapping(g)
        let vertexMap: Map<V, Int64> = vertexToIntegerMapping.getVertexMap()
        let indexList: ArrayList<V> = vertexToIntegerMapping.getIndexList()

        //初始化顶点信息和堆
        var vertices: ArrayList<VertexInfo<E>> = ArrayList<VertexInfo<E>>(n, {i => VertexInfo(i)})
        var minHeap: MinimumHeap<VertexInfo<E>> = MinimumHeap<VertexInfo<E>>(compareVertexInfo)
        var i: Int64 = 0
        while (i < n) {
            vertices[i] = VertexInfo(i)
            vertices[i].distance = Float64.Max
            minHeap.insert(vertices[i])
            i++
        }

        // 设置起始顶点
        vertices[0].distance = 0.0
        minHeap.decreaseKey(vertices[0])

        while (!minHeap.isEmpty()) {
            let vertexInfo: VertexInfo<E> = minHeap.extractMin().getOrThrow()
            let p: V = indexList[vertexInfo.id]
            vertexInfo.spanned = true

            // 将从父节点到当前节点的边添加到生成树
            if (!vertexInfo.edgeFromParent.isNone()) {
                minimumSpanningTreeEdgeSet.put(vertexInfo.edgeFromParent.getOrThrow())
                spanningTreeWeight += g.getEdgeWeight(vertexInfo.edgeFromParent.getOrThrow())
            }

            // 更新所有未遍历的邻居
            for (e in g.edgesOf(p)) {
                let q: V = Graphs.getOppositeVertex(g, e, p)
                let id: Int64 = vertexMap[q]

                if (!vertices[id].spanned) {
                    let cost: Float64 = g.getEdgeWeight(e)

                    if (cost < vertices[id].distance) {
                        vertices[id].distance = cost
                        vertices[id].edgeFromParent = e
                        minHeap.decreaseKey(vertices[id])
                    }
                }
            }
        }

        return SpanningTreeImpl(minimumSpanningTreeEdgeSet, spanningTreeWeight)
    }
}
