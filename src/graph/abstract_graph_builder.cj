package cjgrapht.graph

import std.collection.*

public abstract class AbstractGraphBuilder<V, E, G, B> where B <: AbstractGraphBuilder<V, E, G, B>, G <: Graph<V, E>,
    E <: Equatable<E> & ToString & Hashable, V <: Equatable<V> & ToString & Hashable {
    protected let graph: G

    public AbstractGraphBuilder(baseGraph: G) {
        this.graph = baseGraph
    }

    protected func self(): B

    public func addVertex(vertex: V): B {
        this.graph.addVertex(vertex);
        return this.self();
    }

    public func addVertices(vertices: Array<V>): B {
        for (vertex in vertices) {
            this.addVertex(vertex);
        }
        return this.self();
    }

    public func addEdge(source: V, target: V): B {
        Graphs.addEdgeWithVertices(this.graph, source, target);
        return this.self();
    }

    public func addEdge(source: V, target: V, edge: E): B {
        this.addVertex(source);
        this.addVertex(target);
        this.graph.addEdge(source, target, edge);
        return this.self();
    }

    public func addEdgeChain(first: V, second: V, rest: Array<V>): B {
        this.addEdge(first, second);
        var last: V = second;
        for (vertex in rest) {
            this.addEdge(last, vertex);
            last = vertex
        }
        return this.self();
    }

    public func addGraph(sourceGraph: Graph<V, E>): B {
        Graphs.addGraph(this.graph, sourceGraph);
        return this.self();
    }

    public func removeVertex(vertex: V): B {
        this.graph.removeVertex(vertex);
        return this.self();
    }

    public func removeVertices(vertices: Array<V>): B {
        for (vertex in vertices) {
            this.removeVertex(vertex);
        }
        return this.self();
    }

    public func removeEdge(source: V, target: V): B {
        this.graph.removeEdge(source, target);
        return this.self();
    }

    public func removeEdge(edge: E): B {
        this.graph.removeEdge(edge);
        return this.self();
    }

    public func addEdge(source: V, target: V, weight: Float64): B {
        Graphs.addEdgeWithVertices(this.graph, source, target, weight);
        return this.self();
    }

    public func addEdge(source: V, target: V, edge: E, weight: Float64): B {
        this.addEdge(source, target, edge); // adds vertices if needed
        this.graph.setEdgeWeight(edge, weight);
        return this.self();
    }

    public func build(): G {
        return this.graph;
    }

    public func buildAsUnmodifiable(): Graph<V, E> {
        return AsUnmodifiableGraph<V, E>(this.graph);
    }
}
