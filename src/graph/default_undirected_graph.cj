package cjgrapht.graph

public open class DefaultUndirectedGraph<V, E> <: AbstractBaseGraph<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    public DefaultUndirectedGraph(edgeSupplier: () -> E) {
        super(None, edgeSupplier,
            DefaultGraphType.builder().undirected().allowMultipleEdges(false).allowSelfLoops(true).weighted(false).build(
            ));
    }

    public init(vertexSupplier: ?() -> V, edgeSupplier: ?() -> E, weighted: Bool) {
        super(vertexSupplier, edgeSupplier,
            DefaultGraphType.builder().undirected().allowMultipleEdges(false).allowSelfLoops(true).weighted(weighted).
            build());
    }

    public static func createBuilder(edgeSupplier: () -> E) {
        return GraphBuilder<V, E, DefaultUndirectedGraph<V, E>>(DefaultUndirectedGraph<V, E>(edgeSupplier));
    }
}
