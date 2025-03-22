package cjgrapht.alg.shortestpath

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import std.collection.*

public interface MultiObjectiveSingleSourcePaths<V, E> where V <: Equatable<V> & Hashable & ToString,
    E <: Equatable<E> & ToString & Hashable {
    func getGraph(): Graph<V, E>

    func getSourceVertex(): V

    func getPaths(sink: V): ArrayList<GraphPath<V, E>>

}

public class ListMuListMultiObjectiveSingleSourcePathsImpl<V, E> <: MultiObjectiveSingleSourcePaths<V, E> where V <: Equatable<V> & Hashable & ToString,
    E <: Equatable<E> & Hashable & ToString {
    protected let graph: Graph<V, E>
    protected let source: V
    protected let paths: Map<V, ArrayList<GraphPath<V, E>>>

    public init(graph: Graph<V, E>, source: V, paths: Map<V, ArrayList<GraphPath<V, E>>>) {
        this.graph = graph
        this.source = source
        this.paths = paths
    }

    public override func getGraph(): Graph<V, E> {
        return graph;
    }

    public override func getSourceVertex(): V {
        return source;
    }
    
    public override func getPaths(targetVertex: V): ArrayList<GraphPath<V, E>> {
        let p = paths.get(targetVertex);
        if (p.isNone()) {
            if (source == targetVertex) {
                let res = GraphWalk.singletonWalk(graph, source, Float64(0));
                return ArrayList<GraphPath<V, E>>([res]);
            } else {
                return ArrayList<GraphPath<V, E>>(0);
            }
        } else {
            return p.getOrThrow();
        }
    }
}
