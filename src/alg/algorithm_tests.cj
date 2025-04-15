package cjgrapht.alg

import cjgrapht.alg.interfaces.*
import cjgrapht.alg.partition.*
import cjgrapht.graph.*
import std.collection.*

public abstract class AlgorithmTests<V, E> where E <: Equatable<E> & ToString & Hashable, V <: Equatable<V> & ToString & Hashable {
   
    public static func isBipartite(graph: Graph<V, E>): Bool {
        return BipartitePartitioning<V, E>(graph).isBipartite()
    }

    public static func isBipartitePartition(graph: Graph<V, E>, firstPartition: Set<V>, secondPartition: Set<V>): Bool {
        return BipartitePartitioning<V, E>(graph).isValidPartitioning(
            PartitioningImpl<V>(ArrayList<Set<V>>(firstPartition, secondPartition)))
    }
}