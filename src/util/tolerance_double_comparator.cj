package cjgrapht.util

import std.math.*

// TODO move to alg/util
public class ToleranceDoubleComparator {
    public static const DEFAULT_EPSILON: Float64 = 1e-9

    public let epsion: Float64

    public init() {
        this(DEFAULT_EPSILON)
    }

    public ToleranceDoubleComparator(epsion: Float64) {
        if (epsion <= 0.0) {
            throw Exception("Tolerance must be positive")
        }
        this.epsion = epsion
    }

    public func compare(o1: Float64, o2: Float64): Int64 {
        if (abs(o1 - o2) < epsion) {
            return 0
        } else if (o1 < o2) {
            return -1
        } else {
            return 1
        }
    }
}
