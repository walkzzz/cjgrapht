package cjgrapht.alg.shortestpath

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import cjgrapht.util.*
import std.collection.*
import std.math.*

public class DefaultManyToManyShortestPaths<V, E> <: BaseManyToManyShortestPaths<V, E>
    where V <: Equatable<V> & Hashable & ToString,
          E <: Equatable<E> & Hashable & ToString {

    private let function: (Graph<V, E>) -> ShortestPathAlgorithm<V, E>

    public init(graph: Graph<V, E>, function: (Graph<V, E>) -> ShortestPathAlgorithm<V, E>) {
        super(graph)
        this.function = function
    }

    private static func defaultPathFunction(g: Graph<V, E>) : ShortestPathAlgorithm<V, E> {
        return createBidirectionalDijkstra(g, Float64.Inf)
    }

    public static func withDefaultFunction(graph: Graph<V, E>) : DefaultManyToManyShortestPaths<V, E> {
        return DefaultManyToManyShortestPaths(graph, defaultPathFunction)
    }

    private static func createBidirectionalDijkstra(g: Graph<V, E>, radius: Float64) : ShortestPathAlgorithm<V, E> {
        return BidirectionalDijkstraShortestPath<V, E>(g, radius)
    }

    public func getManyToManyPaths(sources: ArrayList<V>, targets: ArrayList<V>) : ManyToManyShortestPaths<V, E> { 
        if (sources.isEmpty() || targets.isEmpty()) {
            throw IllegalArgumentException("sources and targets cannot be null")
        }

        let pathMap = HashMap<V, Map<V, GraphPath<V, E>>>() 

        for (source in sources) {
            pathMap.put(source, HashMap<V, GraphPath<V, E>>())
        }

        for (source in sources) {
            let sourcePaths = pathMap.get(source).getOrThrow()

            for (target in targets) {
                if (source == target) {
                    sourcePaths.put(target, GraphWalk.singletonWalk(graph, source, 0.0))
                    continue
                }

                let freshAlgorithm = this.function(graph)
                let pathOption = freshAlgorithm.getPath(source, target)

                if (pathOption.isSome()) {
                    sourcePaths.put(target, pathOption.getOrThrow())
                } 
            }
        }

        return DefaultManyToManyShortestPathsImpl(graph, sources, targets, pathMap)
    }
}


public class DefaultManyToManyShortestPathsImpl<V, E> <: BaseManyToManyShortestPathsImpl<V, E>
    where V <: Equatable<V> & Hashable & ToString,
          E <: Equatable<E> & Hashable & ToString {

    private let graph: Graph<V, E>
    private let pathsMap: Map<V, Map<V, GraphPath<V, E>>>

    public init(graph: Graph<V, E>, sources: ArrayList<V>, targets: ArrayList<V>, pathsMap: Map<V, Map<V, GraphPath<V, E>>>) {
        super(ArrayList<V>(sources), ArrayList<V>(targets))
        this.graph = graph
        this.pathsMap = pathsMap
    }

    public override func getPath(source: V, target: V) : Option<GraphPath<V, E>> {
        assertCorrectSourceAndTarget(source, target)

        let sourcePathsOption = pathsMap.get(source)
        if (sourcePathsOption.isNone()) {
            return None
        }
        let sourcePaths = sourcePathsOption.getOrThrow()

        let pathOption = sourcePaths.get(target)
        if (pathOption.isNone()) {
            return None
        }
        return pathOption.getOrThrow()
    }

    public override func getWeight(source: V, target: V) : Float64 {
        assertCorrectSourceAndTarget(source, target)

        let sourcePathsOption = pathsMap.get(source)
        if (sourcePathsOption.isNone()) {
            return Float64.Inf
        }
        let sourcePaths = sourcePathsOption.getOrThrow()

        let pathOption = sourcePaths.get(target)
        if (pathOption.isNone()) {
            return Float64.Inf
        }
        return pathOption.getOrThrow().getWeight()
    }
}
