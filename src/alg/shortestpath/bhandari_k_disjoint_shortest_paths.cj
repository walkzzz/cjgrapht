package cjgrapht.alg.shortestpath

import cjgrapht.graph.*
import std.collection.*

public class BhandariKDisjointShortestPaths<V, E> <: BaseKDisjointShortestPathsAlgorithm<V, E> where E <: Equatable<E> & ToString & Hashable,
V <: Equatable<V> & ToString & Hashable {
    public BhandariKDisjointShortestPaths(graph: Graph<V, E>) {
        super(graph)
    }

    protected func transformGraph(previousPath: ArrayList<E>): Unit {
        for (originalEdge in previousPath) {
            let source = workingGraph.getEdgeSource(originalEdge)
            let target = workingGraph.getEdgeTarget(originalEdge)
            let originalEdgeWeight = workingGraph.getEdgeWeight(originalEdge)
            workingGraph.removeEdge(originalEdge)
            workingGraph.addEdge(target, source)
            let reversedEdge = workingGraph.getEdge(target, source)
            workingGraph.setEdgeWeight(reversedEdge.getOrThrow(), -originalEdgeWeight)
        }
    }

    protected func calculateShortestPath(startVertex: V, endVertex: V): ?GraphPath<V, E>{
        return BellmanFordShortestPath<V, E>(this.workingGraph).getPath(startVertex, endVertex)
    }
}