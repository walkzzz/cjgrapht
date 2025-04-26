package cjgrapht.test.alg.partition

import cjgrapht.alg.*
import cjgrapht.alg.partition.*
import cjgrapht.generate.*
import cjgrapht.graph.*
import cjgrapht.util.*
import std.collection.*
import std.random.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class BipartitePartitoningTest {
    @TestCase
    func testBipartite10(): Unit {
        let g: Graph<Int, DefaultEdge<String>> = Pseudograph<Int, DefaultEdge<String>>({=> DefaultEdge<String>()})
        @Assert(AlgorithmTests.isBipartite(g),true)
        g.addVertex(1)
        @Assert(AlgorithmTests.isBipartite(g),true)
        g.addVertex(2)
        @Assert(AlgorithmTests.isBipartite(g),true)
        g.addEdge(1, 2)
        @Assert(AlgorithmTests.isBipartite(g),true)
        g.addVertex(3)
        @Assert(AlgorithmTests.isBipartite(g),true)
        g.addEdge(2, 3)
        @Assert(AlgorithmTests.isBipartite(g),true)
        g.addEdge(3, 1)
        @Assert(AlgorithmTests.isBipartite(g),false)
    }

    @TestCase
    func testBipartite20(): Unit {
        let g: Graph<Int, DefaultEdge<String>> = Pseudograph<Int, DefaultEdge<String>>({=> DefaultEdge<String>()})
        for (i in 0..100) {
            g.addVertex(i)
            if (i > 0) {
                g.addEdge(i, i - 1)
            }
        }
        g.addEdge(99, 0)
        @Assert(AlgorithmTests.isBipartite(g),true)
    }

    @TestCase
    func testBipartite30(): Unit {
        let g: Graph<Int, DefaultEdge<String>> = Pseudograph<Int, DefaultEdge<String>>({=> DefaultEdge<String>()})
        for (i in 0..101) {
            g.addVertex(i)
            if (i > 0) {
                g.addEdge(i, i - 1)
            }
        }
        g.addEdge(100, 0)
        @Assert(AlgorithmTests.isBipartite(g), false)
    }

    @TestCase
    func testBipartite40(): Unit {
        let g: Graph<Int, DefaultEdge<String>> = Pseudograph<Int, DefaultEdge<String>>({=> DefaultEdge<String>()})
        for (i in 0..101) {
            g.addVertex(i)
            if (i > 0) {
                g.addEdge(i, i - 1)
            }
        }
        g.addEdge(100, 0)
        @Assert(AlgorithmTests.isBipartite(g), false)
    }

    //TODO: 未实现GraphTestsUtils
    // @TestCase
    // func testRandomIsBipartite():Unit{
    //     let generator:GnmRandomGraphGenerator<Int, DefaultEdge<String>> = GnmRandomGraphGenerator<Int, DefaultEdge<String>>(10, 10, 1)

    //     for(i in 0..100){
    //         let g:Graph<Int, DefaultEdge<String>> = GraphTestsUtils.createPseudograph()
    //         generator.generateGraph(g)
    //         @Assert(MaximumWeightBipartiteMatching.isBipartite(g),true)
    //     }
    // }

    @TestCase
    func testIsBipartitePartition(): Unit {
        let gList: ArrayList<Graph<Int, DefaultEdge<String>>> = ArrayList<Graph<Int, DefaultEdge<String>>>()
        gList.append(Pseudograph<Int, DefaultEdge<String>>({=> DefaultEdge<String>()}))
        gList.append(DirectedPseudograph<Int, DefaultEdge<String>>({=> DefaultEdge<String>()}))

        for (g in gList) {
            Graphs.addAllVertices(g, [1, 2, 3, 4])
            var a: Set<Int> = HashSet<Int>([1, 2])
            var b: Set<Int> = HashSet<Int>([3, 4])
            g.addEdge(1, 3)
            g.addEdge(1, 4)
            g.addEdge(1, 3)
            g.addEdge(2, 3)
            g.addEdge(2, 4)
            g.addEdge(4, 1)
            g.addEdge(3, 1)
            @Assert(AlgorithmTests.isBipartitePartition(g, a, b), true)
            a.remove(1)
            @Assert(AlgorithmTests.isBipartitePartition(g, a, b), false)
            a.put(1)
            @Assert(AlgorithmTests.isBipartitePartition(g, a, b), true)

            let e11Opt: ?DefaultEdge<String> = g.getEdge(1, 1)
            if (e11Opt != None) {
                let e11: DefaultEdge<String> = e11Opt.getOrThrow()
                @Assert(AlgorithmTests.isBipartitePartition(g, a, b), false)
                g.removeEdge(e11)
                @Assert(AlgorithmTests.isBipartitePartition(g, a, b), true)
            }
            let e44Opt: ?DefaultEdge<String> = g.getEdge(4, 4)
            if (e44Opt != None) {
                let e44: DefaultEdge<String> = e44Opt.getOrThrow()
                @Assert(AlgorithmTests.isBipartitePartition(g, a, b), false)
                g.removeEdge(e44)
                @Assert(AlgorithmTests.isBipartitePartition(g, a, b), true)
                g.addEdge(4, 3)
                @Assert(AlgorithmTests.isBipartitePartition(g, a, b), false)
            } 
        }
    }

    @TestCase
    func testEmptyGraph(): Unit {
        let graph: Graph<Int, DefaultEdge<String>> = SimpleGraph<Int, DefaultEdge<String>>(
            SupplierUtil<Int>.createIntegerSupplier(), SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        let finder: BipartitePartitioning<Int, DefaultEdge<String>> = BipartitePartitioning<Int, DefaultEdge<String>>(graph)
        @Assert(finder.isBipartite(), true)
        @Assert(finder.isValidPartitioning(finder.getPartitioning().getOrThrow()), true)
    }

    // TODO: ComplementGraphGenerator少一个(Int, Int)构造器
    // @TestCase
    // func testBipartite():Unit{
    //     var random:Random = Random(0x88)

    //     for(i in 0..100){
    //        let graph:Graph<Int, DefaultEdge<String>> = SimpleGraph<Int, DefaultEdge<String>>(
    //             SupplierUtil.createIntegerSupplier<Int>(), SupplierUtil.DEFAULT_EDGE_SUPPLIER<DefaultEdge<String>>(), false)

    //        let generator:ComplementGraphGenerator<Int, DefaultEdge<String>> = ComplementGraphGenerator<Int, DefaultEdge<String>>(1 + random.nextInt64(100), 1 + random.nextInt64(200))
    //        generator.generateGraph(graph)

    //        let finder:BipartitePartitioning<Int, DefaultEdge<String>> = BipartitePartitioning<Int, DefaultEdge<String>>(graph)
    //        @Assert(finder.isBipartite(), true)
    //        @Assert(finder.isValidPartitioning(finder.getPartitioning().getOrThrow()), true)
    //     }
    // }
    
    @TestCase
    public func testBipartite2(): Unit {
        let random = Random(0x88)

        for (_ in 0..100) {
            let graph: Graph<Int, DefaultEdge<String>> = SimpleGraph<Int, DefaultEdge<String>>(
                SupplierUtil<Int>.createIntegerSupplier(), SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
            let n1: Int = 1 + random.nextInt64(100)
            let n2: Int = 1 + random.nextInt64(200)
            let m: Int = 4 * n1 * n2 / 10
            let generator: GnmRandomBipartiteGraphGenerator<Int, DefaultEdge<String>> = GnmRandomBipartiteGraphGenerator<Int, DefaultEdge<String>>(n1, n2, m)
            generator.generateGraph(graph)
            let finder: BipartitePartitioning<Int, DefaultEdge<String>> = BipartitePartitioning<Int, DefaultEdge<String>>(graph)
            @Assert(finder.isBipartite(), true)
            @Assert(finder.isValidPartitioning(finder.getPartitioning().getOrThrow()), true)
        }
    }

    @TestCase
    func testStarGraph(): Unit {        
        let graph: Graph<Int, DefaultEdge<String>> = SimpleGraph<Int, DefaultEdge<String>>(
            SupplierUtil<Int>.createIntegerSupplier(), SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        let generator: StarGraphGenerator<Int, DefaultEdge<String>> = StarGraphGenerator<Int, DefaultEdge<String>>(100)
        generator.generateGraph(graph)
        let finder: BipartitePartitioning<Int, DefaultEdge<String>> = BipartitePartitioning<Int, DefaultEdge<String>>(graph)
        @Assert(finder.isBipartite(), true)
        @Assert(finder.isValidPartitioning(finder.getPartitioning().getOrThrow()), true)
    }

    @TestCase
    func testForest(): Unit {
        var random: Random = Random(0x88)
        for (_ in 0..100) {
            let graph: Graph<Int, DefaultEdge<String>> = SimpleGraph<Int, DefaultEdge<String>>(
                SupplierUtil<Int>.createIntegerSupplier(), SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
            let t: Int = 10 + random.nextInt64(50)
            let n: Int = 100 + random.nextInt64(200)
            let generator: BarabasiAlbertForestGenerator<Int, DefaultEdge<String>> = BarabasiAlbertForestGenerator<Int, DefaultEdge<String>>(t, n)
            generator.generateGraph(graph)
            let finder: BipartitePartitioning<Int, DefaultEdge<String>> = BipartitePartitioning<Int, DefaultEdge<String>>(graph)
            @Assert(finder.isBipartite(), true)
            @Assert(finder.isValidPartitioning(finder.getPartitioning().getOrThrow()), true)
        }
    }

    @TestCase
    func testComplete(): Unit {
        let graph: Graph<Int, DefaultEdge<String>> = SimpleGraph<Int, DefaultEdge<String>>(
            SupplierUtil<Int>.createIntegerSupplier(), SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        let generator: CompleteGraphGenerator<Int, DefaultEdge<String>> = CompleteGraphGenerator<Int, DefaultEdge<String>>(100)
        generator.generateGraph(graph)
        let finder: BipartitePartitioning<Int, DefaultEdge<String>> = BipartitePartitioning<Int, DefaultEdge<String>>(graph)
        @Assert(finder.isBipartite(), false)
        if (!finder.getPartitioning().isNone()) {
            @Assert(finder.isValidPartitioning(finder.getPartitioning().getOrThrow()), true)
        }
    }

    @TestCase
    func testEvenCycle(): Unit {
        let graph: Graph<Int, DefaultEdge<String>> = SimpleGraph<Int, DefaultEdge<String>>(
            SupplierUtil<Int>.createIntegerSupplier(), SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        let generator: RingGraphGenerator<Int, DefaultEdge<String>> = RingGraphGenerator<Int, DefaultEdge<String>>(100)
        generator.generateGraph(graph)
        let finder: BipartitePartitioning<Int, DefaultEdge<String>> = BipartitePartitioning<Int, DefaultEdge<String>>(graph)
        @Assert(finder.isBipartite(), true)
        @Assert(finder.isValidPartitioning(finder.getPartitioning().getOrThrow()), true)
    }

    @TestCase
    func testOddCycle(): Unit {
        let graph: Graph<Int, DefaultEdge<String>> = SimpleGraph<Int, DefaultEdge<String>>(
            SupplierUtil<Int>.createIntegerSupplier(), SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        let generator: RingGraphGenerator<Int, DefaultEdge<String>> = RingGraphGenerator<Int, DefaultEdge<String>>(101)
        generator.generateGraph(graph)
        let finder: BipartitePartitioning<Int, DefaultEdge<String>> = BipartitePartitioning<Int, DefaultEdge<String>>(graph)
        @Assert(finder.isBipartite(), false)
        if (!finder.getPartitioning().isNone()) {
            @Assert(finder.isValidPartitioning(finder.getPartitioning().getOrThrow()), true)
        }
    }
}
