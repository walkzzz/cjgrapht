package cjgrapht.alg.interfaces

public interface MatchingAlgorithm<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    static prop DEFAULT_EPSILON: Float64 {
        get() {
            return 1e-6
        }
    }

    func getMatching(): Matching<V, E>
}
