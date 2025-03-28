package cjgrapht.alg.shortestpath

import cjgrapht.graph.*
import std.collection.*

public class TreeMeasurer<V, E> 
    where V <: Equatable<V> & Hashable & ToString,
          E <: Equatable<E> & ToString {
    
    private let graph: Graph<V, E>
    private let parent = HashMap<V, ?V>()  // 用于路径回溯

    public init(graph: Graph<V, E>) {
        this.graph = graph
    }

    private func computeFarthestVertex(start: V) : V {
        let distance = HashMap<V, Int64>()
        let queue = ArrayList<V>()  // 使用ArrayList作为队列
        var farthest: V = start
        var maxDistance: Int64 = 0

        // 初始化队列和距离
        queue.append(start)
        distance.put(start, 0)
        parent.put(start, None)

        // 使用索引模拟队列操作
        var head = 0
        while (head < queue.size) {
            let current = queue[head]
            head += 1
            let currentDistance = distance[current]

            for (edge in graph.edgesOf(current)) {
                let neighbor = Graphs.getOppositeVertex(graph, edge, current)
                
                if (!distance.contains(neighbor)) {
                    distance.put(neighbor, currentDistance + 1)
                    parent.put(neighbor, current)
                    queue.append(neighbor)

                    if (currentDistance + 1 > maxDistance) {
                        maxDistance = currentDistance + 1
                        farthest = neighbor
                    }
                }
            }
        }
        return farthest
    }

    public func getGraphCenter() : HashSet<V> {
        if (!graph.getType().isUndirected()) {
            throw IllegalArgumentException("Graph must be undirected")
        }

        let vertices = graph.vertexSet()
        if (vertices.size==0) {
            return HashSet()
        }

        // 第一次BFS找端点v1
        let v1 = computeFarthestVertex(vertices.iterator().next().getOrThrow())
        
        parent.clear()

        // 第二次BFS找端点v2并记录parent
        let v2 = computeFarthestVertex(v1)

        // 回溯路径
        let path = ArrayList<V>()
        var current: ?V = v2
        while (current.isSome()) {
            path.append(current.getOrThrow())

            current = parent[current.getOrThrow()]
        }

        // 计算中心
        let center = HashSet<V>()
        if (path.size % 2 == 1) {
            center.put(path[path.size / 2])
        } else {
            center.put(path[path.size / 2 - 1])
            center.put(path[path.size / 2])
        }
        return center
    }
}