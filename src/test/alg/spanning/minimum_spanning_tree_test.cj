package cjgrapht.test.alg.spanning

import cjgrapht.graph.*
import cjgrapht.alg.interfaces.*
import std.unittest.*
import std.unittest.testmacro.*

abstract sealed class MinimumSpanningTreeTest {
    public func createSolver(network: Graph<Int64, DefaultWeightedEdge<Int64>>): SpanningTreeAlgorithm<DefaultWeightedEdge<Int64>>
}
