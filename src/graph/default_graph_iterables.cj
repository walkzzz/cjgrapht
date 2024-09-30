package cjgrapht.graph

public class DefaultGraphIterables<V, E> <: GraphIterables<V, E> where E <: Equatable<E> & ToString,
    V <: Equatable<V> & ToString {
    public DefaultGraphIterables(protected let graph: Graph<V, E>) {
    }

    public func getGraph(): Graph<V, E> {
        return graph;
    }
}
