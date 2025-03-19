package cjgrapht.graph

public class DirectedWeightedPseudograph<V, E> <: DirectedPseudograph<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    public DirectedWeightedPseudograph(edgeSupplier: () -> E) {
        super(None, edgeSupplier, true);
    }

    public init(vertexSupplier: () -> V, edgeSupplier: () -> E) {
        super(vertexSupplier, edgeSupplier, true);
    }

    // TODO: 需要增加DirectedWeightedPseudograph类中暂未实现的内容
    // TODO: 需要用到org.jgrapht.util包中的SupplierUtil类
}