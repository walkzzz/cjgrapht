package cjgrapht.alg.matching

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import cjgrapht.util.*
import std.collection.*

public class PathGrowingWeightedMatching<V, E> <: MatchingAlgorithm<V, E> where E <: Equatable<E> & Hashable & ToString,
    V <: Equatable<V> & Hashable & ToString {
    public static const DEFAULT_USE_HEURISTICS: Bool = true
    private let graph: Graph<V, E>
    private let comparator: ToleranceDoubleComparator
    private let useHeuristics: Bool

    public init(graph: Graph<V, E>) {
        this(graph, DEFAULT_USE_HEURISTICS, DEFAULT_EPSILON)
    }

    public init(graph: Graph<V, E>, useHeuristics: Bool) {
        this(graph, useHeuristics, DEFAULT_EPSILON)
    }

    public PathGrowingWeightedMatching(graph: Graph<V, E>, useHeuristics: Bool, epsilon: Float64) {
        this.graph = graph
        this.comparator = ToleranceDoubleComparator(epsilon)
        this.useHeuristics = useHeuristics
    }

    public func getComparator(): ToleranceDoubleComparator {
        return comparator
    }

    public func getMatching(): Matching<V, E> {
        if (useHeuristics) {
            return runWithHeuristics()
        } else {
            return run()
        }
    }

    private func initVisibleVertices(): Set<V> {
        let visibleVertex = HashSet<V>()
        for (e in graph.edgeSet()) {
            let s = graph.getEdgeSource(e)
            let t = graph.getEdgeTarget(e)
            if (!(s == t)) {
                visibleVertex.put(s)
                visibleVertex.put(t)
            }
        }
        return visibleVertex
    }

    private func run(): Matching<V, E> {
        // lookup all relevant vertices
        let visibleVertex = initVisibleVertices()

        // run algorithm
        let m1 = HashSet<E>()
        let m2 = HashSet<E>()
        var m1Weight: Float64 = 0.0
        var m2Weight: Float64 = 0.0
        var i: Int64 = 1
        while (!(visibleVertex.isEmpty())) {
            // find vertex arbitrarily
            var x = visibleVertex.iterator().next()

            // grow path from x
            while (x.isSome()) {
                // first heaviest edge incident to vertex x (among visible neighbors)
                var xUnWarp = x.getOrThrow()
                var maxWeight: Float64 = 0.0
                var maxWeightEdge: ?E = None
                var maxWeightEdgeNeighbor: ?V = None
                for (e in graph.edgesOf(xUnWarp)) {
                    let other: V = Graphs.getOppositeVertex(graph, e, xUnWarp)
                    if (visibleVertex.contains(other) && !(other == xUnWarp)) {
                        let curWeight: Float64 = graph.getEdgeWeight(e)
                        if (comparator.compare(curWeight, maxWeight) > 0 && (maxWeightEdge.isNone()) || (comparator
                            .compare(curWeight, maxWeight) > 0)) {
                            maxWeight = curWeight
                            maxWeightEdge = e
                            maxWeightEdgeNeighbor = other
                        }
                    }
                }

                // add it to either m1 or m2, alternating between them
                if (let Some(maxWeightEdgeUnWarp) <- maxWeightEdge) {
                    match (i) {
                        case 1 =>
                            m1.put(maxWeightEdgeUnWarp)
                            m1Weight += maxWeight
                        case 2 =>
                            m2.put(maxWeightEdgeUnWarp)
                            m2Weight += maxWeight
                        case _ => throw Exception("Failed to figure out matching, seems to be a bug")
                    }
                    i = 3 - i
                }

                // remove x and incident edges
                visibleVertex.remove(xUnWarp)

                // go to next vertex
                x = maxWeightEdgeNeighbor
            }
        }

        // return best matching
        if (comparator.compare(m1Weight, m2Weight) > 0) {
            return MatchingImpl<V, E>(graph, m1, m1Weight)
        } else {
            return MatchingImpl<V, E>(graph, m2, m2Weight)
        }
    }

    // the algorithm (improved with additional heuristics)
    private func runWithHeuristics(): Matching<V, E> {
        let visibleVertex = initVisibleVertices()

        let pathSolver = DynamicProgrammingPathSolver(comparator)

        let matching = HashSet<E>()
        var matchingWeight: Float64 = 0.0
        let matchedVertices = HashSet<V>()

        while (!(visibleVertex.isEmpty())) {
            // find vertex arbitrarily
            var x = visibleVertex.iterator().next()

            // grow path from x
            let path = LinkedList<E>()
            while (x.isSome()) {
                // first heaviest edge incident to vertex x (among visible neighbors)
                var xUnWarp = x.getOrThrow()
                var maxWeight: Float64 = 0.0
                var maxWeightEdge: ?E = None
                var maxWeightEdgeNeighbor: ?V = None
                for (e in graph.edgesOf(xUnWarp)) {
                    let other: V = Graphs.getOppositeVertex(graph, e, xUnWarp)
                    if (visibleVertex.contains(other) && !(other == xUnWarp)) {
                        let curWeight: Float64 = graph.getEdgeWeight(e)
                        if (comparator.compare(curWeight, maxWeight) > 0 && (maxWeightEdge.isNone()) || (comparator
                            .compare(curWeight, maxWeight) > 0)) {
                            maxWeight = curWeight
                            maxWeightEdge = e
                            maxWeightEdgeNeighbor = other
                        }
                    }
                }

                // add edge to path and remove x
                if (let Some(maxWeightEdgeUnWarp) <- maxWeightEdge) {
                    path.append(maxWeightEdgeUnWarp)
                }
                visibleVertex.remove(xUnWarp)

                // go to next vertex
                x = maxWeightEdgeNeighbor
            }

            // find maximum weight matching of path using dynamic programming
            let maxWeightPath: (Float64, HashSet<E>) = pathSolver.getMaximumWeightMatching(graph, path)

            // add it to result while keeping track of matched vertices
            matchingWeight += maxWeightPath[0]
            for (e in maxWeightPath[1]) {
                let s = graph.getEdgeSource(e)
                let t = graph.getEdgeTarget(e)
                if (!matchedVertices.put(s)) {
                    throw Exception("Set is not a valid matching, please submit a bug report");
                }
                if (!matchedVertices.put(t)) {
                    throw Exception("Set is not a valid matching, please submit a bug report");
                }
                matching.put(e)
            }
        }

        // extend matching to maximal cardinality (out of edges with positive weight)
        for (e in graph.edgeSet()) {
            let edgeWeight = graph.getEdgeWeight(e)
            if (comparator.compare(edgeWeight, 0.0) <= 0) {
                // ignore zero or negative weight
                continue
            }
            let s = graph.getEdgeSource(e)
            if (matchedVertices.contains(s)) {
                // matched vertex, ignore
                continue
            }
            let t = graph.getEdgeTarget(e)
            if (matchedVertices.contains(t)) {
                // matched vertex, ignore
                continue
            }
            // add edge to matching
            matching.put(e)
            matchedVertices.put(s)
            matchedVertices.put(t)
            matchingWeight += edgeWeight
        }

        // return extended matching
        return MatchingImpl<V, E>(graph, matching, matchingWeight)
    }
}
