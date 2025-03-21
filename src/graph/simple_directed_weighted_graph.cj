package cjgrapht.graph

public class SimpleDirectedWeightedGraph<V, E> <: SimpleDirectedGraph<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    
    public init(vertexSupplier: ?() -> V, edgeSupplier: ?() -> E) {
        super(vertexSupplier, edgeSupplier, true);
    }

    public init(edgeSupplier: ?() -> E) {
        this(None, edgeSupplier);
    }

    public static func createBuilder(edgeSupplier: ?() -> E) {
        return GraphBuilder<V, E, SimpleDirectedWeightedGraph<V, E>>(SimpleDirectedWeightedGraph<V, E>(edgeSupplier));
    }
}