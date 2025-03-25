package cjgrapht.alg.shortestpath;

import cjgrapht.alg.interfaces.*;
import cjgrapht.graph.*;
import cjgrapht.util.*;
import std.collection.*;
import std.math.*;

/**
 * DijkstraManyToManyShortestPaths 类用于计算多个源点到多个目标点之间的最短路径。
 * 该实现基于 Dijkstra 算法，并根据源点和目标点数量的对比决定是从源点进行搜索还是从目标点进行反向搜索。
 */
public class DijkstraManyToManyShortestPaths<V, E> <: BaseManyToManyShortestPaths<V, E>
    where V <: Equatable<V> & Hashable & ToString, E <: Equatable<E> & ToString & Hashable {

    /**
     * 构造函数，初始化图对象。
     * 
     * @param graph 需要进行最短路径计算的图
     */
    public init(graph: Graph<V, E>) {
        super(graph);
    }

    /**
     * 计算多个源点到多个目标点的最短路径。
     *
     * @param sources 源点集合
     * @param targets 目标点集合
     * @return 多对多最短路径的计算结果
     * @throws IllegalArgumentException 如果 sources 或 targets 为空
     */
    public func getManyToManyPaths(sources: ArrayList<V>, targets: ArrayList<V>) : ManyToManyShortestPaths<V, E> {
        if (sources.isEmpty() || targets.isEmpty()) {
            throw IllegalArgumentException("sources and targets cannot be null!");
        }

        var searchSpaces: Map<V, SingleSourcePaths<V, E>> = HashMap<V, SingleSourcePaths<V, E>>();

        // 选择较少的一方作为搜索起点
        if (sources.size >= targets.size) {
            for (source in sources) {
                searchSpaces.put(source, getShortestPathsTree(graph, source, targets));
            }

            return DijkstraManyToManyShortestPathsImpl(graph, sources, targets, false, searchSpaces);
        } else {
            let edgeReversedGraph = EdgeReversedGraph<V, E>(graph);
            for (target in targets) {
                searchSpaces.put(target, getShortestPathsTree(edgeReversedGraph, target, sources));
            }

            return DijkstraManyToManyShortestPathsImpl(graph, sources, targets, true, searchSpaces);
        }
    }
}

/**
 * DijkstraManyToManyShortestPathsImpl 是 DijkstraManyToManyShortestPaths 的具体实现类，
 * 处理源点到目标点的最短路径计算逻辑。
 */
private class DijkstraManyToManyShortestPathsImpl<V, E> <: BaseManyToManyShortestPathsImpl<V, E>
    where E <: Equatable<E> & ToString & Hashable, V <: Equatable<V> & ToString & Hashable {

    private let graph: Graph<V, E>;  // 需要进行路径计算的图
    private let reversed: Bool;  // 是否使用反向搜索
    private let searchSpaces: Map<V, SingleSourcePaths<V, E>>;  // 存储每个起点的最短路径树

    /**
     * 构造函数，初始化最短路径搜索空间。
     */
    public init(
        graph: Graph<V, E>,
        sources: ArrayList<V>,
        targets: ArrayList<V>,
        reversed: Bool,
        searchSpaces: Map<V, SingleSourcePaths<V, E>>
    ) {
        super(ArrayList<V>(sources), ArrayList<V>(targets));
        this.graph = graph;
        this.reversed = reversed;
        this.searchSpaces = searchSpaces;
    }

    /**
     * 获取从 source 到 target 的最短路径。
     */
    public override func getPath(source: V, target: V) : ?GraphPath<V, E> {
        assertCorrectSourceAndTarget(source, target)
        if (reversed) {
            let targetPathsOption = searchSpaces.get(target)

            if (targetPathsOption.isNone()) {
                return None
            }

            let targetPaths = targetPathsOption.getOrThrow()
            let reversedPathOption = targetPaths.getPath(source)
            if (reversedPathOption.isNone()) {
                return None
            }

            let reversedPath = reversedPathOption.getOrThrow()
            
            // 反转路径以匹配正常方向
            let vertices = reversedPath.getVertexList()
            let edges = reversedPath.getEdgeList()
            vertices.reverse()
            edges.reverse()
            return GraphWalk<V, E>(graph, source, target, vertices, edges, reversedPath.getWeight())
        } else {
            let sourcePathsOption = searchSpaces.get(source);
            if (sourcePathsOption.isNone()) {
                return None
            }

            let sourcePaths = sourcePathsOption.getOrThrow()

            return sourcePaths.getPath(target)
        }
    }

    /**
     * 获取从 source 到 target 的最短路径权重。
     */
    public override func getWeight(source: V, target: V) : Float64 {
        assertCorrectSourceAndTarget(source, target)
        if (reversed) {
            let targetPathsOption = searchSpaces.get(target)
            if (targetPathsOption.isNone()) {
                return Float64.Inf
            }
            let targetPaths = targetPathsOption.getOrThrow();
            return targetPaths.getWeight(source)
        } else {
            let sourcePathsOption = searchSpaces.get(source);
            if (sourcePathsOption.isNone()) {
                return Float64.Inf
            }
            let sourcePaths = sourcePathsOption.getOrThrow()
            return sourcePaths.getWeight(target)
        }
    }

}
