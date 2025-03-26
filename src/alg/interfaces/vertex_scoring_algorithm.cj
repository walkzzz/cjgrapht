package cjgrapht.alg.interfaces

import std.collection.*

public interface VertexScoringAlgorithm<V, D> where D <: Equatable<D> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    func getScores(): Map<V, D>

    func getVertexScore(v: V): D
}
