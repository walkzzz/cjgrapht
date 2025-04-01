package cjgrapht.alg.scoring

import cjgrapht.alg.interfaces.*
import cjgrapht.alg.shortestpath.*
import cjgrapht.graph.*
import cjgrapht.util.*
import std.collection.*
import std.math.*

public open class ClosenessCentrality<V, E> <: VertexScoringAlgorithm<V, Float64> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    protected let graph: Graph<V, E>
    protected let incoming: Bool
    protected let normalize: Bool
    protected var scores: ?HashMap<V, Float64>

    public init(graph: Graph<V, E>) {
        this(graph, false, true)
    }

    public ClosenessCentrality(graph: Graph<V, E>, incoming: Bool, normalize: Bool) {
        this.graph = graph
        this.incoming = incoming
        this.normalize = normalize
        this.scores = None
    }

    public override func getScores(): Map<V, Float64> {
        if (scores.isNone()) {
            compute();
        }
        return UnmodifiableMap<V, Float64>.from(scores.getOrThrow());
    }

    public func getVertexScore(v: V): Float64 {
        if (!graph.containsVertex(v)) {
            throw Exception("Cannot return score of unknown vertex");
        }
        if (scores.isNone()) {
            compute();
        }
        return scores.getOrThrow()[v];
    }

    protected func getShortestPathAlgorithm(): ShortestPathAlgorithm<V, E> {
        // setup graph
        let g: Graph<V, E>
        if (incoming && graph.getType().isDirected()) {
            g = EdgeReversedGraph(graph)
        } else {
            g = graph
        }

        // test if we can use Dijkstra
        var noNegativeWeights = true
        for (e in g.edgeSet()) {
            let w = g.getEdgeWeight(e)
            if (w < 0.0) {
                noNegativeWeights = false
                break
            }
        }

        // initialize shortest path algorithm
        let alg: ShortestPathAlgorithm<V, E>
        if (noNegativeWeights) {
            alg = DijkstraShortestPath<V, E>(g, Float64.Inf)
        } else {
            alg = FloydWarshallShortestPaths(g)
        }
        return alg;
    }

    protected open func compute() {
        // create result container
        this.scores = HashMap()

        // initialize shortest path algorithm
        let alg = getShortestPathAlgorithm()

        // compute shortest paths
        let n = graph.vertexSet().size;
        for (v in graph.vertexSet()) {
            var sum = 0.0;

            let paths = alg.getPaths(v);
            for (u in graph.vertexSet()) {
                if (u != v) {
                    sum += paths.getWeight(u)
                }
            }

            if (normalize) {
                this.scores.getOrThrow().put(v, Float64(n - 1) / sum);
            } else {
                this.scores.getOrThrow().put(v, 1.0 / sum);
            }
        }
    }
}
