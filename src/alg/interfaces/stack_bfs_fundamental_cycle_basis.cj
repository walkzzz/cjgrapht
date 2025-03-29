package cjgrapht.alg.interfaces

import cjgrapht.graph.*
import std.collection.*

public class StackBFSFundamentalCycleBasis<V, E> <: AbstractFundamentalCycleBasis<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    public StackBFSFundamentalCycleBasis(graph: Graph<V, E>) {
        super(graph)
    }

    protected func computeSpanningForest(): Map<V, E> {
        let pred: Map<V, E> = HashMap<V, E>()
        let removeCollection: LinkedList<V> = LinkedList<V>()

        let stack: LinkedList<V> = LinkedList<V>()

        for (ve in graph.vertexSet()) {
            if (pred.contains(ve)) {
                continue
            }

            pred.put(ve, unsafe { zeroValue<E>() })
            stack.prepend(ve)
            removeCollection.prepend(ve)

            while (!stack.isEmpty()) {
                let v: V = stack.popFirst().getOrThrow()

                for (e in graph.edgesOf(v)) {
                    let u: V = Graphs.getOppositeVertex(graph, e, v)
                    if (!pred.contains(u)) {
                        pred.put(u, e)
                        stack.prepend(u)
                    }
                }
            }
        }
        pred.removeAll(removeCollection)
        return pred
    }
}
