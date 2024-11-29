package cjgrapht.graph

import std.collection.*
import cjgrapht.*
import cjgrapht.util.*

public class asWeightedGraph<V, E> <: GraphDelegator<V, E> & Graph<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    //map?
    private var weightFunction: ?(e: E) -> Float64
    private let weights: ?Map<E, Float64>
    private let writeWeightsThrough: Bool
    private let cacheWeights: Bool

    public asWeightedGraph(graph: Graph<V, E>, weights: ?Map<E, Float64>, writeWeightsThrough: Bool) {
        super(graph)
        this.weights = Some(weights).getOrThrow()
        
        this.weightFunction = None
        this.cacheWeights = false
        this.writeWeightsThrough = writeWeightsThrough

        if (this.writeWeightsThrough) {
            //GraphTests.requireDirected(g);
            if (!graph.getType().isWeighted()) {
                throw IllegalArgumentException("GRAPH_MUST_BE_WEIGHTED");
            }
        }
    }

    public init(graph: Graph<V, E>, weights: ?Map<E, Float64>) {
        this(graph, weights, graph.getType().isWeighted())
    }

    public init(graph: Graph<V, E>, weightFunction: (e: E) -> Float64, cacheWeights: Bool, writeWeightsThrough: Bool) {
        super(graph)

        this.weightFunction = weightFunction
        this.cacheWeights = cacheWeights
        this.writeWeightsThrough = writeWeightsThrough
        this.weights = HashMap<E, Float64>()

        if (this.writeWeightsThrough) {
            //GraphTests.requireDirected(g);
            if (!graph.getType().isWeighted()) {
                throw IllegalArgumentException("GRAPH_MUST_BE_WEIGHTED");
            }
        }
    }

    public func getEdgeWeight(e: E): Float64 {
        var weight: Float64 = -1.00
        if (weightFunction.isSome()) {
            if (cacheWeights) {
                //TODO
                throw Exception("not implemented111")
            // weight = weights.getOrThrow().computeIfAbsent(e,weightFunction)

            } else {
                weight = weightFunction.getOrThrow()(e)
            }
        } else {
            if (weights.isSome()) {
                weight = weights.getOrThrow().get(e).getOrThrow()
            }
        }
        if (weight == -1.00) {
            weight = super.getEdgeWeight(e)
        }
        return weight
    }

    public func getType(): GraphType {
        return super.getType().asWeighted()
    }

    public func setEdgeWeight(e: E, weight: Float64) {
        //  assert e != null;

        if (weightFunction.isSome() && !cacheWeights) {
            throw UnsupportedException(
                "Cannot set an edge weight when a weight function is used and caching is disabled")
        }
        this.weights.getOrThrow().put(e, weight)

        if (this.writeWeightsThrough) {
            this.getDelegate().setEdgeWeight(e, weight)
        }
    }
}
