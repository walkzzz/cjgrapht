package cjgrapht.graph

import std.collection.*

public class AsUndirectedGraph<V, E> <: GraphDelegator<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    private static const NO_EDGE_ADD: String = "this graph does not support edge addition";

    public AsUndirectedGraph(g: Graph<V, E>) {
        super(g);
        //GraphTests.requireDirected(g);
    }

    public func getAllEdges(sourceVertex: V, targetVertex: V): ?Set<E> {
        var forwardList: ?Set<E> = super.getAllEdges(sourceVertex, targetVertex);

        if (sourceVertex == targetVertex) {
            // avoid duplicating loops
            return forwardList;
        }

        var reverseList: ?Set<E> = super.getAllEdges(targetVertex, sourceVertex);
        if (reverseList.isSome() && forwardList.isSome()) {
            var list = HashSet<E>(forwardList.getOrThrow().size + reverseList.getOrThrow().size);
            list.putAll(forwardList.getOrThrow());
            list.putAll(reverseList.getOrThrow());
            var listOption: ?Set<E> = list
            return listOption;
        }
        return None
    }

    public func getEdge(sourceVertex: V, targetVertex: V): ?E {
        var edge: ?E = super.getEdge(sourceVertex, targetVertex);

        if (edge.isSome()) {
            return edge;
        }

        // try the other direction
        return super.getEdge(targetVertex, sourceVertex);
    }

    public func addEdge(sourceVertex: V, targetVertex: V): ?E {
        throw Exception(NO_EDGE_ADD);
    }

    public func addEdge(sourceVertex: V, targetVertex: V, e: E): Bool {
        throw Exception(NO_EDGE_ADD);
    }

    public func degreeOf(vertex: V): Int64 {
        return super.degreeOf(vertex);
    }

    public func incomingEdgesOf(vertex: V): Set<E> {
        return super.edgesOf(vertex);
    }

    public func inDegreeOf(vertex: V): Int64 {
        return super.degreeOf(vertex);
    }

    public func outgoingEdgesOf(vertex: V): Set<E> {
        return super.edgesOf(vertex);
    }

    public func outDegreeOf(vertex: V): Int64 {
        return super.degreeOf(vertex);
    }

    public func getType(): GraphType {
        return super.getType().asUndirected();
    }

    public func toString(): String {
        return super.toStringFromSets(vertexSet(), edgeSet(), false);
    }
}
