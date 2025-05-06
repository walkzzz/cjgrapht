package cjgrapht.alg.interfaces

import cjgrapht.graph.*

public interface HamiltonianCycleAlgorithm<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    func getTour(graph: Graph<V, E>): ?GraphPath<V, E>
}
