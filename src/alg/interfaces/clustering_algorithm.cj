package cjgrapht.alg.interfaces

import cjgrapht.util.*
import std.collection.*

public interface ClusteringAlgorithm<V> where V <: Equatable<V>{
    func getClustering(): Clustering<V>
}

public interface Clustering<V> <: Iterable<Set<V>> where V <: Equatable<V> {
    func getNumberClusters(): Int

    func getClusters(): ArrayList<Set<V>>
}

public class ClusteringImpl<V> <: Clustering<V> where V <: Equatable<V> & Hashable & ToString {
    private let clusters: ArrayList<Set<V>>

    public ClusteringImpl(clusters: ArrayList<Set<V>>) {
        this.clusters = clusters
    }

    public override func getNumberClusters(): Int {
        return clusters.size
    }

    public override func getClusters(): ArrayList<Set<V>> {
        return clusters
    }

    public func toString(): String {
        let arr = clusters |> map{x => collectHashSet(x)} |> map{x => x.toString()} |> collectArray
        let s = String.join((arr), delimiter: ", ")
        return "Clustering [k=${clusters.size}, clusters=[${s}]]"
    }

    public override func iterator(): Iterator<Set<V>> {
        return clusters.iterator()
    }
}