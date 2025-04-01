package cjgrapht.alg.scoring

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import std.collection.*

public class HarmonicCentrality<V, E> <: ClosenessCentrality<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    public init(graph: Graph<V, E>) {
        this(graph, false, true)
    }

    public HarmonicCentrality(graph: Graph<V, E>, incoming: Bool, normalize: Bool) {
        super(graph, incoming, normalize)
    }

    protected func compute(): Unit {
        this.scores = HashMap()

        let alg: ShortestPathAlgorithm<V, E> = getShortestPathAlgorithm()

        let n: Int = graph.vertexSet().size;
        for (v in graph.vertexSet()) {
            var sum = 0.0;

            let paths: SingleSourcePaths<V, E> = alg.getPaths(v);
            for (u in graph.vertexSet()) {
                if (u != v) {
                    sum += 1.0 / paths.getWeight(u)
                }
            }

            if (normalize && n > 1) {
                this.scores.getOrThrow().put(v, sum / Float64(n - 1));
            } else {
                this.scores.getOrThrow().put(v, sum);
            }
        }
    }
}
