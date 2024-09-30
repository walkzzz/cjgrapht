package cjgrapht.graph

public class AsUnweightedGraph<V, E> <: GraphDelegator<V, E> & Graph<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    private static const EDGE_WEIGHT_IS_NOT_SUPPORTED: String = "Edge weight is not supported"

    public AsUnweightedGraph(g: Graph<V, E>) {
        super(g);
    }

    public func getEdgeWeight(_: E): Float64 {
        return Graph<String, DefaultWeightedEdge<String>>.DEFAULT_EDGE_WEIGHT;
    }

    public func setEdgeWeight(_: E, _: Float64): Unit {
        throw Exception(EDGE_WEIGHT_IS_NOT_SUPPORTED);
    }

    public func getType(): GraphType {
        return super.getType().asUnweighted();
    }
}
