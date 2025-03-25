package cjgrapht.alg.interfaces

import cjgrapht.graph.*
import std.collection.*

/**
 * 多对多最短路径算法接口，继承自 ShortestPathAlgorithm
 */
public interface ManyToManyShortestPathsAlgorithm<V, E> <: ShortestPathAlgorithm<V, E> 
    where E <: Equatable<E> & ToString, V <: Equatable<V> & ToString & Hashable {

    /**
     * 计算从 sources 中的所有顶点到 targets 中所有顶点的最短路径
     */
    func getManyToManyPaths(sources: ArrayList<V>, targets: ArrayList<V>): ManyToManyShortestPaths<V, E>
}

/**
 * 表示从所有源顶点到所有目标顶点的一组路径
 */
public interface ManyToManyShortestPaths<V, E>
    where E <: Equatable<E> & ToString, V <: Equatable<V> & ToString & Hashable {

    func getSources(): ArrayList<V>

    func getTargets(): ArrayList<V>

    func getPath(source: V, target: V): ?GraphPath<V, E>

    func getWeight(source: V, target: V): Float64
}

/**
 * 多对多最短路径实现的基类
 */
public abstract class BaseManyToManyShortestPathsImpl<V, E> <: ManyToManyShortestPaths<V, E> 
    where E <: Equatable<E> & ToString, V <: Equatable<V> & ToString & Hashable {

    private let sources: ArrayList<V>
    private let targets: ArrayList<V>

    public override func getSources(): ArrayList<V> {
        return sources
    }

    public override func getTargets(): ArrayList<V> {
        return targets
    }

    protected init(sources: ArrayList<V>, targets: ArrayList<V>) {
        this.sources = sources
        this.targets = targets
    }

    /**
     * 验证 source 和 target 是否正确
     */
    protected func assertCorrectSourceAndTarget(source: V, target: V) {
        let optSource = Some(source)
        let optTarget = Some(target)

        if (optSource.isNone() || optTarget.isNone()) {
            throw Exception("source or target should not be null!")
        }

        if (!sources.contains(source) || !targets.contains(target)) {
            throw IllegalArgumentException(
                "paths between (source) and (target) is not computed"
            )
        }
    }
}
