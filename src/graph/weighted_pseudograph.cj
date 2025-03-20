package cjgrapht.graph

public class WeightedPseudograph<V, E> <: Pseudograph<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    public WeightedPseudograph(edgeSupplier: () -> E) {
        super(None, edgeSupplier, true);
    }

    public init(vertexSupplier: ?() -> V, edgeSupplier: ?() -> E) {
        super(vertexSupplier, edgeSupplier, true);
    }
}
