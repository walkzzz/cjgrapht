package cjgrapht.graph

public class GraphBuilder<V, E, G> <: AbstractGraphBuilder<V, E, G, GraphBuilder<V, E, G>> where G <: Graph<V, E>,
    E <: Equatable<E> & ToString & Hashable, V <: Equatable<V> & ToString & Hashable {
    public GraphBuilder(baseGraph: G) {
        super(baseGraph);
    }

    protected func self(): GraphBuilder<V, E, G> {
        return this;
    }
}
