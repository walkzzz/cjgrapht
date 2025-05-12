package cjgrapht.alg.interfaces

import cjgrapht.graph.*

public interface HamiltonianCycleImprovementAlgorithm<V, E> where E<: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    
    func improveTour(tour: GraphPath<V, E>): GraphPath<V, E>
}