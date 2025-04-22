package cjgrapht.test.alg.matching

import cjgrapht.generate.*
import cjgrapht.graph.*
import cjgrapht.alg.matching.*
import std.unittest.*
import std.unittest.testmacro.*
import std.collection.*

@Test
public class GreedyMaximumCardinalityMatchingTest {
    @TestCase
    public func testRandomGraphs() {
        let generator = GnmRandomGraphGenerator<Int64, DefaultEdge<Int64>>(200, 120);
        let graph = SimpleGraph<Int64, DefaultEdge<Int64>>(SupplierUtil<Int64>.createIntegerSupplier(),
            SupplierUtil<Int64>.DEFAULT_EDGE_SUPPLIER, false);

        for (_ in 0..100) {
            generator.generateGraph(graph);
            let matcher = GreedyMaximumCardinalityMatching<Int64, DefaultEdge<Int64>>(graph, false);
            let m = matcher.getMatching();

            let matched = HashSet<Int64>();
            var weight = 0.0;
            for (e in m.getEdges()) {
                let source = graph.getEdgeSource(e);
                let target = graph.getEdgeTarget(e);
                if (matched.contains(source)) {
                    // this shuold not happen
                    let _ = @ExpectThrows[Exception](throw Exception("vertex is incident to multiple matches in the matching"))
                }
                matched.put(source);
                if (matched.contains(target)) {
                    // this shuold not happen
                    let _ = @ExpectThrows[Exception](throw Exception("vertex is incident to multiple matches in the matching"))
                }
                matched.put(target);
                weight += graph.getEdgeWeight(e)
            }
            @Expect(m.getWeight(), weight)
        }
    }

    @TestCase
    public func testRandomGraphs2() {
        let generator = GnmRandomGraphGenerator<Int64, DefaultEdge<Int64>>(200, 120);
        let graph = SimpleGraph<Int64, DefaultEdge<Int64>>(SupplierUtil<Int64>.createIntegerSupplier(),
            SupplierUtil<Int64>.DEFAULT_EDGE_SUPPLIER, false);

        for (_ in 0..5) {
            generator.generateGraph(graph);
            let matcher = GreedyMaximumCardinalityMatching<Int64, DefaultEdge<Int64>>(graph, true);
            let m = matcher.getMatching();

            let matched = HashSet<Int64>();
            var weight = 0.0;
            for (e in m.getEdges()) {
                let source = graph.getEdgeSource(e);
                let target = graph.getEdgeTarget(e);
                if (matched.contains(source)) {
                    // this shuold not happen
                    let _ = @ExpectThrows[Exception](throw Exception("vertex is incident to multiple matches in the matching"))
                }
                matched.put(source);
                if (matched.contains(target)) {
                    // this shuold not happen
                    let _ = @ExpectThrows[Exception](throw Exception("vertex is incident to multiple matches in the matching"))
                }
                matched.put(target);
                weight += graph.getEdgeWeight(e)
            }
            @Expect(m.getWeight(), weight)
        }
    }
}
