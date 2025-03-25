package cjgrapht.alg.interfaces

import cjgrapht.graph.*
import std.collection.*

public class QueueBFSFundamentalCycleBasis<V, E> <: AbstractFundamentalCycleBasis<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    public QueueBFSFundamentalCycleBasis(graph: Graph<V, E>) {
        super(graph)
    }

    protected func computeSpanningForest(): Map<V, E> {
        let pred: Map<V, ?E> = HashMap<V, ?E>()
        let noneCollection: LinkedList<V> = LinkedList<V>()

        let queue: LinkedList<V> = LinkedList<V>()

        for (ve in graph.vertexSet()) {
            if (pred.contains(ve)) {
                continue
            }

            pred.put(ve, None)
            queue.append(ve)
            noneCollection.append(ve)

            while (!queue.isEmpty()) {
                let v: V = queue.remove(queue.firstNode().getOrThrow())

                for (e in graph.edgesOf(v)) {
                    let u: V = Graphs.getOppositeVertex(graph, e, v)
                    if (!pred.contains(u)) {
                        pred.put(u, e)
                        queue.append(u)
                    }
                }
            }
        }
        pred.removeAll(noneCollection)
        let spanningForest: Map<V, E> = HashMap<V, E>()
        for (k in pred.keys()) {
            spanningForest.put(k, pred.get(k).getOrThrow().getOrThrow())
        }
        return spanningForest
    }
}
