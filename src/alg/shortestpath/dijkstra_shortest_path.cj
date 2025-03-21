package cjgrapht.alg.shortestpath

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import cjgrapht.util.*
import std.collection.*
import std.math.*

public class DijkstraShortestPath<V, E> <: BaseShortestPathAlgorithm<V, E>
    where E <: Equatable<E> & ToString & Hashable,
          V <: Equatable<V> & ToString & Hashable {

    private let radius: Float64
    private var distances: HashMap<V, Float64>  // 存储每个节点的最短距离
    private var predecessors: HashMap<V, E>     // 存储每个节点的前驱节点（边）

    // 构造函数：初始化图、半径并验证半径合法性
    public DijkstraShortestPath(graph: Graph<V, E>, radius: Float64) {
        super(graph)
        if (radius < 0.0) {
            throw IllegalArgumentException("Radius must be non-negative")
        }

        for (e in graph.edgeSet()) {
            let weight = graph.getEdgeWeight(e)
            if (weight < 0.0) {
                throw IllegalArgumentException("Graph contains negative edge weights")
            }
        }

        this.radius = radius
        this.distances = HashMap<V, Float64>()
        this.predecessors = HashMap<V, E>()
    }

    // 静态方法：查找两个节点之间的最短路径
    public static func findPathBetween<V, E>(graph: Graph<V, E>, source: V, sink: V): ?GraphPath<V, E>
        where E <: Equatable<E> & ToString & Hashable, V <: Equatable<V> & ToString & Hashable {
        let dijkstra = DijkstraShortestPath<V, E>(graph, Float64.Inf)
        return dijkstra.getPath(source, sink)
    }

    // 获取源节点到目标节点的最短路径
    public override func getPath(source: V, sink: V): ?GraphPath<V, E> {
        if (!graph.containsVertex(source)) {
            throw IllegalArgumentException("Graph must contain the source vertex!")
        }

        if (!graph.containsVertex(sink)) {
            throw IllegalArgumentException("Graph must contain the sink vertex!")
        }

        if (source == sink) {
            return createEmptyPath(source, sink)  // 如果源节点等于目标节点，返回空路径
        }

        dijkstra(source)  // 执行Dijkstra算法
        return reconstructPath(source, sink)  // 重建路径
    }

    // 获取源节点到所有其他节点的最短路径
    public override func getPaths(source: V): SingleSourcePaths<V, E> {
        if (!graph.containsVertex(source)) {
            throw IllegalArgumentException("Graph must contain the source vertex!")
        }

        dijkstra(source)

        // 构造符合 TreeSingleSourcePathsImpl 需求的 map
        let map = HashMap<V, (Float64, ?E)>()

        for (v in distances.keys()) {
            let distance = distances[v]
            let predecessor: ?E = if (predecessors.contains(v)) {
                predecessors[v]  // 只有 predecessors 里有值时才取
            } else {
                None  // 保持安全性
            }
            map[v] = (distance, predecessor)
        }

        return TreeSingleSourcePathsImpl<V, E>(graph, source, map)
    }

    // 比较函数：用于最小堆中的元组比较
    private func compareTuples(a: (V, Float64), b: (V, Float64)): Int64 {
        let (_, valueA) = a  // 解构 a
        let (_, valueB) = b  // 解构 b

        if (valueA < valueB) {
            return -1
        } else if (valueA == valueB) {
            return 0
        } else {
            return 1
        }
    }

    // 执行Dijkstra算法
    private func dijkstra(source: V) {
        // 创建最小堆，并传入比较函数
        let queue = MinimumHeap<(V, Float64)>(compareTuples)
        let inQueue = HashMap<V, Float64>()  // 记录队列中节点的当前距离
        distances.clear()  // 清空距离表
        predecessors.clear()  // 清空前驱节点表

        // 初始化所有节点的距离为正无穷大
        for (v in graph.vertexSet()) {
            distances[v] = Float64.Inf
        }

        distances[source] = 0.0  // 源节点的距离为0
        queue.insert((source, 0.0))  // 将源节点加入最小堆
        inQueue[source] = 0.0

        while (!queue.isEmpty()) {
            // 从最小堆中取出距离最小的节点
            let minOption = queue.extractMin()
            if (minOption.isNone()) {
                throw Exception("Heap extractMin() returned None!")
            }

            let (minNode, minDist) = minOption.getOrThrow()

            // 遍历所有从节点 minNode 出发的边
            for (e in graph.outgoingEdgesOf(minNode)) {
                let u = Graphs.getOppositeVertex(graph, e, minNode)  // 获取边 e 的另一端节点 u
                let weight = graph.getEdgeWeight(e)  // 获取边的权重
                let newDist = minDist + weight  // 计算从 minNode 到 u 的新的距离

                // 如果新的距离小于 u 的当前距离，则更新 u 的距离和前驱节点
                if (newDist < distances[u]) {
                    distances[u] = newDist
                    predecessors[u] = e
                    if (inQueue.contains(u)) {
                        // 如果 u 已经在队列中，更新其距离
                        queue.insert((u, newDist))
                    } else {
                        // 如果 u 不在队列中，将其加入队列
                        queue.insert((u, newDist))
                        inQueue[u] = newDist
                    }
                }
            }
        }
    }

    // 根据前驱节点信息重建从源节点到目标节点的路径
    public func reconstructPath(source: V, sink: V): ?GraphPath<V, E> {
        if (source == sink) {
            return createEmptyPath(source, sink)  // 返回空路径
        }

        if (!predecessors.contains(sink)) {
            return None  // 如果没有目标节点的前驱节点，说明没有路径
        }

        let path = ArrayList<E>()  // 存储路径的边
        var current = sink  // 从目标节点开始构建路径
        while (current != source) {  // 直到到达源节点
            let edge = predecessors[current]  // 获取当前节点的前驱边
            path.insert(0, edge)  // 将边插入路径的最前面
            current = Graphs.getOppositeVertex(graph, edge, current)  // 更新当前节点为前驱节点
        }

        return GraphWalk<V, E>(graph, source, sink, path, distances[sink])  // 返回路径
    }
}