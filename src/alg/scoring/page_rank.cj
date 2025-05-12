package cjgrapht.alg.scoring

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import cjgrapht.util.*
import std.collection.*
import std.math.*

public open class PageRank<V, E> <: VertexScoringAlgorithm<V, Float64> where E <: Equatable<E> & Hashable & ToString,
    V <: Equatable<V> & Hashable & ToString {
    public static let MAX_ITERATIONS_DEFAULT: Int64 = 100
    public static let TOLERANCE_DEFAULT: Float64 = 0.0001
    public static let DAMPING_FACTOR_DEFAULT: Float64 = 0.85
    protected let graph: Graph<V, E>
    protected let dampingFactor: Float64
    protected let maxIterations: Int64
    protected let tolerance: Float64
    private var scores: ?Map<V, Float64>

    public init(graph: Graph<V, E>) {
        this(graph, DAMPING_FACTOR_DEFAULT, MAX_ITERATIONS_DEFAULT, TOLERANCE_DEFAULT)
    }

    public init(graph: Graph<V, E>, dampingFactor: Float64) {
        this(graph, dampingFactor, MAX_ITERATIONS_DEFAULT, TOLERANCE_DEFAULT)
    }

    public init(graph: Graph<V, E>, dampingFactor: Float64, maxIterations: Int64) {
        this(graph, dampingFactor, maxIterations, TOLERANCE_DEFAULT)
    }

    public init(graph: Graph<V, E>, dampingFactor: Float64, maxIterations: Int64, tolerance: Float64) {
        this.graph = graph
        this.scores = None

        if (maxIterations <= 0) {
            throw IllegalArgumentException("Maximum iterations must be positive")
        }
        this.maxIterations = maxIterations

        if (dampingFactor < 0.0 || dampingFactor > 1.0) {
            throw IllegalArgumentException("Damping factor not valid")
        }
        this.dampingFactor = dampingFactor

        if (tolerance <= 0.0) {
            throw IllegalArgumentException("Tolerance not valid, must be positive")
        }
        this.tolerance = tolerance
    }

    public func getScores(): Map<V, Float64> {
        if (scores.isNone()) {
            scores = UnmodifiableMap<V, Float64>.from(Algorithm(this).getScore())
        }
        return scores.getOrThrow()
    }

    public func getVertexScore(v: V): Float64 {
        if (!graph.containsVertex(v)) {
            throw IllegalArgumentException("Cannot return score of unknown vertex")
        }
        return getScores()[v]
    }
}

private class Algorithm<V, E> where E <: Equatable<E> & Hashable & ToString, V <: Equatable<V> & Hashable & ToString {
    private let totalVertices: Int64
    private let isWeighted: Bool
    private let vertexIndexMap: Map<V, Int64>
    private let vertexMap: ArrayList<V>
    private var weightSum: ?ArrayList<Float64>
    private var curScore: ArrayList<Float64>
    private var nextScore: ArrayList<Float64>
    private let outDegree: ArrayList<Int64>
    private let adjList: ArrayList<ArrayList<Int64>>
    private var weightsList: ?ArrayList<ArrayList<Float64>>
    private let pageRank: PageRank<V, E>
    private let graph: Graph<V, E>
    private let dampingFactor: Float64
    private let maxIterations: Int64
    private let tolerance: Float64

