package cjgrapht.util

public open class IsomorphicPair<T> <: Equatable<IsomorphicPair<T>> & Hashable where T <: Equatable<T> & Hashable {
    public IsomorphicPair(public let first: T, public let second: T) {}

    public operator func ==(rhs: IsomorphicPair<T>): Bool {
        return first == rhs.first && second == rhs.second
    }

    public operator func !=(rhs: IsomorphicPair<T>): Bool {
        return !(this == rhs)
    }

    public open func hashCode(): Int64 {
        var hasher = DefaultHasher()
        hasher.write(first.hashCode())
        hasher.write(second.hashCode())
        return hasher.finish()
    }
}
