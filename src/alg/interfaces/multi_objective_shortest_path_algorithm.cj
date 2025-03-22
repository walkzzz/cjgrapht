package cjgrapht.alg.interfaces

import cjgrapht.graph.*
import std.collection.*

public interface MultiObjectiveShortestPathAlgorithm<V, E> where V <: Equatable<V> & Hashable & ToString,
    E <: Equatable<E> & ToString & Hashable {
    func getPaths(source: V, sink: V): ArrayList<GraphPath<V, E>>
    
    func getPaths(source: V): MultiObjectiveSingleSourcePaths<V, E>
}

public interface MultiObjectiveSingleSourcePaths<V, E> where V <: Equatable<V> & Hashable & ToString,
    E <: Equatable<E> & ToString & Hashable {
    func getGraph(): Graph<V, E>

    func getSourceVertex(): V

    func getPaths(sink: V): ArrayList<GraphPath<V, E>>

}