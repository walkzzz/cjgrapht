package cjgrapht.graph

import std.collection.*

/**
 * Implementation of the GraphMapping interface. The performance of <code>
 * getVertex/EdgeCorrespondence</code> is based on the performance of the concrete Map class which
 * is passed in the constructor. For example, using {@link HashMap} will provide expected $O(1)$
 * performance.
 *
 * @param <V> the graph vertex type
 * @param <E> the graph edge type
 *
 */
public class DefaultGraphMapping<V, E> <: GraphMapping<V, E> where E <: Equatable<E> & ToString,
    V <: Equatable<V> & ToString {
    private let graphMappingForward: Map<V, V>
    private let graphMappingReverse: Map<V, V>

    private let graph1: Graph<V, E>
    private let graph2: Graph<V, E>
    /**
     * The maps themselves are used. There is no defensive-copy. Assumption: The key and value in
     * the mappings are of valid graph objects. It is not checked.
     *
     * @param g1ToG2 vertex mapping from the first graph to the second
     * @param g2ToG1 vertex mapping from the second graph to the first
     * @param g1 the first graph
     * @param g2 the second graph
     */
    public DefaultGraphMapping(g1ToG2: Map<V, V>, g2ToG1: Map<V, V>, g1: Graph<V, E>, g2: Graph<V, E>) {
        this.graph1 = g1
        this.graph2 = g2
        this.graphMappingForward = g1ToG2
        this.graphMappingReverse = g2ToG1
    }

    public func getEdgeCorrespondence(currEdge: E, forward: Bool): ?E {
        let sourceGraph: Graph<V, E>
        let targetGraph: Graph<V, E>

        if (forward) {
            sourceGraph = graph1
            targetGraph = graph2
        } else {
            sourceGraph = graph2
            targetGraph = graph1
        }

        if (sourceGraph.edgeSet().isEmpty() || targetGraph.edgeSet().isEmpty()) {
            return None
        }

        var mappedSourceVertex: ?V = getVertexCorrespondence(sourceGraph.getEdgeSource(currEdge), forward);
        var mappedTargetVertex: ?V = getVertexCorrespondence(sourceGraph.getEdgeTarget(currEdge), forward);

        if ((mappedSourceVertex == None) || (mappedTargetVertex == None)) {
            return None;
        } else {
            let mappedSource = mappedSourceVertex.getOrThrow()
            let mappedTarget = mappedTargetVertex.getOrThrow()
            let targetEdge: ?E = targetGraph.getEdge(mappedSource, mappedTarget)

            if (mappedSource == mappedTarget) {
                return None
            }

            if (targetEdge == None) {
                return None
            } else {
                return targetEdge
            }
        }
    }

    public func getVertexCorrespondence(keyVertex: V, forward: Bool): ?V {
        let graphMapping: Map<V, V>
        if (forward) {
            graphMapping = graphMappingForward
        } else {
            graphMapping = graphMappingReverse
        }
        return graphMapping.get(keyVertex)
    }
}
