package cjgrapht.util

import std.collection.*

public class HashArrayList<T> <: Equatable<HashArrayList<T>> & ToString & Hashable where T <: Hashable & ToString & Equatable<T> {
    public var arr: ArrayList<T>

    public HashArrayList(arr: ArrayList<T>) {
        this.arr = arr
    }

    public func hashCode(): Int64 {
        var hasher = DefaultHasher()

        for (t in arr) {
            hasher.write(t.hashCode())
        }

        return hasher.finish()
    }

    public operator func ==(rhs: HashArrayList<T>): Bool {
        if (arr.size != rhs.arr.size) {
            return false
        }

        var i = 0

        while (i < arr.size) {
            if (arr[i] != rhs.arr[i]) {
                return false
            }
        }

        return true
    }

    public operator func !=(rhs: HashArrayList<T>): Bool {
        !(this == rhs)
    }

    public func toString(): String {
        return arr.toString()
    }
}
