package cjgrapht.graph

public class GraphTypeBuilder<V, E> where V <: Equatable<V> & ToString & Hashable,
    E <: Equatable<E> & ToString & Hashable {
    private let _unDirected: Bool
    private let _directed: Bool
    private var _weighted: Bool
    private var _allowingMultipleEdges: Bool
    private var _allowingSelfLoops: Bool
    private var _vertexSupplier: ?() -> V
    private var _edgeSupplier: ?() -> E

    private GraphTypeBuilder(directed: Bool, unDirected: Bool, vertexSupplier: ?() -> V, edgeSupplier: ?() -> E) {
        this._directed = directed
        this._unDirected = unDirected
        this._weighted = false
        this._allowingMultipleEdges = false
        this._allowingSelfLoops = false
        this._vertexSupplier = vertexSupplier
        this._edgeSupplier = edgeSupplier
    }

    private init(directed: Bool, unDirected: Bool) {
        this(directed, unDirected, None, None)
    }

    public static func directed<V, E>(): GraphTypeBuilder<V, E> where E <: Equatable<E> & ToString & Hashable,
        V <: Equatable<V> & ToString & Hashable {
        return GraphTypeBuilder<V, E>(true, false)
    }

    public static func unDirected<V, E>(): GraphTypeBuilder<V, E> where E <: Equatable<E> & ToString & Hashable,
        V <: Equatable<V> & ToString & Hashable {
        return GraphTypeBuilder<V, E>(false, true)
    }

    public static func mixed<V, E>(): GraphTypeBuilder<V, E> where E <: Equatable<E> & ToString & Hashable,
        V <: Equatable<V> & ToString & Hashable {
        return GraphTypeBuilder<V, E>(true, true)
    }

    public static func forGraphType<V, E>(Type: GraphType): GraphTypeBuilder<V, E> where V <: Equatable<V> & ToString & Hashable,
        E <: Equatable<E> & ToString & Hashable {
        let builder = GraphTypeBuilder<V, E>(Type.isDirected() || Type.isMixed(), Type.isUndirected())
        builder._weighted = Type.isWeighted()
        builder._allowingSelfLoops = Type.isAllowingSelfLoops()
        builder._allowingMultipleEdges = Type.isAllowingMultipleEdges()
        return builder
    }

    public static func forGraph<V, E>(graph: Graph<V, E>): GraphTypeBuilder<V, E> where V <: Equatable<V> & ToString & Hashable,
        E <: Equatable<E> & ToString & Hashable {
        var builder = forGraphType<V, E>(graph.getType())
        builder._vertexSupplier = graph.getVertexSupplier()
        builder._edgeSupplier = graph.getEdgeSupplier()
        return builder
    }

    public func weighted(weighted: Bool): GraphTypeBuilder<V, E> {
        this._weighted = weighted
        return this
    }

    public func allowingSelfLoops(allowingSelfLoops: Bool): GraphTypeBuilder<V, E> {
        this._allowingSelfLoops = allowingSelfLoops
        return this
    }

    public func allowingMultipleEdges(allowingMultipleEdges: Bool): GraphTypeBuilder<V, E> {
        this._allowingMultipleEdges = allowingMultipleEdges
        return this
    }

    public func varertexSupplier(vertexSupplier: ?() -> V): GraphTypeBuilder<V, E> {
        let newBuilder = this
        newBuilder._vertexSupplier = vertexSupplier
        return newBuilder
    }

    public func edgeSupplier(edgeSupplier: ?() -> E): GraphTypeBuilder<V, E> {
        let newBuilder = this
        newBuilder._edgeSupplier = edgeSupplier
        return newBuilder
    }

    public func vertexClass(varertexSupplier: () -> V): GraphTypeBuilder<V, E> {
        let newBuilder: GraphTypeBuilder<V, E> = this
        newBuilder._vertexSupplier = varertexSupplier
        return newBuilder;
    }

    public func edgeClass(edgeSupplier: () -> E): GraphTypeBuilder<V, E> {
        let newBuilder: GraphTypeBuilder<V, E> = this
        newBuilder._edgeSupplier = edgeSupplier
        return newBuilder;
    }

    public func buildType(): GraphType {
        var typeBuilder: DefaultGraphTypeBuilder = DefaultGraphTypeBuilder()
        if (_directed && _unDirected) {
            typeBuilder = typeBuilder.mixed()
        } else if (_directed) {
            typeBuilder = typeBuilder.directed()
        } else if (_unDirected) {
            typeBuilder = typeBuilder.undirected()
        }
        return typeBuilder
            .allowMultipleEdges(_allowingMultipleEdges)
            .allowSelfLoops(_allowingSelfLoops)
            .weighted(_weighted)
            .build();
    }

    public func buildGraph(): Graph<V, E> {
        if (_directed && _unDirected) {
            throw Exception("Mixed graphs are not supported");
        } else if (_directed) {
            if (_allowingSelfLoops && _allowingMultipleEdges) {
                if (_weighted) {
                    // TODO:  DirectedWeightedPseudograph图没有实现
                    throw Exception("DirectedWeightedPseudograph is not implemented");
                } else {
                    return DirectedPseudograph<V, E>(_vertexSupplier, _edgeSupplier, false);
                }
            } else if (_allowingMultipleEdges) {
                if (_weighted) {
                    // TODO:  DirectedWeightedMultigraph图没有实现
                    throw Exception("DirectedWeightedMultigraph is not implemented");
                } else {
                    // TODO:  DirectedMultigraph图没有实现
                    throw Exception("DirectedMultigraph is not implemented");
                }
            } else if (_allowingSelfLoops) {
                if (_weighted) {
                    return DefaultDirectedWeightedGraph<V, E>(_vertexSupplier.getOrThrow(), _edgeSupplier.getOrThrow())
                } else {
                    return DefaultDirectedGraph<V, E>(_vertexSupplier, _edgeSupplier, false)
                }
            } else {
                if (_weighted) {
                    // TODO:  SimpleDirectedWeightedGraph图没有实现
                    throw Exception("SimpleDirectedWeightedGraph is not implemented");
                } else {
                    return SimpleDirectedGraph<V, E>(_vertexSupplier, _edgeSupplier, false)
                }
            }
        } else {
            if (_allowingSelfLoops && _allowingMultipleEdges) {
                if (_weighted) {
                    return WeightedPseudograph<V, E>(_vertexSupplier.getOrThrow(), _edgeSupplier.getOrThrow())
                } else {
                    return Pseudograph<V, E>(_vertexSupplier, _edgeSupplier.getOrThrow(), false);
                }
            } else if (_allowingMultipleEdges) {
                if (_weighted) {
                    // TODO:  WeightedMultigraph图没有实现
                    throw Exception("WeightedMultigraph is not implemented");
                } else {
                    // TODO:  Multigraph图没有实现
                    throw Exception("Multigraph is not implemented");
                }
            } else if (_allowingSelfLoops) {
                if (_weighted) {
                    return DefaultUndirectedWeightedGraph<V, E>(_vertexSupplier.getOrThrow(), _edgeSupplier.getOrThrow()
                    )
                } else {
                    return DefaultUndirectedGraph<V, E>(_vertexSupplier, _edgeSupplier, false)
                }
            } else {
                if (_weighted) {
                    return SimpleWeightedGraph<V, E>(_vertexSupplier, _edgeSupplier)
                } else {
                    return SimpleGraph<V, E>(_vertexSupplier, _edgeSupplier, false)
                }
            }
        }
    }
}
