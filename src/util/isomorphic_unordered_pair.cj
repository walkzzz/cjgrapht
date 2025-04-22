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
        var hasher = DefaultHasher()
        let hash1 = first.hashCode()
        let hash2 = second.hashCode()
        if (hash1 > hash2) {
            hasher.write(hash1)
            hasher.write(hash2)
        } else {
            hasher.write(hash2)
            hasher.write(hash1)
        }
        return hasher.finish()
    }

    public static func of(first: T, second: T): IsomorphicUnorderedPair<T> {
        return IsomorphicUnorderedPair<T>(first, second)
    }
}
