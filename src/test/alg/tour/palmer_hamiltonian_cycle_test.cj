package cjgrapht.test.alg.tour

import bandaid.collection.array_list.*
import std.collection.*
import std.random.*
import std.unittest.*
import std.unittest.testmacro.*
import cjgrapht.alg.interfaces.*
import cjgrapht.alg.tour.*
import cjgrapht.graph.*

@Test
public class PalmerHamiltonianCycleTest {
    @TestCase
    public func testSmallGraph() {
        let graph = SimpleGraph<String, DefaultEdge<String>>({=> DefaultEdge<String>()})

        graph.addVertex("A")
        graph.addVertex("B")
        graph.addVertex("C")
        graph.addVertex("D")

        graph.addEdge("A", "B")
        graph.addEdge("A", "C")

        graph.addEdge("B", "D")
        graph.addEdge("C", "D")

        let tour = PalmerHamiltonianCycle<String, DefaultEdge<String>>().getTour(graph).getOrThrow()
        assertHamiltonian(graph, tour)
    }

    @TestCase
    public func testLineGraph() {
        @ExpectThrows[Exception]({
            let graph = SimpleGraph<Int64, DefaultEdge<String>>({=> DefaultEdge<String>()})
        
            for (i in 0..10) {
                graph.addVertex(i)
            }

            for (i in 0..10) {
                graph.addEdge(i, (i + 1)%10)
            }

            let tour = PalmerHamiltonianCycle<Int64, DefaultEdge<String>>().getTour(graph).getOrThrow()

            assertHamiltonian(graph, tour)
        })
    }

    private func testRandomGraphs(random: Random) {
        let numTests = 500
        for (_ in 0..numTests) {
            let graph = SimpleGraph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
            let n = 3 + random.nextInt64(150)

            for (i in 0..n) {
                graph.addVertex(i)
            }

            let vertexList = ArrayList<Int64>(graph.vertexSet())
            while (!GraphTests.hasOreProperty(graph)) {
                shuffle(vertexList, random)

                var flag = false
                for (i in 0..vertexList.size) {
                    if (flag) {
                        break
                    }
                    for (j in i + 1..vertexList.size) {
                        if (flag) {
                            break
                        }
                        let u = vertexList[i]
                        let v = vertexList[j]

                        if (!(graph.containsEdge(u, v)) && (graph.degreeOf(u) + graph.degreeOf(v) < n)) {
                            graph.addEdge(u, v)
                            flag = true
                        }
                    }
                }
            }

            let tour = PalmerHamiltonianCycle<Int64, DefaultEdge<Int64>>().getTour(graph).getOrThrow()
            assertHamiltonian(graph, tour)
        }
    }

    @TestCase
    // @Tag("slow")
    public func testRandomGraphs() {
        testRandomGraphs(Random(0xC0FFEE))
    }

    private func testRandomGraphs2(random: Random) {
        let numTests = 500
        for (_ in 0..numTests) {
            let graph = SimpleGraph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})

            let n = 3 + random.nextInt64(150)
            for (i in 0..n) {
                graph.addVertex(i)
            }

            let vertexList = ArrayList<Int64>(graph.vertexSet())
            var changed: Bool

            do {
                changed = false
                shuffle(vertexList, random)
                var flag = false
                for (v in vertexList) {
                    if (graph.degreeOf(v) < (n + 1) / 2 && !flag) {
                        for (u in vertexList) {
                            if (u != v && !flag && !graph.containsEdge(u, v)) {
                                graph.addEdge(u, v)
                                flag = true
                                changed = true
                            }
                        }
                    }
                }
            } while (changed)

            let tour = PalmerHamiltonianCycle<Int64, DefaultEdge<Int64>>().getTour(graph).getOrThrow()

            assertHamiltonian(graph, tour)
        }
    }

    @TestCase
    // @Tag("slow")
    public func testRandomGraphs2FixedSeed() {
        testRandomGraphs2(Random(0xBEEF))
    }

    private static let bigGraph = SimpleGraph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})

    // do not use before all
    public static func generateBigGraph() {
        let random = Random(0xC0FFEE)
        let n = 1000

        for (i in 0..n) {
            bigGraph.addVertex(i)
        }

        let vertexList = ArrayList<Int64>(bigGraph.vertexSet())

        while (!GraphTests.hasOreProperty(bigGraph)) {
            shuffle(vertexList, random)

            var flag = false
            for (i in 0..vertexList.size) {
                for (j in i + 1..vertexList.size) {
                    let u = vertexList[i]
                    let v = vertexList[j]

                    if (!bigGraph.containsEdge(u, v) && bigGraph.degreeOf(u) + bigGraph.degreeOf(v) < n) {
                        bigGraph.addEdge(u, v)
                        flag = true
                        break
                    }
                }
                if (flag) {
                    break
                }
            }
        }

        @Expect(GraphTests.hasOreProperty(bigGraph))
    }

    @TestCase
    // @Tag("slow")
    public func testBigGraph() {
        generateBigGraph()
        let tour = PalmerHamiltonianCycle<Int64, DefaultEdge<Int64>>().getTour(bigGraph).getOrThrow()

        assertHamiltonian(bigGraph, tour)
    }

    static func assertHamiltonian<V, E>(g: Graph<V, E>, path: GraphPath<V, E>) where E <: Equatable<E> & ToString & Hashable,
        V <: Equatable<V> & ToString & Hashable {
        let tourVertices = path.getVertexList();
        let tourEdges = path.getEdgeList();

        // check tour length, beginning and end of the tour
        @Expect(path.getStartVertex(),path.getEndVertex())
        @Expect(path.getStartVertex(),tourVertices[0])
        if (g.vertexSet().size == 1) {
            @Expect(tourEdges.isEmpty())
            @Expect(path.getWeight(),0.0)
            return
        }

        @Expect(g.vertexSet().size, tourVertices.size-1)
        @Expect(g.vertexSet().size, tourEdges.size)

        // check tour with edges
        var weight = 0.0
        var v = path.getStartVertex().getOrThrow()
        let visited = HashSet<V>()
        for (e in tourEdges) {
            v = Graphs.getOppositeVertex(g, e, v)
            @Expect(visited.put(v))
            weight += g.getEdgeWeight(e)
        }
        @Expect(path.getWeight(),weight)
        @Expect(visited.size, g.vertexSet().size)

        // check tour with vertices
        visited.clear()
        let vIt = tourVertices.iterator()
        let start = vIt.next().getOrThrow()
        visited.put(start)
        var current = vIt.next()
        while (current.isSome()) {
            let next_element = vIt.next()
            if (next_element.isNone()) {
                @Expect(current.getOrThrow(),start)
            } else {
                visited.put(current.getOrThrow())
            }
            current = next_element
        }
        @Expect(visited.size, g.vertexSet().size)
    }
}
