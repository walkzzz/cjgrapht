package cjgrapht.generate

import cjgrapht.graph.*
import std.collection.*

public class SimpleWeightedGraphMatrixGenerator<V, E> <: GraphGenerator<V, E, V>
    where V <: Equatable<V> & ToString & Hashable, E <: Equatable<E> & ToString {
    protected var vertices: ArrayList<V>
    protected var weights: Array<Array<Float64>>

    public init(vertices: ArrayList<V>, weights: Array<Array<Float64>>) {
        this.vertices = vertices
        this.weights = weights
    }

    public func setVertices(vertices: ArrayList<V>): SimpleWeightedGraphMatrixGenerator<V, E> {
        this.vertices = vertices
        return this
    }

    public func setWeights(weights: Array<Array<Float64>>): SimpleWeightedGraphMatrixGenerator<V, E> {
        this.weights = weights
        return this
    }
    

    public override func generateGraph(target: Graph<V, E>, _: ?Map<String, V>) {
        if (vertices.size != weights.size) {
            throw Exception("weights.size != vertices.size")
        }

        for (vertex in vertices) {
            target.addVertex(vertex)
        }

        for (i in 0..vertices.size) {
            if (vertices.size != weights[i].size) {
                throw Exception("weights[i].size != vertices.size")
            }
            
            for (j in 0..vertices.size) {
                if (i != j) {
                    target.setEdgeWeight(target.addEdge(vertices[i], vertices[j]).getOrThrow(), weights[i][j])
                }
            }
        }
    }
}