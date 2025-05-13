package cjgrapht.alg.tour

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import std.collection.*

public abstract class HamiltonianCycleAlgorithmBase<V, E> <: HamiltonianCycleAlgorithm<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    protected func vertexListToTour(tour: ArrayList<V>, graph: Graph<V, E>): GraphPath<V, E> {
        tour.append(tour[0])
        return closedVertexListToTour(tour, graph)
    }

    protected func closedVertexListToTour(tour: ArrayList<V>, graph: Graph<V, E>): GraphPath<V, E> {
        if (tour[0] != tour[tour.size - 1]) {
            throw IllegalArgumentException("tour is not closed")
        }

        let edges = ArrayList<E>(tour.size - 1)
        var tourWeight = 0.0
        var u = tour[0]
        for (v in tour[1..tour.size]) {
            if (let Some(e) <- graph.getEdge(u, v)) {
                edges.append(e)
                tourWeight += graph.getEdgeWeight(e)
                u = v
            }
        }
        return GraphWalk<V, E>(graph, tour[0], tour[0], tour, edges, tourWeight)
    }

    protected func edgeSetToTour(_: Set<E>, _: Graph<V, E>): GraphPath<V, E> {
        // TODO
        throw Exception("Not implemented")
    }

    protected func getSingletonTour(graph: Graph<V, E>): GraphPath<V, E> {
        if (graph.vertexSet().size != 1) {
            throw IllegalArgumentException("Graph has more than one vertex")
        }
        let start = graph.vertexSet().iterator().next().getOrThrow()
        return GraphWalk<V, E>(graph, start, start, ArrayList<V>([start]), ArrayList<E>(), 0.0)
    }

    protected func checkGraph(graph: Graph<V, E>) {
        GraphTests.requireUndirected(graph);

        requireNotEmpty(graph);

        if (!GraphTests.isComplete(graph)) {
            throw IllegalArgumentException("Graph is not complete");
        }
    }

    protected func requireNotEmpty(graph: Graph<V, E>) {
        if (graph.vertexSet().isEmpty()) {
            throw IllegalArgumentException("Graph contains no vertices")
        }
    }
}
