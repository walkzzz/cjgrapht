package cjgrapht.alg.tour

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import cjgrapht.util.*
import std.collection.*
import std.math.*
import std.random.*

public class TwoOptHeuristicTSP<V, E> <: HamiltonianCycleAlgorithmBase<V, E> & HamiltonianCycleImprovementAlgorithm<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    private let passes: Int64
    private let initializer: HamiltonianCycleAlgorithm<V, E>
    private let minCostImprovement: Float64

    private var graph: ?Graph<V, E> = None
    private var n: Int64 = 0
    private var dist: Array<Array<Float64>> = Array<Array<Float64>>()
    private var index: Map<V, Int64> = HashMap<V, Int64>()
    private var revIndex: ArrayList<V> = ArrayList<V>()

    public init() {
        this(1, Random())
    }

    public init(passes: Int64) {
        this(passes, Random())
    }

    public init(passes: Int64, seed: UInt64) {
        this(passes, Random(seed))
    }

    public init(passes: Int64, rng: Random) {
        this(passes, RandomTourTSP<V, E>(rng))
    }

    public init(passes: Int64, rng: Random, minCostImprovement: Float64) {
        this(passes, RandomTourTSP<V, E>(rng), minCostImprovement)
    }

    public init(initializer: HamiltonianCycleAlgorithm<V, E>) {
        this(1, initializer)
    }

    public init(passes: Int64, initializer: HamiltonianCycleAlgorithm<V, E>) {
        this(passes, initializer, 1e-8)
    }

    public init(passes: Int64, initializer: HamiltonianCycleAlgorithm<V, E>, minCostImprovement: Float64) {
        if (passes < 1) {
            throw IllegalArgumentException("passes must be at least one")
        }
        this.passes = passes
        this.initializer = initializer
        this.minCostImprovement = abs(minCostImprovement)
    }

    public override func getTour(graph: Graph<V, E>): ?GraphPath<V, E> {
        checkGraph(graph)
        if (graph.vertexSet().size == 1) {
            return getSingletonTour(graph)
        }

        // Initialize vertex index and distances
        initialize(graph);

        // Execute 2-opt for the specified number of passes and a new permutation in each pass
        var best: GraphPath<V, E> = tourToPath(improve(createInitialTour()));
        for (_ in 1..passes) {
            let other: GraphPath<V, E> = tourToPath(improve(createInitialTour()));
            if (other.getWeight() < best.getWeight()) {
                best = other
            }
        }

        return best
    }

    public override func improveTour(tour: GraphPath<V, E>): GraphPath<V, E> {
        initialize(tour.getGraph())
        return tourToPath(improve(pathToTour(tour)));
    }

    public func initialize(graph: Graph<V, E>): Unit {
        this.graph = graph
        this.n = graph.vertexSet().size
        this.dist = Array<Array<Float64>>(n){_ => unsafe { zeroValue<Array<Float64>>() }}
        for (i in 0..n) {
            dist[i] = Array<Float64>(n, {_ => 0.0})
        }
        let vertex2index = VertexToIntegerMapping<V>(graph.vertexSet())
        this.index = vertex2index.getVertexMap()
        this.revIndex = vertex2index.getIndexList()

        for (e in graph.edgeSet()) {
            let s: V = graph.getEdgeSource(e)
            let si: Int64 = index[s]
            let t: V = graph.getEdgeTarget(e)
            let ti: Int64 = index[t]

            let weight: Float64 = graph.getEdgeWeight(e)
            dist[si][ti] = weight
            dist[ti][si] = weight
        }
    }

    private func createInitialTour(): Array<Int64> {
        return pathToTour(initializer.getTour(graph.getOrThrow()).getOrThrow());
    }

    private func improve(tour: Array<Int64>): Array<Int64> {
        var minChange: Float64
        while (true) {
            minChange = -minCostImprovement
            var mini: Int64 = -1
            var minj: Int64 = -1
            for (i in 0..n - 2) {
                for (j in i + 2..n) {
                    let ci = tour[i]
                    let ci1 = tour[i + 1]
                    let cj = tour[j]
                    let cj1 = tour[j + 1]
                    let change = dist[ci][cj] + dist[ci1][cj1] - dist[ci][ci1] - dist[cj][cj1]
                    if (change < minChange) {
                        minChange = change
                        mini = i
                        minj = j
                    }
                }
            }
            if (mini != -1 && minj != -1) {
                reverse(tour, mini + 1, minj)
            } else {
                break
            }
        }
        return tour
    }

    private func tourToPath(tour: Array<Int64>): GraphPath<V, E> {
        let tourVertices = ArrayList<V>(n + 1)
        for (vi in tour) {
            let v: V = revIndex[vi]
            tourVertices.append(v)
        }
        return closedVertexListToTour(tourVertices, graph.getOrThrow())
    }

    private func pathToTour(path: GraphPath<V, E>): Array<Int64> {
        let visited = Array<Bool>(n, item: false)

        let vertexList: ArrayList<V> = path.getVertexList()
        if (vertexList.size != n + 1) {
            throw IllegalArgumentException("Not a valid tour")
        }

        let tour = Array<Int64>(n + 1, item: 0)
        for (i in 0..n) {
            let vi: Int64 = index[vertexList[i]]
            if (visited[vi]) {
                throw IllegalArgumentException("Not a valid tour")
            }
            visited[vi] = true
            tour[i] = vi
        }
        tour[n] = tour[0]
        return tour
    }

    private static func reverse(arr: Array<Int64>, from: Int64, to: Int64): Unit {
        var i: Int64 = from
        var j: Int64 = to
        while (i < j) {
            let tmp = arr[j]
            arr[j] = arr[i]
            arr[i] = tmp
            i++
            j--
        }
    }
}
