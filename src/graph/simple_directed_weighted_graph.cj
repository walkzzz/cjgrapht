package cjgrapht.graph

public open class SimpleDirectedWeightedGraph<V, E> <: AbstractBaseGraph<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
        public SimpleDirectedWeightedGraph(edgeSupplier: () -> E){
            super(None, edgeSupplier,
                DefaultGraphType
                .builder()
                .directed()
                .allowMultipleEdges(false)
                .allowSelfLoops(false)
                .weighted(true)
                .build());
        };

        public init(vertexSupplier: ?() -> V, edgeSupplier: ?() -> E){
            super(vertexSupplier, edgeSupplier,
                DefaultGraphType
                .builder()
                .directed()
                .allowMultipleEdges(false)
                .allowSelfLoops(false)
                .weighted(true)
                .build());
        }

        public static func createBuilder(edgeSupplier: () -> E){
            return GraphBuilder<V, E, SimpleDirectedWeightedGraph<V, E>>(SimpleDirectedWeightedGraph<V, E>(edgeSupplier));
        }
    }