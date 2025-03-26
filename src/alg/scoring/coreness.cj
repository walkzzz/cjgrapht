package cjgrapht.alg.scoring

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import cjgrapht.util.*
import std.collection.*
import std.math.*

public class Coreness<V, E> <: VertexScoringAlgorithm<V, Int> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    private let g: Graph<V, E>
    private var scores: ?Map<V, Int> = None
    private var degeneracy: Int = 0

    public init(g: Graph<V, E>) {
        this.g = GraphTests.requireUndirected(g)
    }

    public func getScores(): Map<V, Int> {
        lazyRun()
        return UnmodifiableMap<V, Int>.from(scores.getOrThrow())
    }

    public func getVertexScore(v: V): Int {
        if (!g.containsVertex(v)) {
            throw Exception("Cannot return score of unknown vertex");
        }
        lazyRun()
        return scores.getOrThrow()[v]
    }

    public func getDegeneracy(): Int {
        lazyRun()
        return degeneracy
    }

    private func lazyRun() {
        if (scores.isSome()) {
            return
        }

        if (!GraphTests.isSimple(g)) {
            throw Exception("Graph must be simple")
        }

        scores = HashMap<V, Int>()
        degeneracy = 0

        /*
         * Initialize buckets
         */
        let n = g.vertexSet().size
        let maxDegree = n - 1
        let buckets = ArrayList<HashSet<V>>(maxDegree + 1, {x => HashSet<V>()})

        var minDegree = n
        let degrees = HashMap<V, Int>()
        for (v in g.vertexSet()) {
            let d = g.degreeOf(v)
            buckets[d].put(v)
            degrees.put(v, d)
            minDegree = min(minDegree, d)
        }

        /*
         * Extract from buckets
         */
        while (minDegree < n) {
            let b = buckets[minDegree]
            if (b.isEmpty()) {
                minDegree++
                continue
            }

            let v = b.iterator().next().getOrThrow()
            b.remove(v)
            let scoresUnWrap = scores.getOrThrow()
            scoresUnWrap.put(v, minDegree)
            degeneracy = max(degeneracy, minDegree)

            for (e in g.edgesOf(v)) {
                let u = Graphs.getOppositeVertex(g, e, v)
                var uDegree = degrees[u]
                if (uDegree > minDegree && !scoresUnWrap.contains(u)) {
                    buckets[uDegree].remove(u)
                    uDegree--
                    degrees.put(u, uDegree)
                    buckets[uDegree].put(u)
                    minDegree = min(minDegree, uDegree)
                }
            }
        }
    }
}
