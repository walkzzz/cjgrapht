package cjgrapht.alg.shortestpath

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import std.collection.*
import std.math.*

public abstract class BaseShortestPathAlgorithm<V, E> <: ShortestPathAlgorithm<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    protected let graph: Graph<V, E>

    protected static const GRAPH_CONTAINS_A_NEGATIVE_WEIGHT_CYCLE: String = "Graph contains a negative-weight cycle";

    protected static const GRAPH_MUST_CONTAIN_THE_SOURCE_VERTEX: String = "Graph must contain the source vertex!";

    protected static const GRAPH_MUST_CONTAIN_THE_SINK_VERTEX: String = "Graph must contain the sink vertex!";

    public BaseShortestPathAlgorithm(graph: Graph<V, E>) {
        this.graph = graph
    }

    public open func getPaths(source: V): SingleSourcePaths<V, E> {
        if (!graph.containsVertex(source)) {
            throw IllegalArgumentException("graph must contain the source vertex");
        }

        let paths: Map<V, ?GraphPath<V, E>> = HashMap<V, ?GraphPath<V, E>>();
        for (v in graph.vertexSet()) {
            paths.put(v, getPath(source, v));
        }

        return ListSingleSourcePathsImpl<V, E>(graph, source, paths);
    }

    public func getPathWeight(source: V, sink: V): Float64 {
        let p = getPath(source, sink);
        if (p.isNone()) {
            return Float64.Inf;
        } else {
            return p.getOrThrow().getWeight();
        }
    }

    protected func createEmptyPath(source: V, sink: V): ?GraphPath<V, E> {
        if (source == sink) {
            return GraphWalk<V, E>.singletonWalk(graph, source, 0.0);
        } else {
            return None;
        }
    }
}
