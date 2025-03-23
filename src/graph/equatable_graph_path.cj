package cjgrapht.graph

import std.collection.*

public class EquatableGraphPath<V, E> <: Equatable<EquatableGraphPath<V, E>> & Hashable where E <: Equatable<E> & ToString,
    V <: Equatable<V> & Hashable & ToString {
    public let graphPath: GraphPath<V, E>

    public EquatableGraphPath(graphPath: GraphPath<V, E>) {
        this.graphPath = graphPath
    }

    public func hashCode(): Int64 {
        var hasher = DefaultHasher()

        let hash1 = this.graphPath.getStartVertex()
        let hash2 = this.graphPath.getEndVertex()

        hasher.write(hash1.hashCode())
        hasher.write(hash2.hashCode())
        return hasher.finish()
    }

    public operator func ==(rhs: EquatableGraphPath<V, E>): Bool {
        if (refEq(this, rhs)) {
            return true
        }

        if (this.graphPath.getStartVertex() != rhs.graphPath.getStartVertex() || this.graphPath.getEndVertex() !=
            rhs.graphPath.getEndVertex()) {
            return false;
        }

        if (this.graphPath.getVertexList() == rhs.graphPath.getVertexList() && this.graphPath.getEdgeList() ==
            rhs.graphPath.getEdgeList()) {
            return true
        }

        if (this.graphPath.getEdgeList().isEmpty() && !rhs.graphPath.getGraph().getType().isAllowingMultipleEdges()) {
            return this.graphPath.getVertexList() == rhs.graphPath.getVertexList()
        } else {
            return this.graphPath.getEdgeList() == rhs.graphPath.getEdgeList();
        }
    }

    public operator func !=(rhs: EquatableGraphPath<V, E>): Bool {
        !(this == rhs)
    }
}
