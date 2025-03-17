package cjgrapht.test.alg.matching

import std.unittest.*
import std.unittest.testmacro.*
import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import std.collection.*

abstract sealed class ApproximateWeightedMatchingTest {
    public func getApproximationAlgorithm(graph: Graph<Int64, DefaultWeightedEdge<String>>): MatchingAlgorithm<Int64,
        DefaultWeightedEdge<String>>
}
