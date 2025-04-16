package cjgrapht.util

import std.collection.*
import std.math

public class WeightCombiner {
    public let combine: (a: Float64, b: Float64) -> Float64

    private init(combine: (a: Float64, b: Float64) -> Float64) {
        this.combine = combine
    }

    public static let SUM: WeightCombiner = WeightCombiner({a, b => a + b})

    public static let MULT: WeightCombiner = WeightCombiner({a, b => a * b})

    public static let MIN: WeightCombiner = WeightCombiner({a, b => math.min(a, b)})

    public static let MAX: WeightCombiner = WeightCombiner({a, b => math.max(a, b)})

    public static let FIRST: WeightCombiner = WeightCombiner({a, _ => a})

    public static let SECOND: WeightCombiner = WeightCombiner({_, b => b})
}