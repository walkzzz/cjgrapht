package cjgrapht.graph

public class DefaultWeightedEdge<V> <: IntrusiveWeightedEdge<V> & ToString & Equatable<DefaultWeightedEdge<V>> & Hashable where V <: Equatable<V> & ToString & Hashable {
    protected func getSource(): V {
        if (source.isNone()) {
            throw IllegalStateException("source not assigned")
        }

        return source.getOrThrow()
    }

    protected func getTarget(): V {
        if (target.isNone()) {
            throw IllegalStateException("target not assigned")
        }

        return target.getOrThrow()
    }

    protected func getWeight(): Float64 {
        return weight;
    }

    public func toString(): String {
        return "(${source} : ${target})"
    }

    public operator func ==(other: DefaultWeightedEdge<V>): Bool {
        return refEq(this, other)
    }

    public operator func !=(other: DefaultWeightedEdge<V>): Bool {
        return !(this == other)
    }

    public func hashCode(): Int64 {
        var hasher = DefaultHasher()
        hasher.write(source.hashCode())
        hasher.write(target.hashCode())
        return hasher.finish()
    }
}
