package cjgrapht.alg.interfaces

import cjgrapht.graph.*

public interface ShortestPathAlgorithm<V, E> where E <: Equatable<E> & ToString, V <: Equatable<V> & ToString & Hashable {
    func getPath(source: V, sink: V): ?GraphPath<V, E>

    func getPathWeight(source: V, sink: V): Float64

    func getPaths(source: V): SingleSourcePaths<V, E>
}

public interface SingleSourcePaths<V, E> where E <: Equatable<E> & ToString, V <: Equatable<V> & ToString & Hashable {
    func getGraph(): Graph<V, E>

    func getSourceVertex(): V

    func getWeight(sink: V): Float64

    func getPath(sink: V): ?GraphPath<V, E>
}
