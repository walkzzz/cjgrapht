package cjgrapht.alg.scoring

import cjgrapht.graph.*
import cjgrapht.util.*
import cjgrapht.alg.interfaces.VertexScoringAlgorithm
import std.collection.*
import std.math.*

public class EigenverctorCentrality<V, E> <: VertexScoringAlgorithm<V, Float64> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    public static const MAX_ITERATIONS_DEFAULT: Int = 100
    public static const TOLERANCE_DEFAULT: Float64 = 0.0001

    private let g: Graph<V, E>
    private var scores: Map<V, Float64>

    public init(g: Graph<V, E>) {
        this(g, MAX_ITERATIONS_DEFAULT, TOLERANCE_DEFAULT)
    }

    public init(g: Graph<V, E>, maxIterations: Int) {
        this(g, maxIterations, TOLERANCE_DEFAULT)
    }

    public EigenverctorCentrality(g: Graph<V, E>, maxIterations: Int, tolerance: Float64) {
        this.g = g
        this.scores = HashMap<V, Float64>()

        validate(maxIterations, tolerance)
        run(maxIterations, tolerance)
    }

    public func getScores(): Map<V, Float64> {
        return UnmodifiableMap<V, Float64>.from(scores)
    }

    public func getVertexScore(v: V): Float64 {
        if (!g.containsVertex(v)) {
            throw IllegalArgumentException("Cannot return score of unknown vertex")
        }
        return scores[v]
    }

    public func validate(maxIterations: Int, tolerance: Float64): Unit {
        if (maxIterations <= 0) {
            throw IllegalArgumentException("Maximum iterations must be positive");
        }

        if (tolerance <= 0.0) {
            throw IllegalArgumentException("Tolerance not valid, must be positive");
        }
    }

    public func run(maxIterations: Int, tolerance: Float64): Unit {
        let totalVertices: Int = g.vertexSet().size
        let iterables: GraphIterables<V, E> = g.iterables()
        var maxIteration: Int = maxIterations

        let initScore: Float64 = sqrt(1.0f64 / Float64(totalVertices))
        for (v in iterables.vertices()) {
            scores.put(v, initScore)
        }

        // run the power method
        var nextScoers: Map<V, Float64> = HashMap<V, Float64>()
        var Norm12: Float64 = tolerance

        while (maxIteration > 0 && Norm12 >= tolerance) {
            // compute next iteration scores
            var sumOfSquares: Float64 = 0.0f64
            for (v in iterables.vertices()) {
                var vNewValue = 0.0f64

                for (e in iterables.incomingEdgesOf(v)) {
                    let w: V = Graphs.getOppositeVertex(g, e, v)
                    vNewValue += scores[w]* g.getEdgeWeight(e)
                }

                sumOfSquares += vNewValue * vNewValue
                nextScoers.put(v, vNewValue)
            }

            let NormFactor12: Float64 = 1.0 / sqrt(sumOfSquares)

            var sumOfDiffs2: Float64 = 0.0
            // Normalize and evaluate norm
            for (v in iterables.vertices()) {
                let score: Float64 = nextScoers[v] * NormFactor12
                nextScoers.put(v, score)
                let d: Float64 = scores[v] - score
                sumOfDiffs2 += d * d
            }

            let tmp: Map<V, Float64> = scores
            scores = nextScoers
            nextScoers = tmp

            Norm12 = sqrt(sumOfDiffs2)
            maxIteration -= 1
        }
    }
}
