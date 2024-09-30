package cjgrapht.graph

public open class IntrusiveWeightedEdge<V> <: IntrusiveEdge<V> where V <: Equatable<V> {
    public var weight: Float64 = Graph<String, DefaultWeightedEdge<String>>.DEFAULT_EDGE_WEIGHT
}
