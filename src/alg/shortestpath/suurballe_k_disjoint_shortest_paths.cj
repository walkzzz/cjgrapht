package cjgrapht.alg.shortestpath

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import std.collection.*
import std.math.*

public class SuurballeKDisjointShortestPaths<V, E> <: BaseKDisjointShortestPathsAlgorithm<V, E> where E <: Equatable<E> & ToString & Hashable,
V <: Equatable<V> & ToString & Hashable {
    var singleSourcePaths: SingleSourcePaths<V, E>

    public SuurballeKDisjointShortestPaths(graph: Graph<V, E>) {
        super(graph)
        this.singleSourcePaths = unsafe { zeroValue<SingleSourcePaths<V, E>>() }
    }

    protected func transformGraph(previousPath: ArrayList<E>) {
        for (edge in this.workingGraph.edgeSet()) {
            let source = workingGraph.getEdgeSource(edge)
            let target = workingGraph.getEdgeTarget(edge)
            let modifiedWeight = this.workingGraph.getEdgeWeight(edge)
                - singleSourcePaths.getWeight(target) + singleSourcePaths.getWeight(source)

            this.workingGraph.setEdgeWeight(edge, modifiedWeight)
        }

        var reversedEdge: E

        for (originalEdge in previousPath) {
            let zeroWeight = workingGraph.getEdgeWeight(originalEdge)

            let source = workingGraph.getEdgeSource(originalEdge)
            let target = workingGraph.getEdgeTarget(originalEdge)

            workingGraph.removeEdge(originalEdge)
            workingGraph.addEdge(target, source)
            reversedEdge = workingGraph.getEdge(target, source).getOrThrow()
            workingGraph.setEdgeWeight(reversedEdge, zeroWeight)
        }
    }

    protected func calculateShortestPath(startVertex: V, endVertex: V) {
        this.singleSourcePaths =
            DijkstraShortestPath<V, E>(this.workingGraph, Float64.Inf).getPaths(startVertex)
        
        return singleSourcePaths.getPath(endVertex)
    }
}