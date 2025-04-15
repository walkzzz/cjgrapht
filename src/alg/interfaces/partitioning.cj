package cjgrapht.alg.interfaces

import cjgrapht.graph.*
import std.collection.*

public interface Partitioning<V> where V <: Equatable<V> & ToString & Hashable {
    func getNumberPartitions(): Int

    func getPartition(index: Int): Set<V>

    func getPartitions(): ArrayList<Set<V>> {
        let n: Int = getNumberPartitions()
        let partitions = ArrayList<Set<V>>(n)
        for (i in 0..n) {
            partitions.append(getPartition(i))
        }
        return partitions
    }
}