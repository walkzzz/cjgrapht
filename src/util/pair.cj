package cjgrapht.util

public open class Pair<A, B> <: Equatable<Pair<A, B>> & Hashable where A <: Equatable<A> & Hashable,
    B <: Equatable<B> & Hashable {
    public Pair(let first: A, let second: B) {}

    public open operator func ==(rhs: Pair<A, B>): Bool {
        return first == rhs.first && second == rhs.second
    }

    public open operator func !=(rhs: Pair<A, B>): Bool {
        return !(this == rhs)
    }

    public open func hashCode(): Int64 {
        var hasher = DefaultHasher()
        hasher.write(first.hashCode())
        hasher.write(second.hashCode())
        return hasher.finish()
    }
}
