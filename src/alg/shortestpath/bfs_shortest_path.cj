package cjgrapht.alg.shortestpath

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import std.collection.*

public class BFSShortestPath<V, E> <: BaseShortestPathAlgorithm<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    public BFSShortestPath(graph: Graph<V, E>) {
        super(graph);
    }

    public func getPaths(source: V): SingleSourcePaths<V, E> {
        if (!graph.containsVertex(source)) {
            throw IllegalArgumentException(GRAPH_MUST_CONTAIN_THE_SOURCE_VERTEX);
        }

        // 初始化，起点到自己的距离为零
        let distanceAndPredecessorMap: Map<V, (Float64, ?E)> = HashMap<V, (Float64, ?E)>();
        distanceAndPredecessorMap.put(source, (0.0, None));

        let queue = ArrayList<V>();
        queue.append(source);

        while (!queue.isEmpty()) {
            let v = queue.get(0);
            queue.remove(0);

            if (!v.isNone()) {
                for (e in graph.outgoingEdgesOf(v.getOrThrow())) {
                    let u = Graphs.getOppositeVertex(graph, e, v.getOrThrow());
                    if (!distanceAndPredecessorMap.contains(u)) {
                        queue.append(u);
                        let newDist = 1.0 + distanceAndPredecessorMap.get(v.getOrThrow()).getOrThrow()[0];
                        distanceAndPredecessorMap.put(u, (newDist, e));
                    }
                }
            }
        }
        if (distanceAndPredecessorMap.size > 0) {
            return TreeSingleSourcePathsImpl<V, E>(graph, source, distanceAndPredecessorMap);
        }
        throw Exception("This Should not happen in BFSShortestPath");
    }

    public func getPath(source: V, sink: V): ?GraphPath<V, E> {
        if (!graph.containsVertex(sink)) {
            throw IllegalArgumentException(GRAPH_MUST_CONTAIN_THE_SINK_VERTEX);
        }
        return getPaths(source).getPath(sink);
    }

    /**
     * Find a path between two vertices.
     *
     * @param graph the graph to be searched
     * @param source the vertex at which the path should start
     * @param sink the vertex at which the path should end
     *
     * @param <V> the graph vertex type
     * @param <E> the graph edge type
     *
     * @return a shortest path, or null if no path exists
     */
    public static func findPathBetween(graph: Graph<V, E>, source: V, sink: V) {
        return BFSShortestPath(graph).getPath(source, sink);
    }
}
