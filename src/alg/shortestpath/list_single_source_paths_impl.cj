package cjgrapht.alg.shortestpath

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import std.collection.*
import std.math.*

public class ListSingleSourcePathsImpl<V, E> <: SingleSourcePaths<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    protected let graph: Graph<V, E>
    protected let source: V
    protected let paths: Map<V, ?GraphPath<V, E>>

    public init(graph: Graph<V, E>, source: V, paths: Map<V, ?GraphPath<V, E>>) {
        this.graph = graph
        this.source = source
        this.paths = paths
    }

    public func getGraph(): Graph<V, E> {
        return graph;
    }

    public func getSourceVertex(): V {
        return source;
    }

    public func getWeight(targetVertex: V): Float64 {
        let p = paths.get(targetVertex);
        if (p.isNone()) {
            if (source == targetVertex) {
                return 0.0;
            } else {
                return Float64.Inf;
            }
        } else {
            return p.getOrThrow().getOrThrow().getWeight();
        }
    }

    public func getPath(targetVertex: V): ?GraphPath<V, E> {
        let p = paths.get(targetVertex);
        if (p.isNone()) {
            if (source == targetVertex) {
                return GraphWalk<V, E>.singletonWalk(graph, source, 0.0);
            } else {
                return None;
            }
        } else {
            return p.getOrThrow();
        }
    }
}
