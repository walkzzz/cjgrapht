package cjgrapht.alg.clustering

import cjgrapht.alg.interfaces.*
import cjgrapht.alg.spanning.*
import cjgrapht.graph.Graph
import cjgrapht.graph.GraphTests
import cjgrapht.util.*
import std.collection.*
import std.sort.*

public class KSpanningTreeClustering<V, E> <: ClusteringAlgorithm<V> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    private let graph: Graph<V, E>
    private let k: Int64

    public init(graph: Graph<V, E>, k: Int) {
        this.graph = GraphTests.requireUndirected(graph)
        if (k < 1 || k > graph.vertexSet().size) {
            throw IllegalArgumentException("Illegal number of clusters")
        }
        this.k = k
    }

    public override func getClustering(): Clustering<V> {
        let mst: SpanningTree<E> = PrimMinimumSpanningTree<V, E>(graph).getSpanningTree()
        let forest: UnionFind<V> = UnionFind<V>(graph.vertexSet())
        let allEdges: ArrayList<E> = ArrayList<E>(mst.getEdges())

        allEdges.sortBy(stable: false, comparator: {e1: E, e2: E => graph.getEdgeWeight(e1).compare(graph.getEdgeWeight(e2))})

        for (edge in allEdges) {
            if (forest.numberOfSets() == k) {
                break
            }
            let source: V = graph.getEdgeSource(edge)
            let target: V = graph.getEdgeTarget(edge)
            if (forest.find(source) == forest.find(target)) {
                continue
            }
            forest.union(source, target)
        }

        let clusterMap: Map<V, Set<V>> = HashMap<V, Set<V>>()
        for (v in graph.vertexSet()) {
            let rv: V = forest.find(v)
            match(clusterMap.get(rv)) {
                case None => let cluster = HashSet<V>()
                        clusterMap[rv] = cluster
                        cluster.put(v)
                case Some(x) => x.put(v)
            }
        }
        return ClusteringImpl<V>(ArrayList<Set<V>>(clusterMap.values()))
    }
}
