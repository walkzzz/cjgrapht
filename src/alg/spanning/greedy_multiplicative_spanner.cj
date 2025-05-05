package cjgrapht.alg.spanning

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import cjgrapht.util.*
import std.collection.*
import std.math.*

public open class GreedyMultiplicativeSpanner<V, E> <: SpannerAlgorithm<E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    public let graph: Graph<V, E>
    public let k: Int64
    private static let MAX_K: Int64 = 1 << 29

    public init(graph: Graph<V, E>, k: Int64) {
        this.graph = graph
        if (!graph.getType().isUndirected()) {
            throw IllegalArgumentException("graph is not undirected")
        }
        if (k <= 0) {
            throw IllegalArgumentException("k should be positive in (2k-1)-spanner construction")
        }
        this.k = min(k, MAX_K)
    }

    public func getSpanner(): Spanner<E> {
        if (graph.getType().isWeighted()) {
            return WeightedSpannerAlgorithm(graph, k).run()
        } else {
            return UnweightedSpannerAlgorithm(graph, k).run()
        }
    }
}

public abstract class SpannerAlgorithmBase<V, E> <: GreedyMultiplicativeSpanner<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    public SpannerAlgorithmBase(graph: Graph<V, E>, k: Int64) {
        super(graph, k)
    }

    public func isSpannerReachable(s: V, t: V, distance: Float64): Bool

    public func addSpannerEdge(s: V, t: V, weight: Float64): Unit

    public func run(): Spanner<E> {
        let allEdges: ArrayList<E> = ArrayList<E>(graph.edgeSet())
        allEdges.sortBy(stable: false,
            comparator: {e1: E, e2: E => graph.getEdgeWeight(e1).compare(graph.getEdgeWeight(e2))})

        let minWeight: Float64 = graph.getEdgeWeight(allEdges[0])
        if (minWeight < 0.0) {
            throw IllegalArgumentException("Illegal edge weight: negative")
        }

        let edgeList: Set<E> = HashSet<E>()
        var edgeListWeight: Float64 = 0.0

        for (e in allEdges) {
            let s: V = graph.getEdgeSource(e)
            let t: V = graph.getEdgeTarget(e)

            if (!(s == t)) {
                let eWeight: Float64 = graph.getEdgeWeight(e)
                if (!(isSpannerReachable(s, t, Float64(2 * k - 1) * eWeight))) {
                    edgeList.put(e)
                    edgeListWeight += eWeight
                    addSpannerEdge(s, t, eWeight)
                }
            }
        }
        return SpannerImpl<E>(edgeList, edgeListWeight)
    }
}

private class UnweightedSpannerAlgorithm<V, E> <: SpannerAlgorithmBase<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    protected let spanner: Graph<V, E>
    protected let vertexDistance: Map<V, Int64>
    protected let queue: ArrayList<V>
    protected let touchedVertices: ArrayList<V>

    public UnweightedSpannerAlgorithm(graph: Graph<V, E>, k: Int64) {
        super(graph, k)

        spanner = GraphTypeBuilder<V, E>
            .unDirected<V, E>()
            .allowingMultipleEdges(false)
            .allowingSelfLoops(false)
            .edgeSupplier(graph.getEdgeSupplier())
            .buildGraph()
        touchedVertices = ArrayList<V>(graph.vertexSet().size)

        for (v in graph.vertexSet()) {
            spanner.addVertex(v)
            touchedVertices.append(v)
        }

        vertexDistance = CollectionUtil.newHashMapWithExpectedSize(graph.vertexSet().size)
        queue = ArrayList<V>()
    }

    public func isSpannerReachable(s: V, t: V, hops: Float64): Bool {
        // 初始化距离和队列
        while (!touchedVertices.isEmpty()) {
            let u: V = touchedVertices.remove(0)
            vertexDistance[u] = Int64.Max
        }

        while (!queue.isEmpty()) {
            queue.remove(0)
        }

        // BFS
        touchedVertices.append(s)
        queue.append(s)
        vertexDistance[s] = 0

        while (!queue.isEmpty()) {
            let u: V = queue.remove(0)
            let uDistance: Int64 = vertexDistance[u]

            if (u == t) {
                return Float64(uDistance) <= hops
            }

            for (e in spanner.edgesOf(u)) {
                let v: V = Graphs.getOppositeVertex(spanner, e, u)
                let vDistance: Int64 = vertexDistance[v]

                if (vDistance == Int64.Max) {
                    touchedVertices.append(v)
                    vertexDistance[v] = uDistance + 1
                    queue.append(v)
                }
            }
        }
        return false;
    }

    public func addSpannerEdge(s: V, t: V, _: Float64): Unit {
        spanner.addEdge(s, t);
    }
}

private class WeightedSpannerAlgorithm<V, E> <: SpannerAlgorithmBase<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    protected let spanner: Graph<V, DefaultWeightedEdge<V>>
    protected let heap: MinimumHeap<(Float64, V)>
    protected let nodes: Map<V, (Float64, V)>

    // 比较元组 (Float64,V) 用于最小堆排序
    private static func compareTuples(a: (Float64, V), b: (Float64, V)): Int64 {
        let (valueA, _) = a
        let (valueB, _) = b

        if (valueA < valueB) {
            return -1
        } else if (valueA == valueB) {
            return 0
        } else {
            return 1
        }
    }

    public WeightedSpannerAlgorithm(graph: Graph<V, E>, k: Int64) {
        super(graph, k)
        this.spanner = SimpleWeightedGraph<V, DefaultWeightedEdge<V>>({=> DefaultWeightedEdge<V>()})
        for (v in graph.vertexSet()) {
            spanner.addVertex(v)
        }

        // 初始化堆
        this.heap = MinimumHeap<(Float64, V)>(compareTuples)
        this.nodes = HashMap<V, (Float64, V)>()
    }

    public func isSpannerReachable(s: V, t: V, distance: Float64): Bool {
        heap.clear()
        nodes.clear()
        let sNode: (Float64, V) = (0.0, s)
        heap.insert(sNode)
        nodes[s] = sNode

        while (!heap.isEmpty()) {
            let uNode: (Float64, V) = heap.extractMin().getOrThrow()
            let (uDistance, u) = uNode
            if (uDistance > distance) {
                return false;
            }
            if (u == t) {
                return true;
            }

            // 判断邻边
            for (e in spanner.edgesOf(u)) {
                let v: V = Graphs.getOppositeVertex(spanner, e, u)
                let vDistance: Float64 = uDistance + spanner.getEdgeWeight(e)
                var vNode: (Float64, V)
                if (!nodes.contains(v)) {
                    vNode = (vDistance, v)
                    heap.insert(vNode)
                    nodes[v] = vNode
                } else {
                    vNode = nodes[v]
                    let (vNodeDistance, _) = vNode
                    if (vDistance < vNodeDistance) {
                        vNode = (vDistance, v)
                        heap.decreaseKey(vNode)
                    }
                }
            }
        }

        return false;
    }

    public func addSpannerEdge(s: V, t: V, weight: Float64): Unit {
        Graphs.addEdge(spanner, s, t, weight)
    }
}
