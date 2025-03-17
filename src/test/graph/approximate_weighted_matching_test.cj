package cjgrapht.test.graph

import std.unittest.*
import std.unittest.testmacro.*
import cjgrapht.graph.*
import std.collection.*

abstract sealed class ApproximateWeightedMatchingTest {
    public func getApproximationAlgorithm(graph: Graph<Int64, DefaultWeightedEdge<String>>): MatchingAlgorithm<Int64,
        DefaultWeightedEdge<String>>
}