    public init(pageRank: PageRank<V, E>) {
        this.pageRank = pageRank
        this.graph = pageRank.graph
        this.tolerance = pageRank.tolerance
        this.maxIterations = pageRank.maxIterations
        this.dampingFactor = pageRank.dampingFactor
        this.totalVertices = graph.vertexSet().size
        this.isWeighted = graph.getType().isWeighted()

        /*
         * Initialize score, map vertices to [0,n) and pre-compute degrees and adjacency lists
         */
        this.curScore = ArrayList<Float64>(totalVertices, {_ => 0.0})
        this.nextScore = ArrayList<Float64>(totalVertices, {_ => 0.0})
        this.vertexIndexMap = HashMap<V, Int64>()
        this.vertexMap = ArrayList<V>(totalVertices)
        this.outDegree = ArrayList<Int64>(totalVertices)
        this.adjList = ArrayList<ArrayList<Int64>>(totalVertices)
        this.weightSum = None
        this.weightsList = None

        let initScore: Float64 = 1.0 / Float64(totalVertices)
        var i: Int64 = 0
        for (v in graph.vertexSet()) {
            vertexIndexMap[v] = i
            vertexMap.append(v)
            outDegree.append(graph.outDegreeOf(v))
            curScore[i] = initScore
            i++
        }

        if (isWeighted) {
            this.weightSum = ArrayList<Float64>(totalVertices, {_ => 0.0})
            this.weightsList = ArrayList<ArrayList<Float64>>(totalVertices)

            for (i in 0..totalVertices) {
                let v: V = vertexMap[i]
                let inNeighbors: ArrayList<Int64> = ArrayList<Int64>(graph.inDegreeOf(v), {_ => 0})
                let edgeWeights: ArrayList<Float64> = ArrayList<Float64>(graph.inDegreeOf(v), {_ => 0.0})

                var j: Int64 = 0
                for (e in graph.incomingEdgesOf(v)) {
                    let w: V = Graphs.getOppositeVertex(graph, e, v)
                    let mappedVertexId: Int64 = vertexIndexMap[w]
                    inNeighbors[j] = mappedVertexId
                    let edgeWeight: Float64 = graph.getEdgeWeight(e)
                    edgeWeights[j] += edgeWeight
                    weightSum.getOrThrow()[mappedVertexId] += edgeWeight
                    j++
                }
                weightsList.getOrThrow().append(edgeWeights)
                adjList.append(inNeighbors)
            }
        } else {
            for (i in 0..totalVertices) {
                let v: V = vertexMap[i]
                let inNeighbors: ArrayList<Int64> = ArrayList<Int64>(graph.inDegreeOf(v), {_ => 0})

                var j: Int64 = 0
                for (e in graph.incomingEdgesOf(v)) {
                    let w: V = Graphs.getOppositeVertex(graph, e, v)
                    inNeighbors[j] = vertexIndexMap[w]
                    j++
                }
                adjList.append(inNeighbors)
            }
        }
    }

    public func getScore(): Map<V, Float64> {
        // compute
        if (isWeighted) {
            runWeighted()
        } else {
            run()
        }

        // make results user friendly
        let scores: Map<V, Float64> = HashMap<V, Float64>()
        for (i in 0..totalVertices) {
            let v: V = vertexMap[i]
            scores[v] = curScore[i]
        }
        return scores
    }

    private func run() {
        var maxChange: Float64 = tolerance
        var iterations: Int64 = maxIterations

        while (iterations > 0 && maxChange >= tolerance) {
            let r: Float64 = teleProp()

            maxChange = 0.0
            for (i in 0..totalVertices) {
                var contribution: Float64 = 0.0
                for (w in adjList[i]) {
                    contribution += dampingFactor * curScore[w] / Float64(outDegree[w])
                }
                let vOldValue: Float64 = curScore[i]
                let vNewValue: Float64 = r + contribution
                maxChange = max(maxChange, abs(vNewValue - vOldValue))
                nextScore[i] = vNewValue
            }

            // progress
            swapScores()
            iterations--
        }
    }

    private func runWeighted() {
        var maxChange: Float64 = tolerance
        var iterations: Int64 = maxIterations

        while (iterations > 0 && maxChange >= tolerance) {
            let r: Float64 = teleProp()

            maxChange = 0.0
            for (i in 0..totalVertices) {
                var contribution: Float64 = 0.0
                let neighbors: ArrayList<Int64> = adjList[i]
                let weights: ArrayList<Float64> = weightsList.getOrThrow()[i]
                for (j in 0..neighbors.size) {
                    let w: Int64 = neighbors[j]
                    contribution += dampingFactor * curScore[w] * weights[j] / weightSum.getOrThrow()[w]
                }
                let vOldValue: Float64 = curScore[i]
                let vNewValue: Float64 = r + contribution
                maxChange = max(maxChange, abs(vNewValue - vOldValue))
                nextScore[i] = vNewValue
            }

            // progress
            swapScores()
            iterations--
        }
    }

    private func teleProp(): Float64 {
        var r: Float64 = 0.0
        for (i in 0..totalVertices) {
            if (outDegree[i] > 0) {
                r += (1.0 - dampingFactor) * curScore[i]
            } else {
                r += curScore[i]
            }
        }
        r /= Float64(totalVertices)
        return r
    }

    private func swapScores() {
        let tmp: ArrayList<Float64> = curScore
        curScore = nextScore
        nextScore = tmp
    }
}
