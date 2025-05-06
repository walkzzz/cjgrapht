package cjgrapht.alg.tour

import bandaid.collection.array_list.*
import cjgrapht.graph.*
import std.collection.*
import std.random.*

public class RandomTourTSP<V, E> <: HamiltonianCycleAlgorithmBase<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    private let rng: Random

    public init() {
        this(Random())
    }

    public RandomTourTSP(rng: Random) {
        this.rng = rng
    }

    public func getTour(graph: Graph<V, E>): ?GraphPath<V, E> {
        checkGraph(graph)
        let vertices: ArrayList<V> = ArrayList<V>(graph.vertexSet())
        if (vertices.size == 1) {
            return getSingletonTour(graph)
        }
        shuffle(vertices, rng)
        return vertexListToTour(vertices, graph)
    }
}
