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
        let vertexList = ArrayList<V>()

        // traverse forward path
        var v = common
        while (true) {
            let e = forwardFrontier.getTreeEdge(v)
            if (e.isNone()) {
                break
            }

            edgeList.insert(0, e.getOrThrow())
            v = Graphs.getOppositeVertex(graph, e.getOrThrow(), v)
            vertexList.insert(0, v)
        }

        // traverse reverse path
        v = common
        while (true) {
            let e = backwardFrontier.getTreeEdge(v)
            if (e.isNone()) {
                break
            }

            edgeList.append(e.getOrThrow())
            v = Graphs.getOppositeVertex(graph, e.getOrThrow(), v)
            vertexList.append(v)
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
