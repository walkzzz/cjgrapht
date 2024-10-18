package cjgrapht.graph

public class SimpleWeightedGraph<V, E> <: SimpleGraph<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    public init(edgeSupplier: () -> E) {
        this(None, edgeSupplier);
    }

    public SimpleWeightedGraph(vertexSupplier: ?() -> V, edgeSupplier: ?() -> E) {
        super(vertexSupplier, edgeSupplier, true);
    }
}
