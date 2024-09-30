package cjgrapht.graph

public open class IntrusiveEdge<V> where V <: Equatable<V> {
    public var source: ?V = None
    public var target: ?V = None
}
