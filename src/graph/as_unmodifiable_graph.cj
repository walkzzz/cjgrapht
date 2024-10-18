package cjgrapht.graph

import std.collection.*

public class AsUnmodifiableGraph<V, E> <: GraphDelegator<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    private static let UNMODIFIABLE = "this graph is unmodifiable"

    public AsUnmodifiableGraph(g: Graph<V, E>) {
        super(g)
    }

    public override func addEdge(_: V, _: V): ?E {
        throw UnsupportedException(UNMODIFIABLE)
    }

    public override func addEdge(_: V, _: V, _: E): Bool {
        throw UnsupportedException(UNMODIFIABLE)
    }

    public override func addVertex(): ?V {
        throw UnsupportedException(UNMODIFIABLE)
    }

    public override func addVertex(_: V): Bool {
        throw UnsupportedException(UNMODIFIABLE)
    }

    public override func removeAllEdges(_: Collection<E>): Bool {
        throw UnsupportedException(UNMODIFIABLE)
    }

    public override func removeAllEdges(_: V, _: V): ?Set<E> {
        throw UnsupportedException(UNMODIFIABLE)
    }

    public override func removeAllVertices(_: Collection<V>): Bool {
        throw UnsupportedException(UNMODIFIABLE)
    }

    public override func removeEdge(_: E): Bool {
        throw UnsupportedException(UNMODIFIABLE)
    }

    public override func removeEdge(_: V, _: V): ?E {
        throw UnsupportedException(UNMODIFIABLE)
    }

    public override func removeVertex(_: V): Bool {
        throw UnsupportedException(UNMODIFIABLE)
    }

    public override func getType(): GraphType {
        return super.getType().asUnmodifiable()
    }

    public override func setEdgeWeight(_: E, _: Float64) {
        throw UnsupportedException(UNMODIFIABLE);
    }

    public override func setEdgeWeight(_: V, _: V, _: Float64) {
        throw UnsupportedException(UNMODIFIABLE);
    }
}
