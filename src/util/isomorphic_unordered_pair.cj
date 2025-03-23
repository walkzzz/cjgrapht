package cjgrapht.util

public class IsomorphicUnorderedPair<T> <: IsomorphicPair<T> & Equatable<IsomorphicUnorderedPair<T>> where T <: Equatable<T> & Hashable {
    public IsomorphicUnorderedPair(first: T, second: T) {
        super(first, second)
    }

    public operator func ==(rhs: IsomorphicUnorderedPair<T>): Bool {
        return (first == rhs.first && second == rhs.second) || (first == rhs.second && second == rhs.first)
    }

    public operator func !=(rhs: IsomorphicUnorderedPair<T>): Bool {
        return !(this == rhs)
    }

    public override func hashCode(): Int64 {
        let hash1 = first.hashCode()
        let hash2 = second.hashCode()
        return if (hash1 > hash2) {
            (hash1 * 31) ^ hash2
        } else {
            hash1 ^ (hash2 * 31)
        }
    }
}
