package cjgrapht.alg.interfaces

public interface PartitioningAlgorithm<V> where V <: Equatable<V> & ToString & Hashable {
    /**
     * Computes a vertex partitioning.
     *
     * @return a vertex partitioning
     */
    func getPartitioning(): ?Partitioning<V>
    /**
     * Check if the given vertex partitioning is valid.
     *
     * @param partitioning the input vertex partitioning
     * @return true if the input partitioning is valid, false otherwise
     */
    func isValidPartitioning(partitioning: Partitioning<V>): Bool
}
