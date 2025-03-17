package cjgrapht.graph

import cjgrapht.util.*
import std.collection.*

public class FastLookupGraphSpecificsStrategy<V, E> <: GraphSpecificsStrategy<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    public func getIntrusiveEdgesSpecificsFactory(): (GraphType) -> IntrusiveEdgesSpecifics<V, E> {
        return {
            `type` => if (`type`.isWeighted()) {
                return WeightedIntrusiveEdgesSpecifics<V, E>(HashMap<E, IntrusiveWeightedEdge<V>>())
            } else {
                return UniformIntrusiveEdgesSpecifics<V, E>(HashMap<E, IntrusiveEdge<V>>())
            }
        }
    }

    public func getSpecificsFactory(): (Graph<V, E>, GraphType) -> Specifics<V, E> {
        return {
            graph, `type` => if (`type`.isDirected()) {
                return FastLookupDirectedSpecifics<V, E>(graph, HashMap<V, DirectedEdgeContainer<V, E>>(),
                    HashMap<IsomorphicPair<V>, Set<E>>(), getEdgeSetFactory())
            } else {
                return FastLookupUndirectedSpecifics<V, E>(graph, HashMap<V, UndirectedEdgeContainer<V, E>>(),
                    HashMap<IsomorphicUnorderedPair<V>, Set<E>>(), getEdgeSetFactory())
            }
        }
    }
}
