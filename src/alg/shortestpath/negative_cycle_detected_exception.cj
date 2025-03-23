package cjgrapht.alg.shortestpath

import cjgrapht.graph.*

public class NegativeCycleDetectedException<V, E> <: Exception where V <: Equatable<V> & ToString & Hashable,
    E <: Equatable<E> & ToString & Hashable {
    private var cycle: GraphPath<V, E>

    public NegativeCycleDetectedException(message: String, cycle: GraphPath<V, E>) {
        super(message)
        this.cycle = cycle
    }

    public func getCycle(): GraphPath<V, E> {
        return cycle
    }

    public func setCycle(cycle: GraphPath<V, E>) {
        this.cycle = cycle
    }
}
