package cjgrapht.graph

import std.collection.*

public interface GraphPath<V, E> where E <: Equatable<E> & ToString, V <: Equatable<V> & ToString & Hashable {
    func getGraph(): Graph<V, E>

    func getStartVertex(): ?V

    func getEndVertex(): ?V

    func getEdgeList():? ArrayList<E> {
        var vertexList:? ArrayList<V> = this.getVertexList();
        if (vertexList.getOrThrow().size < 2) {
            let a = ArrayList<E>();
            return a
        }

        var g: Graph<V, E> = this.getGraph();
        var edgeList:? ArrayList<E> = ArrayList<E>();
        var vertexIterator: Iterator<V> = vertexList.getOrThrow().iterator();
        var u: ?V = vertexIterator.next();
        while (!vertexIterator.isEmpty()) {
            var v: ?V = vertexIterator.next();
            edgeList.getOrThrow().append(g.getEdge(u.getOrThrow(), v.getOrThrow()).getOrThrow());
            u = v
        }
        return edgeList;
    }

    func getVertexList():? ArrayList<V> {
        var edgeList:? ArrayList<E> = this.getEdgeList();

        if (edgeList.getOrThrow().isEmpty()) {
            var startVertex: ?V = getStartVertex();
            if (startVertex.isSome() && startVertex == getEndVertex()) {
                let a = ArrayList<V>(startVertex.getOrThrow());
                return a
            } else {
                let a = ArrayList<V>();
                return a
            }
        }

        var g: Graph<V, E> = this.getGraph();
        var list:? ArrayList<V> = ArrayList<V>();
        var v: V = this.getStartVertex().getOrThrow();
        list.getOrThrow().append(v);
        for (e in edgeList.getOrThrow()) {
            v = Graphs<V, E>.getOppositeVertex(g, e, v)
            list.getOrThrow().append(v);
        }
        return list;
    }

    func getWeight(): Float64

    func getLength(): Int64 {
        return getEdgeList().getOrThrow().size;
    }
}
