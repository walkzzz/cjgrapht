package cjgrapht.alg.scoring

import cjgrapht.alg.interfaces.*
import cjgrapht.util.*
import cjgrapht.graph.*
import std.collection.*
import std.math.*

public class KatzCentrality<V, E> <: VertexScoringAlgorithm<V, Float64> where E <: Equatable<E> & Hashable & ToString,
    V <: Equatable<V> & Hashable & ToString {
    private static let MAX_ITERATIONS_DEFAULT: Int = 100
    private static let TOLERANCE_DEFAULT: Float64 = 0.0001
    private static let DAMPING_FACTOR_DEFAULT: Float64 = 0.01

    private static func exogenousFactorDefaultFunction<V>(): (V) -> Float64 {
        return { _ => Float64(1) }
    }

    protected let g: Graph<V, E>
    protected var scores: HashMap<V, Float64>

    public init(g: Graph<V, E>) {
        this(g, DAMPING_FACTOR_DEFAULT, exogenousFactorDefaultFunction(), MAX_ITERATIONS_DEFAULT, TOLERANCE_DEFAULT)
    }

    public init(g: Graph<V, E>, dampingFactor: Float64) {
        this(g, dampingFactor, exogenousFactorDefaultFunction(), MAX_ITERATIONS_DEFAULT, TOLERANCE_DEFAULT)
    }

    public init(g: Graph<V, E>, dampingFactor: Float64, maxIterations: Int) {
        this(g, dampingFactor, exogenousFactorDefaultFunction(), maxIterations, TOLERANCE_DEFAULT)
    }

    public init(g: Graph<V, E>, dampingFactor: Float64, maxIterations: Int, tolerance: Float64) {
        this(g, dampingFactor, exogenousFactorDefaultFunction(), maxIterations, tolerance)
    }

    public init(g: Graph<V, E>, dampingFactor: Float64, exogenousFactorFunction: (V) -> Float64) {
        this(g, dampingFactor, exogenousFactorFunction, MAX_ITERATIONS_DEFAULT, TOLERANCE_DEFAULT)
    }

    public init(g: Graph<V, E>, dampingFactor: Float64, exogenousFactorFunction: (V) -> Float64, maxIterations: Int) {
        this(g, dampingFactor, exogenousFactorFunction, maxIterations, TOLERANCE_DEFAULT)
    }

    public KatzCentrality(g: Graph<V, E>, dampingFactor: Float64, exogenousFactorFunction: (V) -> Float64, maxIterations: Int, tolerance: Float64) {
        this.g = g
        this.scores = HashMap<V, Float64>()

        validate(dampingFactor, maxIterations, tolerance)
        run(dampingFactor, exogenousFactorFunction, maxIterations, tolerance)
    }

    public override func getScores(): Map<V, Float64> {
        return UnmodifiableMap<V, Float64>.from(scores)
    }

    public override func getVertexScore(v: V): Float64 {
        if (!g.containsVertex(v)) {
            throw IllegalArgumentException("Cannot return score of unknown vertex")
        }
        return scores[v]
    }

    private func validate(dampingFactor: Float64, maxIterations: Int, tolerance: Float64): Unit {
        if (maxIterations <= 0) {
            throw IllegalArgumentException("Maximum iterations must be positive")
        }

        if (dampingFactor < 0.0) {
            throw IllegalArgumentException("Damping factor not valid")
        }

        if (tolerance <= 0.0) {
            throw IllegalArgumentException("Tolerance not valid, must be positive")
        }
    }

    private func run(dampingFactor: Float64, exofactorFunction: (V) -> Float64, maxIterations: Int, tolerance: Float64): Unit {
        var maxIterationsCopy: Int = maxIterations
        let initialMap: HashMap<V, Float64> = HashMap<V, Float64>()
        for (v in g.vertexSet()) {
            initialMap[v] = exofactorFunction(v)
        }
        this.scores = initialMap

        // next round of iteration
        var nextScores = HashMap<V, Float64>()
        var maxChange: Float64 = tolerance

        while (maxIterationsCopy > 0 && maxChange >= tolerance) {
            maxChange = 0.0
            for (v in g.vertexSet()) {
                var contribution: Float64 = 0.0

                for (e in g.incomingEdgesOf(v)) {
                    let w: V = Graphs.getOppositeVertex(g, e, v)
                    contribution += dampingFactor * scores[w] * g.getEdgeWeight(e)
                }

                let vOldValue: Float64 = scores[v]
                let vNewValue: Float64 = contribution + exofactorFunction(v)
                maxChange = max(maxChange, abs(vNewValue - vOldValue))
                nextScores[v] = vNewValue
            }

            // swap scores
            let tmp: HashMap<V, Float64> = scores
            scores = nextScores
            nextScores = tmp

            // progress
            maxIterationsCopy--
        }
    }
}