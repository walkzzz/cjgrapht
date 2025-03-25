package cjgrapht.alg.shortestpath

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import cjgrapht.util.*
import std.collection.*
import std.math.*

/**
 * 抽象类 BaseManyToManyShortestPaths 负责处理多源多目标最短路径计算
 */
public abstract class BaseManyToManyShortestPaths<V, E> <: ManyToManyShortestPathsAlgorithm<V, E> 
    where V <: Equatable<V> & Hashable & ToString, E <: Equatable<E> & ToString & Hashable {
    
    protected let graph: Graph<V, E>

    public init(graph: Graph<V, E>) {
        this.graph = graph
    }

    public override func getPath(source: V, sink: V): ?GraphPath<V, E> {
        let sources = ArrayList<V>()
        sources.append(source)
        let sinks = ArrayList<V>()
        sinks.append(sink)
        return getManyToManyPaths(sources, sinks).getPath(source, sink)
    }

    public override func getPathWeight(source: V, sink: V): Float64 {
        let path: ?GraphPath<V, E> = getPath(source, sink)
        if (path.isNone()) {
            return Float64.Inf
        } else {
            return path.getOrThrow().getWeight()
        }
    }

    public override func getPaths(source: V): SingleSourcePaths<V, E> {
        if (!graph.containsVertex(source)) {
            throw IllegalArgumentException("Graph must contain the source vertex!")
        }

        let paths = HashMap<V, ?GraphPath<V, E>>()
        for (v in graph.vertexSet()) {
            paths[v] = getPath(source, v)
        }
        return ListSingleSourcePathsImpl<V, E>(graph, source, paths)
    }

    /**
     * 计算给定图中从 source 到 targets 的最短路径树
     */
    public static func getShortestPathsTree<V, E>(graph: Graph<V, E>, source: V, targets: ArrayList<V>)
        : SingleSourcePaths<V, E> 
        where E <: Equatable<E> & ToString & Hashable, V <: Equatable<V> & ToString & Hashable {

        let iterator = DijkstraClosestFirstIterator<V, E>(graph, source, Float64.Inf)  // 最小堆比较器

        var reachedTargets = 0
        while (iterator.hasNext() && reachedTargets < targets.size) {
            let v = iterator.next().getOrThrow()
            if (targets.contains(v)) {
                reachedTargets += 1
            }
        }

        let distanceAndPredecessorMap = iterator.getDistanceAndPredecessorMap()

        return TreeSingleSourcePathsImpl<V, E>(graph, source, distanceAndPredecessorMap)
    }
}
