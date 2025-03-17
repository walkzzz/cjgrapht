package cjgrapht.graph

public open class DirectedPseudograph<V, E> <: AbstractBaseGraph<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    public DirectedPseudograph(edgeSupplier: () -> E) {
        super(None, edgeSupplier,
            DefaultGraphType.builder().directed().allowMultipleEdges(true).allowSelfLoops(true).weighted(false).build());
    }

    public init(vertexSupplier: ?() -> V, edgeSupplier: ?() -> E, weighted: Bool) {
        super(vertexSupplier, edgeSupplier,
            DefaultGraphType.builder().directed().allowMultipleEdges(true).allowSelfLoops(true).weighted(weighted).build(
            ));
    }

    public static func createBuilder(edgeSupplier: () -> E) {
        return GraphBuilder<V, E, DirectedPseudograph<V, E>>(DirectedPseudograph<V, E>(edgeSupplier));
    }
}