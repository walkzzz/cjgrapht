package cjgrapht.graph

import cjgrapht.*
import cjgrapht.util.*
import std.collection.*
import std.collection.concurrent.*
import std.math.*

public abstract class GraphTests<V, E> where E <: Equatable<E> & ToString, V <: Equatable<V> & ToString & Hashable {
    private static const GRAPH_MUST_BE_DIRECTED_OR_UNDIRECTED = "Graph must be directed or undirected"
    private static const GRAPH_MUST_BE_UNDIRECTED = "Graph must be undirected"
    private static const GRAPH_MUST_BE_DIRECTED = "Graph must be directed"
    private static const GRAPH_MUST_BE_WEIGHTED = "Graph must be weighted"

    public static func isEmpty(graph: Graph<V, E>): Bool {
        return graph.edgeSet().isEmpty()
    }

    public static func isSimple(graph: Graph<V, E>): Bool {
        let graphType: GraphType = graph.getType();

        if (graphType.isSimple()) {
            return true
        }

        for (v in graph.vertexSet()) {
            let neighbors = HashSet<V>()

            for (e in graph.outgoingEdgesOf(v)) {
                let u = Graphs.getOppositeVertex(graph, e, v);
                if (u == v || !neighbors.put(u)) {
                    return false;
                }
            }
        }

        return true
    }

    public static func hasSelfLoops(graph: Graph<V, E>): Bool {
        if (!graph.getType().isAllowingSelfLoops()) {
            return false;
        }

        // 未检测到类型则开始遍历
        for (e in graph.edgeSet()) {
            if (graph.getEdgeSource(e) == graph.getEdgeTarget(e)) {
                return true;
            }
        }
        return false;
    }

    public static func hasMultipleEdges(graph: Graph<V, E>): Bool {
        if (!graph.getType().isAllowingMultipleEdges()) {
            return false;
        }

        // 未检测到类型则开始遍历
        for (v in graph.vertexSet()) {
            let neighbors = HashSet<V>()

            for (e in graph.outgoingEdgesOf(v)) {
                let u = Graphs.getOppositeVertex(graph, e, v);
                if (!neighbors.put(u)) {
                    return true;
                }
            }
        }
        return false;
    }

    @OverflowThrowing
    public static func multiplyExact(a: Int64, b: Int64): Int64 {
        let z = a * b
        return z
    }

    public static func isComplete(graph: Graph<V, E>): Bool {
        let n: Int = graph.vertexSet().size
        let allEdges: Int64

        if (graph.getType().isDirected()) {
            allEdges = multiplyExact(n, n - 1)
        } else if (graph.getType().isUndirected()) {
            if (n % 2 == 0) {
                allEdges = multiplyExact(n / 2, n - 1)
            } else {
                allEdges = multiplyExact(n, (n - 1) / 2)
            }
        } else {
            throw Exception(GRAPH_MUST_BE_DIRECTED_OR_UNDIRECTED)
        }

        return graph.edgeSet().size == allEdges && isSimple(graph)
    }

    private static func reachableWithDegree(graph: Graph<V, E>, startVertex: V, degree: Int): HashSet<V> {
        let visited = HashSet<V>()
        let reachable = HashSet<V>()
        let queue = ArrayList<V>()
        queue.append(startVertex)

        while (queue.size != 0) {
            let current = queue[0]
            queue.remove(0)
            visited.put(current)

            for (e in graph.edgesOf(current)) {
                let opposite = Graphs.getOppositeVertex(graph, e, current)
                if (visited.contains(opposite)) {
                    continue
                }

                if (graph.degreeOf(opposite) == degree) {
                    reachable.put(opposite)
                } else {
                    queue.append(opposite)
                }
            }
        }
        return reachable
    }

    public static func isK33Subdivision(graph: Graph<V, E>): Bool {
        let degree3 = ArrayList<V>()

        // collect all vertices with degree 3
        for (vertex in graph.vertexSet()) {
            let degree = graph.degreeOf(vertex);

            if (degree == 3) {
                degree3.append(vertex);
            } else if (degree != 2) {
                return false;
            }
        }
        if (degree3.size != 6) {
            return false;
        }

        let vertex = degree3.remove(degree3.size - 1);
        let reachable = reachableWithDegree(graph, vertex, 3);
        if (reachable.size != 3) {
            return false;
        }

        let degree = ArrayList<V>()
        for (v in degree3) {
            if (!reachable.contains(v)) {
                degree.append(v)
            }
        }

        let v = degree[0]
        let v1 = degree[1]
        return reachable == reachableWithDegree(graph, v, 3) && reachable == reachableWithDegree(graph, v1, 3);
    }

