package cjgrapht.util

import std.math.*
import std.random.*

// TODO move to alg/util
public class AliasMethodSampler {
    private let rng: Random
    private let comparator: ToleranceDoubleComparator
    private let prob: Array<Float64>
    private let alias: Array<Int64>

    public init(p: Array<Float64>) {
        this(p, Random(), ToleranceDoubleComparator.DEFAULT_EPSILON)
    }

    public init(p: Array<Float64>, seed: UInt64) {
        this(p, Random(seed), ToleranceDoubleComparator.DEFAULT_EPSILON)
    }

    public init(p: Array<Float64>, rng: Random) {
        this(p, rng, ToleranceDoubleComparator.DEFAULT_EPSILON)
    }

    public AliasMethodSampler(p: Array<Float64>, rng: Random, epsilon: Float64) {
        this.rng = rng
        this.comparator = ToleranceDoubleComparator(epsilon)

        if (p.size < 1 || p.isEmpty()) {
            throw IllegalArgumentException("Probabilities cannot be empty")
        }

        var sum: Float64 = 0.0
        for (i in 0..p.size) {
            if (comparator.compare(p[i], 0.0) < 0) {
                throw IllegalArgumentException("Non valid probability distribution")
            }
            sum += p[i]
        }

        if (comparator.compare(sum, 1.0) != 0) {
            throw IllegalArgumentException("Non valid probability distribution")
        }

        let n : Int64= p.size
        let large: Array<Int64> = Array<Int64>(n, item: 0)
        let small: Array<Int64> = Array<Int64>(n, item: 0)
        let threshold: Float64 = 1.0 / Float64(n)
        
        var l: Int64 = 0
        var s: Int64 = 0
        for (j in 0..n) {
            if (comparator.compare(p[j], threshold) > 0) {
                large[l] = j
                l++
            } else {
                small[s] = j
                s++
            }
        }

        this.prob = Array<Float64>(n, item: 0.0)
        this.alias = Array<Int64>(n, item: 0)

        while (s != 0 && l != 0) {
            s -= 1
            let j = small[s]
            l -= 1
            let k = large[l]

            prob[j] = Float64(n) * p[j]
            alias[j] = k
            p[k] += p[j] - threshold
            if (comparator.compare(p[k], threshold) > 0) {
                large[l] = k
                l++
            } else {
                small[s] = k
                s++
            }
        }

        while (s > 0) {
            s -= 1
            prob[small[s]] = 1.0
        }

        while (l > 0) {
            l -= 1
            prob[large[l]] = 1.0
        }
    }

    //Sample a value from the distribution
    public func next(): Int64 {
        let u: Float64 = rng.nextFloat64() * Float64(prob.size)
        let j: Int64 = Int64(floor(u))

        if (comparator.compare(u - Float64(j), prob[j]) <= 0) {
            return j
        } else {
            return alias[j]
        }
    }
}
