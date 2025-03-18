package cjgrapht.alg.shortestpath

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import std.collection.*
import std.math.*

public class TreeSingleSourcePathsImpl<V, E> <: SingleSourcePaths<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    protected let g: Graph<V, E>
    protected let source: V
    protected let map: Map<V, (Float64, ?E)>

    public TreeSingleSourcePathsImpl(g: Graph<V, E>, source: V, distanceAndPredecessorMap: Map<V, (Float64, ?E)>) {
        this.g = g
        this.source = source
        this.map = distanceAndPredecessorMap
    }

    public func getGraph(): Graph<V, E> {
        return g;
    }

    public func getSourceVertex(): V {
        return source;
    }

    public func getDistanceAndPredecessorMap(): Map<V, (Float64, ?E)> {
        return map;
    }

    public func getWeight(targetVertex: V): Float64 {
        let p = map.get(targetVertex);
        if (p.isNone()) {
            if (source == targetVertex) {
                return 0.0;
            } else {
                return Float64.Inf;
            }
        } else {
            return p.getOrThrow()[0];
        }
    }

    public func getPath(targetVertex: V): ?GraphPath<V, E> {
        if (source == targetVertex) {
            return GraphWalk.singletonWalk(g, source, 0.0);
        }

        let edgeList = ArrayList<E>();

        var cur = targetVertex;
        var p = map.get(cur);
        if (p.isNone()) {
            return None;
        } else if (p.getOrThrow()[0] == Float64.Inf) {
            return None;
        }

        var weight: Float64 = 0.0;
        while (!p.isNone() && cur != source) {
            let e = p.getOrThrow()[1];
            if (e.isNone()) {
                break;
            }
            // 在list头部插入元素
            edgeList.insert(0, e.getOrThrow());
            weight += g.getEdgeWeight(e.getOrThrow())
            cur = Graphs.getOppositeVertex(g, e.getOrThrow(), cur)
            p = map.get(cur)
        }

        if (edgeList.size > 0) {
            return GraphWalk<V, E>(g, source, targetVertex, None, edgeList, weight);
        }
        throw Exception("This should not happen in TreeSingleSourcePathsImpl")
    }
}