    public static func isK5Subdivision(graph: Graph<V, E>): Bool {
        let degree5 = ArrayList<V>()
        // collect all vertices with degree 3

        for (vertex in graph.vertexSet()) {
            let degree = graph.degreeOf(vertex);

            if (degree == 4) {
                degree5.append(vertex);
            } else if (degree != 2) {
                return false;
            }
        }

        if (degree5.size != 5) {
            return false;
        }

        for (vertex in degree5) {
            let reachable = reachableWithDegree(graph, vertex, 4)

            for (v in reachable) {
                if (!degree5.contains(v)) {
                    return false
                }
            }

            if (reachable.size != 4 || reachable.contains(vertex)) {
                return false
            }
        }
        return true
    }

    public static func isKuratowskiSubdivision(graph: Graph<V, E>): Bool {
        return isK33Subdivision(graph) || isK5Subdivision(graph)
    }

    public static func hasOreProperty(graph: Graph<V, E>): Bool {
        requireUndirected(graph)
        let n = graph.vertexSet().size

        if (!graph.getType().isSimple() || n < 3) {
            return false
        }

        let vertexList = ArrayList<V>(graph.vertexSet())
        for (i in 0..(vertexList.size)) {
            for (j in i + 1..(vertexList.size)) {
                let v = vertexList[i]
                let w = vertexList[j]

                if (v != w && !graph.containsEdge(v, w) && graph.degreeOf(v) + graph.degreeOf(w) < n) {
                    return false
                }
            }
        }

        return true
    }

    public static func requireDirected(graph: Graph<V, E>, message: String): Graph<V, E> {
        if (!graph.getType().isDirected()) {
            throw IllegalArgumentException(message)
        }
        return graph
    }

    public static func requireDirected(graph: Graph<V, E>): Graph<V, E> {
        return requireDirected(graph, GRAPH_MUST_BE_DIRECTED)
    }

    public static func requireUndirected(graph: Graph<V, E>, message: String): Graph<V, E> {
        if (!graph.getType().isUndirected()) {
            throw IllegalArgumentException(message)
        }
        return graph
    }

    public static func requireUndirected(graph: Graph<V, E>): Graph<V, E> {
        return requireUndirected(graph, GRAPH_MUST_BE_UNDIRECTED)
    }

    public static func requireDirectedOrUndirected(graph: Graph<V, E>, message: String): Graph<V, E> {
        if (!graph.getType().isUndirected() && !graph.getType().isDirected()) {
            throw IllegalArgumentException(message)
        }
        return graph
    }

    public static func requireDirectedOrUndirected(graph: Graph<V, E>): Graph<V, E> {
        return requireDirectedOrUndirected(graph, GRAPH_MUST_BE_DIRECTED_OR_UNDIRECTED)
    }

    public static func requireWeighted(graph: Graph<V, E>): Graph<V, E> {
        if (!graph.getType().isWeighted()) {
            throw IllegalArgumentException(GRAPH_MUST_BE_WEIGHTED)
        }
        return graph
    }

    // 原版的isconnected涉及ConnectivityInspector类，GraphListener类等
    // 这里只写了一个简单的isconnected方法，只能用于无向图。
    public static func isConnectedUnDirected(graph: Graph<V, E>): Bool{
        if(!graph.getType().isUndirected()){
            throw IllegalArgumentException(GRAPH_MUST_BE_UNDIRECTED)
        }

        let vertices = graph.vertexSet()

        if(vertices.size  ==  0){
            return true
        }
        if(vertices.size == 1){
            return true
        }

        let queue = LinkedList<V>()
        let visited = HashSet<V>()

        let start: V = vertices.iterator().next().getOrThrow()
        queue.append(start)
        visited.put(start)

        while(!(queue.size == 0)){
            let current: V = queue.popFirst().getOrThrow()

            for(edge in graph.edgesOf(current)){
                let source = graph.getEdgeSource(edge)
                let target = graph.getEdgeTarget(edge)

                let neighbor = if(source == current){
                    target
                }else{
                    source
                }

                if(!visited.contains(neighbor)){
                    visited.put(neighbor)
                    queue.append(neighbor)
                }
            }
        }

        return visited.size == vertices.size
    }

    public static func isTree(graph: Graph<V, E>): Bool{
        if(!graph.getType().isUndirected()){
            throw IllegalArgumentException(GRAPH_MUST_BE_UNDIRECTED)
        }

        return(graph.edgeSet().size == (graph.vertexSet().size - 1)) && isConnectedUnDirected(graph)
    }
    // TODO 函数：GraphListener、isConnected、其他图生成器相关方法等
}
