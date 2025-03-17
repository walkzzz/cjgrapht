package cjgrapht.graph

public class DirectedWeightedPseudograph<V, E> <: DirectedPseudograph<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    public DirectedWeightedPseudograph(edgeSupplier: () -> E) {
        super(None, edgeSupplier, true);
    }

    public init(vertexSupplier: () -> V, edgeSupplier: () -> E) {
        super(vertexSupplier, edgeSupplier, true);
    }
}