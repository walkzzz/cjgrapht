package cjgrapht.util

public class Pair<A, B> <: Equatable<Pair<A, B>> & Hashable where A <: Equatable<A> & Hashable,
    B <: Equatable<B> & Hashable {
    public Pair(let first: A, let second: B) {}

    public operator func ==(rhs: Pair<A, B>): Bool {
        return first == rhs.first && second == rhs.second
    }

    public operator func !=(rhs: Pair<A, B>): Bool {
        return !(this == rhs)
    }

    public func hashCode(): Int64 {
        var hasher = DefaultHasher()
        hasher.write(first.hashCode())
        hasher.write(second.hashCode())
        return hasher.finish()
    }
}
