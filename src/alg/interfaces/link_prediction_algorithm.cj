package cjgrapht.alg.interfaces

import cjgrapht.graph.*
import std.collection.*

public interface LinkPredictionAlgorithm<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    func predict(queries: ArrayList<(V, V)>): ArrayList<(V, V, Float64)> {
        var result: ArrayList<(V, V, Float64)> = ArrayList<(V, V, Float64)>()

        for (query in queries) {
            var u = query[0]
            var v = query[1]
            var score = predict(u, v)
            result.append((u, v, score))
        }
        return result
    }
    func predict(u: V, v: V): Float64
}
