package cjgrapht.alg.interfaces

import cjgrapht.alg.cycle.*
import cjgrapht.graph.*
import cjgrapht.util.*
import std.collection.*

public interface CycleBasisAlgorithm<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    func getCycleBasis(): CycleBasis<V, E>
}

sealed interface CycleBasis<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    func getCycles(): Set<HashArrayList<E>>

    func getLength(): Int64

    func getWeight(): Float64

    func getCyclesAsGraphPaths(): Set<EquatableGraphPath<V, E>>
}

public class CycleBasisImpl<V, E> <: CycleBasis<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & Hashable & ToString {
    private let graph: Graph<V, E>
    private let cycles: Set<HashArrayList<E>>
    private let graphPaths: Set<EquatableGraphPath<V, E>> = HashSet<EquatableGraphPath<V, E>>()
    private let length: Int64
    private let weight: Float64

    public init(graph: Graph<V, E>) {
        this(graph, HashSet<HashArrayList<E>>(), 0, 0.0)
    }

    public CycleBasisImpl(graph: Graph<V, E>, cycles: Set<HashArrayList<E>>, length: Int64, weight: Float64) {
        this.graph = graph
        this.cycles = UnmodifiableSet<HashArrayList<E>>.from(cycles)
        this.length = length
        this.weight = weight
    }

    public func getCycles(): Set<HashArrayList<E>> {
        return cycles
    }

    public func getLength(): Int64 {
        return length
    }

    public func getWeight(): Float64 {
        return weight
    }

    public func getCyclesAsGraphPaths(): Set<EquatableGraphPath<V, E>> {
        // lazily construct
        if (graphPaths.isEmpty()) {
            for (cycle in cycles) {
                graphPaths.put(EquatableGraphPath(Cycles.simpleCycleToGraphPath(graph, cycle.arr)))
            }
        }
        return UnmodifiableSet<EquatableGraphPath<V, E>>.from(graphPaths)
    }
}
