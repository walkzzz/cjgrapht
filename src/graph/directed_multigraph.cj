package cjgrapht.graph

public open class DirectedMultigraph<V, E> <: AbstractBaseGraph<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    public DirectedMultigraph(edgeSupplier: () -> E) {
        super(None, edgeSupplier,
            DefaultGraphType.builder().directed().allowMultipleEdges(true).allowSelfLoops(false).weighted(false).build()
        );
    }

    public init(vertexSupplier: () -> V, edgeSupplier: () -> E, weighted: Bool) {
        super(vertexSupplier, edgeSupplier,
            DefaultGraphType.builder().directed().allowMultipleEdges(true).allowSelfLoops(false).weighted(weighted).
            build());
    }

    
}
