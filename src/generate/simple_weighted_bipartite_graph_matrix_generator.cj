package cjgrapht.generate

import cjgrapht.graph.*
import std.collection.*

public class SimpleWeightedBipartiteGraphMatrixGenerator<V, E> <: GraphGenerator<V, E, V>
    where V <: Equatable<V> & ToString & Hashable, E <: Equatable<E> & ToString {
    protected var first: Array<V>
    protected var second: Array<V>
    protected var weights: Array<Array<Float64>>

    public init(first: Array<V>, second: Array<V>, weights: Array<Array<Float64>>) {
        this.first = Array<V>(first)
        this.second = Array<V>(second)
        this.weights = weights
    }


    public func setFirst(first: Array<V>): SimpleWeightedBipartiteGraphMatrixGenerator<V, E> {
        this.first = Array<V>(first)
        return this
    }

    public func setSecond(second: Array<V>): SimpleWeightedBipartiteGraphMatrixGenerator<V, E> {
        this.second = Array<V>(second)
        return this
    }

    public func setWeights(weights: Array<Array<Float64>>): SimpleWeightedBipartiteGraphMatrixGenerator<V, E> {
        this.weights = weights
        return this
    }

    public override func generateGraph(target: Graph<V, E>, _: ?Map<String, V>) {
        if (second.size != weights.size) {
            throw Exception("weights.size != second.size")
        }
        
        for (vertex in first) {
            target.addVertex(vertex)
        }
        for (vertex in second) {
            target.addVertex(vertex)
        }

        for (i in 0..first.size) {
            if (first.size != weights[i].size) {
                throw Exception("weights[i].size != first.size")
            }
            for (j in 0..second.size) {
                target.setEdgeWeight(target.addEdge(first[i], second[j]).getOrThrow(), weights[i][j])
            }
        }
    }
}