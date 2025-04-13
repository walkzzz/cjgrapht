package cjgrapht.graph

import cjgrapht.util.*
import std.collection.*

public open class DefaultGraphSpecificsStrategy<V, E> <: GraphSpecificsStrategy<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    public open func getIntrusiveEdgesSpecificsFactory(): (GraphType) -> IntrusiveEdgesSpecifics<V, E> {
        return {
            `type` => if (`type`.isWeighted()) {
                return WeightedIntrusiveEdgesSpecifics<V, E>(HashMap<E, IntrusiveWeightedEdge<V>>())
            } else {
                return UniformIntrusiveEdgesSpecifics<V, E>(HashMap<E, IntrusiveEdge<V>>())
            }
        }
    }

    public open func getSpecificsFactory(): (Graph<V, E>, GraphType) -> Specifics<V, E> {
        return {
            graph, `type` => if (`type`.isDirected()) {
                return DirectedSpecifics<V, E>(graph, HashMap<V, DirectedEdgeContainer<V, E>>(),
                    getEdgeSetFactory())
            } else {
                return UndirectedSpecifics<V, E>(graph, HashMap<V, UndirectedEdgeContainer<V, E>>(),
                    getEdgeSetFactory())
            }
        }
    }
}

