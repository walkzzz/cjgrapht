package cjgrapht.alg.shortestpath

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import std.collection.*

public abstract class BaseMultiObjectiveShortestPathAlogithm<V, E> <: MultiObjectiveShortestPathAlgorithm<V, E> where V <: Equatable<V> & Hashable & ToString,
    E <: Equatable<E> & ToString & Hashable {
    static const GRAPH_MUST_CONTAIN_THE_SOURCE_VERTEX = "Graph must contain the source vertex!";
    static const GRAPH_MUST_CONTAIN_THE_SINK_VERTEX = "Graph must contain the sink vertex!";
    protected let graph: Graph<V, E>

    public init(graph: Graph<V, E>) {
        this.graph = graph
    }

    public func getPaths(source: V, sink: V): ArrayList<GraphPath<V, E>>

    public override func getPaths(source: V): MultiObjectiveSingleSourcePaths<V, E> {
        if (!graph.containsVertex(source)) {
            throw IllegalArgumentException(GRAPH_MUST_CONTAIN_THE_SOURCE_VERTEX);
        }
        let paths: Map<V, ArrayList<GraphPath<V, E>>> = HashMap();
        for (v in graph.vertexSet()) {
            paths[v] = getPaths(source, v)
        }

        return ListMuListMultiObjectiveSingleSourcePathsImpl<V, E>(graph, source, paths);
    }

    protected func createEmptyPath(source: V, sink: V): GraphPath<V, E> {
        if (source == sink) {
            return GraphWalk.singletonWalk(graph, source, Float64(0));
        } else {
            throw IllegalArgumentException("Can't to create a EmptyPath for the pair of different vertexs!")
        }
    }
}
