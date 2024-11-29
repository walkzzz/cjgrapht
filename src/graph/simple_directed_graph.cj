package cjgrapht.graph

public open class SimpleDirectedGraph<V, E> <: AbstractBaseGraph<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    public SimpleDirectedGraph(edgeSupplier: () -> E) {
        super(None, edgeSupplier,
            DefaultGraphType
            .builder()
            .directed()
            .allowMultipleEdges(false)
            .allowSelfLoops(false)
            .weighted(false)
            .build());
    }

    public init(vertexSupplier: ?() -> V, edgeSupplier: ?() -> E, weighted: Bool) {
        super(vertexSupplier, edgeSupplier,
            DefaultGraphType
            .builder()
            .directed()
            .allowMultipleEdges(false)
            .allowSelfLoops(false)
            .weighted(weighted)
            .build());
    }

    public static func createBuilder(edgeSupplier: () -> E) {
        return GraphBuilder<V, E, SimpleDirectedGraph<V, E>>(SimpleDirectedGraph<V, E>(edgeSupplier));
    }
}
