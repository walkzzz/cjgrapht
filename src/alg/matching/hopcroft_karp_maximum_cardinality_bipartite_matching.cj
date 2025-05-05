package cjgrapht.alg.matching

import cjgrapht.alg.interfaces.*
import cjgrapht.util.*
import cjgrapht.graph.*
import std.collection.*
import std.math.*

public class HopcroftKarpMaximumCardinalityBipartiteMatching<V, E> <: MatchingAlgorithm<V, E> where E <: Equatable<E> & Hashable & ToString,
    V <: Equatable<V> & Hashable & ToString {
    private let graph: Graph<V, E>
    private let partition1: Set<V>
    private let partition2: Set<V>

    /* Ordered list of vertices */
    private let vertices = ArrayList<V>()
    /* Mapping of a vertex to their unique position in the ordered list of vertices */
    private let vertexIndexMap = HashMap<V, Int64>()

    /* Number of matched vertices i partition 1. */
    private var matchedVertices = 0

    /* Dummy vertex. All vertices are initially matched against this dummy vertex */
    private static const DUMMY = 0
    /* Infinity */
    private let INF = Int64.Max

    /* Array keeping track of the matching. */
    private let matching: Array<Int64>
    /* Distance array. Used to compute shoretest augmenting paths */
    private let dist: Array<Int64>

    /* queue used for breadth first search */
    private let queue: FixedSizeIntegerQueue

    public HopcroftKarpMaximumCardinalityBipartiteMatching(graph: Graph<V, E>, partition1: Set<V>, partition2: Set<V>) {
        this.graph = GraphTests.requireUndirected(graph)

        // Ensure that partition1 is smaller or equal in size compared to partition 2
        if (partition1.size <= partition2.size) {
            this.partition1 = partition1
            this.partition2 = partition2
        } else { // else, swap
            this.partition1 = partition2
            this.partition2 = partition1
        }

        vertices.append(unsafe { zeroValue<V>() })
        vertices.appendAll(partition1)
        vertices.appendAll(partition2)
        this.dist = Array<Int64>(partition1.size + 1, item: 0)
        this.queue = FixedSizeIntegerQueue(vertices.size)
        this.matching = Array<Int64>(vertices.size + 1, item: 0)
        for (i in 0..vertices.size) {
            vertexIndexMap.put(vertices[i], i)
        }
    }

    private func warmStart() {
        for (uOrig in partition1) {
            let u = vertexIndexMap[uOrig]

            for (vOrig in Graphs.neighborListOf(graph, uOrig)) {
                let v = vertexIndexMap[vOrig]
                if (matching[v] == DUMMY) {
                    println(matching[v])
                    matching[v] = u
                    matching[u] = v
                    matchedVertices++
                    break
                }
            }
        }
    }

    private func bfs(): Bool {
        queue.clear()

        for (u in 1..=partition1.size) {
            if (matching[u] == DUMMY) { // Add all unmatched vertices to the queue and set their
                // distance to 0
                dist[u] = 0
                queue.enqueue(u)
            } else // Set distance of all matched vertices to INF
            {
                dist[u] = INF
            }
        }
        dist[DUMMY] = INF

        while (!queue.isEmpty()) {
            let u = queue.poll()
            if (dist[u] < dist[DUMMY]) {
                for (vOrig in Graphs.neighborListOf(graph, vertices[u])) {
                    let v = vertexIndexMap[vOrig]
                    if (dist[matching[v]] == INF) {
                        dist[matching[v]] = dist[u] + 1
                        queue.enqueue(matching[v])
                    }
                }
            }
        }
        return dist[DUMMY] != INF // Return true if an augmenting path is found
    }

    private func dfs(u: Int64): Bool {
        if (u != DUMMY) {
            for (vOrig in Graphs.neighborListOf(graph, vertices[u])) {
                let v = vertexIndexMap[vOrig];
                if (dist[matching[v]] == dist[u] + 1) {
                    if (dfs(matching[v])) {
                        matching[v] = u
                        matching[u] = v
                        return true
                    }
                }
            }
            // No augmenting path has been found. Set distance of u to INF to ensure that u isn't
            // visited again.
            dist[u] = INF
            return false
        }
        return true
    }

    public func getMatching(): Matching<V, E> {
        this.warmStart();

        while (matchedVertices < partition1.size && bfs()) {
            // Greedily search for vertex disjoint augmenting paths
            for (v in 1..=partition1.size) {
                if (matchedVertices >= partition1.size) {
                    break
                }
                if (matching[v] == DUMMY) // v is unmatched
                {
                    if (dfs(v)) {
                        matchedVertices++
                    }
                }
            }
        }
        if (matchedVertices > partition1.size) {
            throw Exception("matchedVertices should not more than partition1.size")
        }

        let edges = HashSet<E>();
        for (i in 0..vertices.size) {
            if (matching[i] != DUMMY) {
                edges.put(graph.getEdge(vertices[i], vertices[matching[i]]).getOrThrow());
            }
        }
        return MatchingImpl<V, E>(graph, edges, Float64(edges.size))
    }
}
