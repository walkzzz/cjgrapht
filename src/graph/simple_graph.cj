package cjgrapht.graph

public open class SimpleGraph<V, E> <: AbstractBaseGraph<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    public SimpleGraph(edgeSupplier: () -> E) {
        super(None, edgeSupplier,
            DefaultGraphType.builder().undirected().allowMultipleEdges(false).allowSelfLoops(false).weighted(false).
            build());
    }

    public init(vertexSupplier: ?() -> V, edgeSupplier: ?() -> E, weighted: Bool) {
        super(vertexSupplier, edgeSupplier,
            DefaultGraphType.builder().undirected().allowMultipleEdges(false).allowSelfLoops(false).weighted(weighted).
            build());
    }

    public static func createBuilder(edgeSupplier: () -> E) {
        return GraphBuilder<V, E, SimpleGraph<V, E>>(SimpleGraph<V, E>(edgeSupplier));
    }
}
