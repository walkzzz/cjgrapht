package cjgrapht.alg.color

import bandaid.collection.array_list.*
import cjgrapht.graph.*
import std.collection.*
import std.random.*

public class RandomGreedyColoring<V, E> <: GreedyColoring<V, E> where V <: Equatable<V> & ToString & Hashable,
    E <: Equatable<E> & ToString & Hashable {
    private let rng: Random

    public init(graph: Graph<V, E>) {
        this(graph, Random())
    }

    public RandomGreedyColoring(graph: Graph<V, E>, rng: Random) {
        super(graph)
        this.rng = rng
    }

    public override func getVertexOrdering(): Iterable<V> {
        let order: ArrayList<V> = ArrayList<V>(graph.vertexSet())
        shuffle<V>(order, rng)
        return order.iterator()
    }
}
