package cjgrapht.util

public class UnorderedPair<T> <: Equatable<UnorderedPair<T>> & Hashable where T <: Equatable<T> & Hashable {
    public UnorderedPair(let first: T, let second: T) {
    }

    public operator func ==(rhs: UnorderedPair<T>): Bool {
        return (first == rhs.first && second == rhs.second) || (first == rhs.second && second == rhs.first)
    }

    public operator func !=(rhs: UnorderedPair<T>): Bool {
        return !(this == rhs)
    }

    public func hashCode(): Int64 {
        let mod: Int64 = 2147483647
        let firstHash = first.hashCode()
        let secondHash = second.hashCode()

        return firstHash % mod + secondHash % mod
    }

    public static func of(a: T, b: T): UnorderedPair<T> {
        return UnorderedPair<T>(a, b);
    }
}
