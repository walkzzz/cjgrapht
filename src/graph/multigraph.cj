package cjgrapht.graph

public open class Multigraph<V, E> <: AbstractBaseGraph<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    public Multigraph(edgeSupplier: () -> E) {
        super(None, edgeSupplier,
            DefaultGraphType.builder().undirected().allowMultipleEdges(true).allowSelfLoops(false).weighted(false).build());
    }

    public init(vertexSupplier: ?() -> V, edgeSupplier: ?() -> E, weighted: Bool) {
        super(vertexSupplier, edgeSupplier,
            DefaultGraphType.builder().undirected().allowMultipleEdges(true).allowSelfLoops(false).weighted(weighted).build(
            ));
    }

    public static func createBuilder(edgeSupplier: () -> E) {
        return GraphBuilder<V, E, Multigraph<V, E>>(Multigraph<V, E>(edgeSupplier));
    }
}