package cjgrapht.alg.shortestpath

import cjgrapht.graph.*
import std.collection.*
import std.math.*

public abstract class BaseBidirectionalShortestPathAlgorithm<V, E> 
    <: BaseShortestPathAlgorithm<V, E>
    where V <: Equatable<V> & Hashable & ToString, 
          E <: Equatable<E> & Hashable & ToString {

    public init(graph: Graph<V, E>) {
        super(graph)
    }

    public func createPath<V, E>(
        graph: Graph<V, E>,
        forwardFrontier: BaseSearchFrontier<V, E>,
        backwardFrontier: BaseSearchFrontier<V, E>,
        weight: Float64,
        source: V,
        common: V,
        sink: V
    ): GraphPath<V, E>
        where E <: Equatable<E> & ToString & Hashable,
            V <: Equatable<V> & ToString & Hashable {

        let edgeList = ArrayList<E>()

        // traverse forward path
        var v = common
        while (v != source) {
            let e: E = forwardFrontier.getTreeEdge(v).getOrThrow()
            edgeList.insert(0, e)
            v = graph.getEdgeSource(e)
        }

        // traverse reverse path
        v = common
        while (v != sink) {
            let e: E = backwardFrontier.getTreeEdge(v).getOrThrow()
            edgeList.insert(edgeList.size, e)
            v = graph.getEdgeTarget(e)
        }

        return GraphWalk<V, E>(graph, source, sink, edgeList, weight)
    }
}


public abstract class BaseSearchFrontier<V, E>
    where V <: Equatable<V> & Hashable & ToString, 
          E <: Equatable<E> & Hashable & ToString {
    public let graph: Graph<V, E>

    public init(graph: Graph<V, E>) {
        this.graph = graph
    }

    public func getDistance(v: V) : Float64

    public func getTreeEdge(v: V) : ?E
}
