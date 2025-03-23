package cjgrapht.alg.shortestpath

import std.math.*
import cjgrapht.alg.interfaces.*
import cjgrapht.util.*
import cjgrapht.graph.*
import std.collection.*

public class BellmanFordShortestPath<V, E> <: BaseShortestPathAlgorithm<V, E> where V <: Equatable<V> & ToString & Hashable,
    E <: Equatable<E> & ToString & Hashable {
    protected let comparator: ToleranceDoubleComparator
    protected let maxHops: Int64

    public init(graph: Graph<V, E>) {
        this(graph, ToleranceDoubleComparator.DEFAULT_EPSILON)
    }

    public init(graph: Graph<V, E>, epsilon: Float64) {
        this(graph, epsilon, Int64.Max)
    }

    public BellmanFordShortestPath(graph: Graph<V, E>, epsilon: Float64, maxHops: Int64) {
        super(graph)
        this.comparator = ToleranceDoubleComparator(epsilon)
        if (maxHops < 1) {
            throw IllegalArgumentException("Number of hops must be positive")
        }
        this.maxHops = maxHops
    }

    public func getPath(source: V, sink: V): ?GraphPath<V, E> {
        if (!graph.containsVertex(sink)) {
            throw IllegalArgumentException(GRAPH_MUST_CONTAIN_THE_SINK_VERTEX);
        }
        return getPaths(source).getPath(sink)
    }

    public func getComparator(): ToleranceDoubleComparator {
        return comparator
    }

    public func getPaths(source: V): SingleSourcePaths<V, E> {
        if (!graph.containsVertex(source)) {
            throw IllegalArgumentException(GRAPH_MUST_CONTAIN_THE_SOURCE_VERTEX);
        }

        //Initialize distance and predecessor.
        var n = graph.vertexSet().size
        var distance = HashMap<V, Float64>()
        var pred = HashMap<V, E>()
        for (v in graph.vertexSet()) {
            distance.put(v, Float64.Inf)
        }
        distance.put(source, 0.0)

        /* Maintain two sets of vertices whose edges need relaxation. The first set is the current
            set of vertices while the second is the set for the subsequent iteration.*/
        var updated: ArrayList<HashSet<V>> = ArrayList<HashSet<V>>(2, {_ => HashSet<V>()})
        updated[0] = HashSet<V>()
        updated[1] = HashSet<V>()
        var curUpdated = 0
        updated[curUpdated].put(source)

        //Relax edges
        var i = 0
        while (i < min(n - 1, maxHops)) {
            i++
            var curVertexSet = updated[curUpdated]
            var nextVertexSet = updated[(curUpdated + 1) % 2]

            for (v in curVertexSet) {
                for (e in graph.outgoingEdgesOf(v)) {
                    var u: V = Graphs.getOppositeVertex(graph, e, v)
                    var newDist: Float64 = distance.get(v).getOrThrow() + graph.getEdgeWeight(e)
                    if (comparator.compare(newDist, distance.get(u).getOrThrow()) < 0) {
                        distance.put(u, newDist)
                        pred.put(u, e)
                        nextVertexSet.put(u)
                    }
                }
            }

            // swap next with current
            curVertexSet.clear()
            curUpdated = (curUpdated + 1) % 2

            // stop if no relaxation
            if (nextVertexSet.isEmpty()) {
                break
            }
        }

        //Check for negative cycles. The user can disable this by providing a maxHops parameter
        // smaller than the number of vertices.
        if (maxHops >= n) {
            for (v in updated[curUpdated]) {
                for (e in graph.outgoingEdgesOf(v)) {
                    var u = Graphs.getOppositeVertex(graph, e, v)
                    var newDist: Float64 = distance.get(v).getOrThrow() + graph.getEdgeWeight(e)
                    if (comparator.compare(newDist, distance.get(u).getOrThrow()) < 0) {
                        // record update for negative cycle computation
                        pred.put(u, e)
                        throw NegativeCycleDetectedException("Graph contains a negative-weight cycle",
                            computeNegativeCycle(e, pred).getOrThrow())
                    }
                }
            }
        }
        var distanceAndPredecessorMap: Map<V, (Float64, ?E)> = HashMap<V, (Float64, ?E)>()
        for (v in graph.vertexSet()) {
            distanceAndPredecessorMap.put(v, (distance.get(v).getOrThrow(), pred.get(v)))
        }
        return TreeSingleSourcePathsImpl<V, E>(graph, source, distanceAndPredecessorMap)
    }

    /* Find a path between two vertices.
     *
     * @param graph the graph to be searched
     * @param source the vertex at which the path should start
     * @param sink the vertex at which the path should end
     *
     * @param <V> the graph vertex type
     * @param <E> the graph edge type
     *
     * @return a shortest path, or null if no path exists*/
    public static func findPathBetween(graph: Graph<V, E>, source: V, sink: V) {
        return BellmanFordShortestPath(graph).getPath(source, sink);
    }

    /**
     * Computes a negative weight cycle assuming that the algorithm has already determined that it
     * exists.
     *
     * @param edge an edge which we know that belongs to the negative weight cycle
     * @param pred the predecessor array
     *
     * @return the negative weight cycle
     */
    public func computeNegativeCycle(edge: E, pred: Map<V, E>): ?GraphPath<V, E> {
        // find a vertex of the cycle
        var visited: Set<V> = HashSet<V>()
        var start = graph.getEdgeTarget(edge)
        visited.put(start)
        var cur = Graphs.getOppositeVertex(graph, edge, start)

        while (!visited.contains(cur)) {
            visited.put(cur)
            let e = pred.get(cur).getOrThrow()
            cur = Graphs.getOppositeVertex(graph, e, cur)
        }

        // now build the actual cycle
        let cycle = ArrayList<E>()
        var weight = 0.0
        start = cur
        do {
            var e = pred.get(cur).getOrThrow()
            cycle.append(e)
            weight += graph.getEdgeWeight(e)
            cur = Graphs.getOppositeVertex(graph, e, cur)
        } while (cur != start)
        cycle.reverse()

        return GraphWalk<V, E>(graph, start, start, cycle, weight)
    }
}
