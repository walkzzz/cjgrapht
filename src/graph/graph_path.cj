package cjgrapht.graph

import std.collection.*

public interface GraphPath<V, E> where E <: Equatable<E> & ToString, V <: Equatable<V> & ToString & Hashable {
    func getGraph(): Graph<V, E>

    func getStartVertex(): ?V

    func getEndVertex(): ?V

    func getEdgeList(): ArrayList<E> {
        let vertexList = this.getVertexList();
        if (vertexList.size < 2) {
            return ArrayList<E>()
        }

        let g = this.getGraph();
        let edgeList = ArrayList<E>();
        let vertexIterator: Iterator<V> = vertexList.iterator();
        var u = vertexIterator.next().getOrThrow();
        if (let Some(v) <- vertexIterator.next()) {
            edgeList.append(g.getEdge(u, v).getOrThrow())
            u = v
        }
        return edgeList;
    }

    func getVertexList(): ArrayList<V> {
        let edgeList = this.getEdgeList();

        if (edgeList.isEmpty()) {
            let startVertex = getStartVertex();
            if (startVertex.isSome() && startVertex == getEndVertex()) {
                return ArrayList<V>(startVertex.getOrThrow())
            } else {
                return ArrayList<V>();
            }
        }

        let g = this.getGraph();
        let list = ArrayList<V>();
        var v = this.getStartVertex().getOrThrow();
        list.append(v);
        for (e in edgeList) {
            v = Graphs<V, E>.getOppositeVertex(g, e, v)
            list.append(v);
        }
        return list;
    }

    func getWeight(): Float64

    func getLength(): Int64 {
        return getEdgeList().size;
    }
}
