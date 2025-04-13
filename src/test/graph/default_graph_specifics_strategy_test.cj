package cjgrapht.test.graph

import std.collection.*
import std.unittest.*
import std.unittest.common.*
import std.unittest.testmacro.*
import cjgrapht.graph.*

@Test
public class DefaultGraphSpecificsStrategyTest {

    public var gEmpty: Graph<Holder<String>, DefaultEdge<String>> = unsafe { zeroValue<Graph<Holder<String>, DefaultEdge<String>>>() }
    private var g1: Graph<Holder<String>, DefaultEdge<String>> = unsafe { zeroValue<Graph<Holder<String>, DefaultEdge<String>>>() }
    private var g2: Graph<Holder<String>, DefaultEdge<String>> = unsafe { zeroValue<Graph<Holder<String>, DefaultEdge<String>>>() }
    private var g3: Graph<Holder<String>, DefaultEdge<String>> = unsafe { zeroValue<Graph<Holder<String>, DefaultEdge<String>>>() }
    private var g4: Graph<Holder<String>, DefaultEdge<String>> = unsafe { zeroValue<Graph<Holder<String>, DefaultEdge<String>>>() }

    private var eLoop: DefaultEdge<String> = unsafe { zeroValue<DefaultEdge<String>>() }
    private var eSupplier: ?() -> DefaultEdge<String>
    
    private var v1: Holder<String> = Holder<String>("v1")
    private var v2: Holder<String> = Holder<String>("v2")
    private var v3: Holder<String> = Holder<String>("v3")
    private var v4: Holder<String> = Holder<String>("v4")

    private var e12_1: DefaultEdge<String> = unsafe { zeroValue<DefaultEdge<String>>() }
    private var e12_2: DefaultEdge<String> = unsafe { zeroValue<DefaultEdge<String>>() }
    private var e12_3: DefaultEdge<String> = unsafe { zeroValue<DefaultEdge<String>>() }
    private var e21_1: DefaultEdge<String> = unsafe { zeroValue<DefaultEdge<String>>() }
    private var e21_2: DefaultEdge<String> = unsafe { zeroValue<DefaultEdge<String>>() }
    private var e13_1: DefaultEdge<String> = unsafe { zeroValue<DefaultEdge<String>>() }
    private var e23_1: DefaultEdge<String> = unsafe { zeroValue<DefaultEdge<String>>() }
    private var e31_1: DefaultEdge<String> = unsafe { zeroValue<DefaultEdge<String>>() }
    private var e32_1: DefaultEdge<String> = unsafe { zeroValue<DefaultEdge<String>>() }
    private var e23_2: DefaultEdge<String> = unsafe { zeroValue<DefaultEdge<String>>() }
    private var e34_1: DefaultEdge<String> = unsafe { zeroValue<DefaultEdge<String>>() }
    private var e41_1: DefaultEdge<String> = unsafe { zeroValue<DefaultEdge<String>>() }

    init() {
        // 初始化 eSupplier
        eSupplier = { => DefaultEdge<String>() }
    }

    @BeforeEach
    public func setUp() {

        gEmpty = SimpleIdentityDirectedGraph<Holder<String>, DefaultEdge<String>>({=> DefaultEdge<String>()})
        g1 = SimpleIdentityDirectedGraph<Holder<String>, DefaultEdge<String>>({=> DefaultEdge<String>()})
        g2 = SimpleIdentityDirectedGraph<Holder<String>, DefaultEdge<String>>({=> DefaultEdge<String>()})
        g3 = SimpleIdentityDirectedGraph<Holder<String>, DefaultEdge<String>>({=> DefaultEdge<String>()})
        g4 = SimpleIdentityDirectedGraph<Holder<String>, DefaultEdge<String>>({=> DefaultEdge<String>()})

        eSupplier = g1.getEdgeSupplier().getOrThrow()

        match (eSupplier) {
            case Some(supplier) => eLoop = supplier()
            case None => fail("Edge supplier is null.")
        }
        
        g1.addVertex(v1)

        g2.addVertex(v1)
        g2.addVertex(v2)

        e12_1 = g2.addEdge(v1, v2).getOrThrow()
        e21_1 = g2.addEdge(v2, v1).getOrThrow()

        g3.addVertex(v1)
        g3.addVertex(v2)
        g3.addVertex(v3)
        e12_2 = g3.addEdge(v1, v2).getOrThrow()
        e21_2 = g3.addEdge(v2, v1).getOrThrow()
        e23_1 = g3.addEdge(v2, v3).getOrThrow()
        e32_1 = g3.addEdge(v3, v2).getOrThrow()
        e31_1 = g3.addEdge(v3, v1).getOrThrow()
        e13_1 = g3.addEdge(v1, v3).getOrThrow()

        g4.addVertex(v1)
        g4.addVertex(v2)
        g4.addVertex(v3)
        g4.addVertex(v4)
        e12_3 = g4.addEdge(v1, v2).getOrThrow()
        e23_2 = g4.addEdge(v2, v3).getOrThrow()
        e34_1 = g4.addEdge(v3, v4).getOrThrow()
        e41_1 = g4.addEdge(v4, v1).getOrThrow()

        // 基于值比较,仓颉目前还没有类似IdentityHashMap的基于对象引用
        // v1.setValue("_v1")
        // v2.setValue("_v2")
        // v3.setValue("_v3")
        // v4.setValue("_v4")
    }

    @TestCase
    public func testAddEdgeEdge(): Unit {
        try {
            g1.addEdge(v1, v1, eLoop)
            @Fail("Wrong!") // should not get here
        } catch (e: IllegalArgumentException) {
        }

        var e: DefaultEdge<String> = unsafe { zeroValue<DefaultEdge<String>>() }
        match (eSupplier) {
            case Some(supplier) => e = supplier()
            case None => fail("Edge supplier is null.")
        }

        let holder1 = Holder<String>("ya")
        let holder2 = Holder<String>("ya")
        try {
            g1.addEdge(holder1, holder2, e)
            @Fail("Wrong!") // should not get here
        } catch (e: Exception) {
            @AssertThrows(throw Exception("no such vertex in graph: ya"))
        }

        @Expect(g2.addEdge(v2, v1, e), false)
        @Expect(g3.addEdge(v2, v1, e), false)
        @Expect(g4.addEdge(v2, v1, e))
    }


    @TestCase
    public func testAddEdgeObjectObject(): Unit {
        try {
            g1.addEdge(v1, v1)
            @Fail("Should not get here.") // should not get here
        } catch (e: IllegalArgumentException) {
        }

        try {
            g1.addEdge(v2, v1)
            @Fail("Should not get here.") // should not get here
        } catch (e: Exception) {
            @AssertThrows(throw Exception("no such vertex in graph: v2"))
        }

        @Expect(None, g2.addEdge(v2, v1))
        @Expect(None, g3.addEdge(v2, v1))
        @Expect(g4.addEdge(v2, v1).isSome())
    }


    @TestCase
    public func testAddVertex(): Unit {
        @Expect(1, g1.vertexSet().size)
        @Expect(2, g2.vertexSet().size)
        @Expect(3, g3.vertexSet().size)
        @Expect(4, g4.vertexSet().size)

        @Expect(g1.addVertex(v1), false) 
        @Expect(g1.addVertex(v2))  
        @Expect(2, g1.vertexSet().size) 
    }

    @TestCase
    public func testContainsEdgeEdge(): Unit {
        @Expect(g2.containsEdge(e12_1))  
        @Expect(g2.containsEdge(e21_1))

        @Expect(g3.containsEdge(e12_2))  
        @Expect(g3.containsEdge(e21_2))  
        @Expect(g3.containsEdge(e23_1))  
        @Expect(g3.containsEdge(e32_1))  
        @Expect(g3.containsEdge(e31_1))  
        @Expect(g3.containsEdge(e13_1))

        @Expect(g4.containsEdge(e12_3))  
        @Expect(g4.containsEdge(e23_2))  
        @Expect(g4.containsEdge(e34_1))  
        @Expect(g4.containsEdge(e41_1))  
    }

    @TestCase
    public func testContainsEdgeObjectObject(): Unit {
        @Expect(g1.containsEdge(v1, v2), false)  
        @Expect(g1.containsEdge(v1, v1), false)

        @Expect(g2.containsEdge(v1, v2))  
        @Expect(g2.containsEdge(v2, v1))  

        @Expect(g3.containsEdge(v1, v2))  
        @Expect(g3.containsEdge(v2, v1))  
        @Expect(g3.containsEdge(v3, v2))  
        @Expect(g3.containsEdge(v2, v3))
        @Expect(g3.containsEdge(v1, v3))  
        @Expect(g3.containsEdge(v3, v1))

        @Expect(g4.containsEdge(v1, v4), false)  
        g4.addEdge(v1, v4)
        @Expect(g4.containsEdge(v1, v4))  

        @Expect(g3.containsEdge(v4, v2), false)  
    }

    @TestCase
    public func testContainsVertex(): Unit {
        @Expect(g1.containsVertex(v1))  

        // 暂未实现基于对象引用
        // v1.setValue("V1")
        // @Expect(g1.containsVertex(v1))  // shows #hashCode is bypassed
    }

    @TestCase
    public func testEdgeSet(): Unit {
        @Expect(0, g1.edgeSet().size)

        @Expect(2, g2.edgeSet().size)
        @Expect(g2.containsEdge(e12_1)) 
        @Expect(g2.containsEdge(e21_1)) 

        @Expect(6, g3.edgeSet().size)
        @Expect(g3.containsEdge(e12_2))
        @Expect(g3.containsEdge(e21_2))
        @Expect(g3.containsEdge(e23_1))
        @Expect(g3.containsEdge(e32_1))
        @Expect(g3.containsEdge(e31_1))
        @Expect(g3.containsEdge(e13_1))

        @Expect(4, g4.edgeSet().size)
        @Expect(g4.containsEdge(e12_3))
        @Expect(g4.containsEdge(e23_2))
        @Expect(g4.containsEdge(e34_1))
        @Expect(g4.containsEdge(e41_1))
    }

    @TestCase
    public func testEdgesOf(): Unit {
        @Expect(g4.edgesOf(v1).size, 2)
        @Expect(g3.edgesOf(v1).size, 4)

        let iter: Iterator<DefaultEdge<String>> = g3.edgesOf(v1).iterator()
        var count: Int = 0
        var i = iter.next()
        while (i.isSome()) {
            i = iter.next()
            count = count + 1
        }

        @Expect(4, count)
    }

    @TestCase
    public func testGetAllEdges(): Unit {
        let edges_1: ?Set<DefaultEdge<String>> = g3.getAllEdges(v1, v2)
        let edges_1_value = edges_1.getOrThrow()
        @Expect(1, edges_1_value.size)
        @Expect(edges_1_value.contains(e12_2))

        let edges_2: ?Set<DefaultEdge<String>> = g3.getAllEdges(v2, v1)
        let edges_2_value = edges_2.getOrThrow()
        @Expect(1, edges_2_value.size)
        @Expect(edges_2_value.contains(e21_2))
    }

    @TestCase
    public func testGetEdge(): Unit {
        @Expect(e12_1, g2.getEdge(v1, v2))
        @Expect(e21_1, g2.getEdge(v2, v1))

        @Expect(e12_2, g3.getEdge(v1, v2))
        @Expect(e21_2, g3.getEdge(v2, v1))
        @Expect(e21_2, g3.getEdge(v2, v1))
        @Expect(e32_1, g3.getEdge(v3, v2))
        @Expect(e31_1, g3.getEdge(v3, v1))
        @Expect(e13_1, g3.getEdge(v1, v3))

        @Expect(e12_3, g4.getEdge(v1, v2))
        @Expect(e23_2, g4.getEdge(v2, v3))
        @Expect(e34_1, g4.getEdge(v3, v4))
        @Expect(e41_1, g4.getEdge(v4, v1))
    }

    @TestCase
    public func testGetEdgeSupplier(): Unit {
        @Expect(match (g1.getEdgeSupplier()) {
            case Some(_) => true
            case None => false
        })

        var es: ?() -> DefaultEdge<String> = g1.getEdgeSupplier()
        @AssertThrows[IllegalArgumentException]({
            var e: DefaultEdge<String> = unsafe { zeroValue<DefaultEdge<String>>() }
            match (es) {
                case Some(supplier) => e = supplier()
                case None => fail("Edge supplier is null.")
            }

            @Expect(g1.getEdgeSource(e).isEmpty())
            @Expect(g1.getEdgeTarget(e).isEmpty())
        })
    }

    @TestCase
    public func testInDegreeOf(): Unit {
        @Expect(0, g1.inDegreeOf(v1))

        @Expect(1, g2.inDegreeOf(v1))
        @Expect(1, g2.inDegreeOf(v2))

        @Expect(2, g3.inDegreeOf(v1))
        @Expect(2, g3.inDegreeOf(v2))
        @Expect(2, g3.inDegreeOf(v3))

        @Expect(1, g4.inDegreeOf(v1))
        @Expect(1, g4.inDegreeOf(v2))
        @Expect(1, g4.inDegreeOf(v3))
        @Expect(1, g4.inDegreeOf(v4))

        try {
            g3.inDegreeOf(Holder<String>(""))
            @Fail("Should not get here.")
        } catch (e: Exception) {
            @AssertThrows(throw Exception("no such vertex in graph:"))
        }
    }

    @TestCase
    public func testIncomingOutgoingEdgesOf(): Unit {
        var e1to2: Set<DefaultEdge<String>> = g2.outgoingEdgesOf(v1)
        var e2from1: Set<DefaultEdge<String>> = g2.incomingEdgesOf(v2)

        @Expect(e1to2.containsAll(e2from1))
        @Expect(e2from1.containsAll(e1to2))
    }

    @TestCase
    public func testOutDegreeOf(): Unit {
        @Expect(1, g2.outDegreeOf(v1))
        @Expect(1, g2.outDegreeOf(v2))

        @Expect(2, g3.outDegreeOf(v1))
        @Expect(2, g3.outDegreeOf(v2))
        @Expect(2, g3.outDegreeOf(v3))

        @Expect(1, g4.outDegreeOf(v1))
        @Expect(1, g4.outDegreeOf(v2))
        @Expect(1, g4.outDegreeOf(v3))
        @Expect(1, g4.outDegreeOf(v4))
    }

    @TestCase
    public func testOutgoingEdgesOf(): Unit {
        let edges_1: ?Set<DefaultEdge<String>> = g1.outgoingEdgesOf(v1)
        let edges_1_value = edges_1.getOrThrow()
        @Expect(0, edges_1_value.size)

        let edges_2: ?Set<DefaultEdge<String>> = g2.outgoingEdgesOf(v1)
        let edges_2_value = edges_2.getOrThrow()
        @Expect(1, edges_2_value.size)
        @Expect(edges_2_value.contains(e12_1))

        let edges_3: ?Set<DefaultEdge<String>> = g2.outgoingEdgesOf(v2)
        let edges_3_value = edges_3.getOrThrow()
        @Expect(1, edges_3_value.size)
        @Expect(edges_3_value.contains(e21_1))

        let edges_4: ?Set<DefaultEdge<String>> = g3.outgoingEdgesOf(v1)
        let edges_4_value = edges_4.getOrThrow()
        @Expect(2, edges_4_value.size)
        @Expect(edges_4_value.contains(e12_2))
        @Expect(edges_4_value.contains(e13_1))

        let edges_5: ?Set<DefaultEdge<String>> = g3.outgoingEdgesOf(v2)
        let edges_5_value = edges_5.getOrThrow()
        @Expect(2, edges_5_value.size)
        @Expect(edges_5_value.contains(e23_1))
        @Expect(edges_5_value.contains(e21_2))

        let edges_6: ?Set<DefaultEdge<String>> = g3.outgoingEdgesOf(v3)
        let edges_6_value = edges_6.getOrThrow()
        @Expect(2, edges_6_value.size)
        @Expect(edges_6_value.contains(e31_1))
        @Expect(edges_6_value.contains(e32_1))

        let edges_7: ?Set<DefaultEdge<String>> = g4.outgoingEdgesOf(v1)
        let edges_7_value = edges_7.getOrThrow()
        @Expect(1, edges_7_value.size)
        @Expect(edges_7_value.contains(e12_3))

        let edges_8: ?Set<DefaultEdge<String>> = g4.outgoingEdgesOf(v2)
        let edges_8_value = edges_8.getOrThrow()
        @Expect(1, edges_8_value.size)
        @Expect(edges_8_value.contains(e23_2))

        let edges_9: ?Set<DefaultEdge<String>> = g4.outgoingEdgesOf(v3)
        let edges_9_value = edges_9.getOrThrow()
        @Expect(1, edges_9_value.size)
        @Expect(edges_9_value.contains(e34_1))

        let edges_10: ?Set<DefaultEdge<String>> = g4.outgoingEdgesOf(v4)
        let edges_10_value = edges_10.getOrThrow()
        @Expect(1, edges_10_value.size)
        @Expect(edges_10_value.contains(e41_1))
    }

    // Class to test for boolean removeEdge(Edge)
    @TestCase
    public func testRemoveEdgeEdge(): Unit {
        @Expect(4, g4.edgeSet().size)
        g4.removeEdge(v1, v2)
        @Expect(3, g4.edgeSet().size)
        @Expect(g4.removeEdge(eLoop), false)

        let edge_opt: ?DefaultEdge<String> = g4.getEdge(v2, v3)
        @Expect(edge_opt.isSome())

        let edge = edge_opt.getOrThrow()
        @Expect(g4.removeEdge(edge))

        @Expect(2, g4.edgeSet().size)
    }

    // Class to test for Edge removeEdge(Object, Object)
    @TestCase
    public func testRemoveEdgeObjectObject(): Unit {
        @Expect(4, g4.edgeSet().size)
        g4.removeEdge(v1, v2)
        @Expect(3, g4.edgeSet().size)
        @Expect(g4.removeEdge(eLoop), false)

        let edge_opt: ?DefaultEdge<String> = g4.getEdge(v2, v3)
        @Expect(edge_opt.isSome())

        let edge = edge_opt.getOrThrow()
        @Expect(g4.removeEdge(edge))

        @Expect(2, g4.edgeSet().size)
    }

    @TestCase
    public func testRemoveAllEdgesObjectObject(): Unit {
        @Expect(2, g2.edgeSet().size)
        @Expect(g2.containsEdge(v1, v2))

        let edges1_opt = g2.getAllEdges(v1, v2)
        let edges1 = edges1_opt.getOrThrow()
        let removed1_opt = g2.removeAllEdges(v1, v2)
        let removed1 = removed1_opt.getOrThrow()
        @Expect(edges1.containsAll(removed1))
        @Expect(removed1.containsAll(edges1))

        @Expect(1, g2.edgeSet().size)
        @Expect(!g2.containsEdge(v1, v2))

        @Expect(4, g4.edgeSet().size)

        let edges2_opt = g4.getAllEdges(v3, v4)
        let edges2 = edges2_opt.getOrThrow()
        let removed2_opt = g4.removeAllEdges(v3, v4)
        let removed2 = removed2_opt.getOrThrow()
        @Expect(edges2.containsAll(removed2))
        @Expect(removed2.containsAll(edges2))

        @Expect(3, g4.edgeSet().size)
        @Expect(!g4.containsEdge(v3, v4))
        // No edge to remove
        let removed3_opt = g4.removeAllEdges(v3, v2)
        @Expect(removed3_opt.isSome())
        let removed3 = removed3_opt.getOrThrow()
        @Expect(removed3.isEmpty())

        @Expect(3, g4.edgeSet().size)
        // Missing vertex
        let removed4 = g4.removeAllEdges(v1, Holder<String>("v5"))
        @Expect(removed4.isNone())
    }

    @TestCase
    public func testRemoveVertex(): Unit {
        @Expect(4, g4.vertexSet().size)
        @Expect(g4.removeVertex(v1))  
        @Expect(3, g4.vertexSet().size)

        @Expect(2, g4.edgeSet().size)
        @Expect(g4.removeVertex(v1), false)
        @Expect(g4.removeVertex(v2))
        @Expect(1, g4.edgeSet().size)
        @Expect(g4.removeVertex(v3))
        @Expect(0, g4.edgeSet().size)
        @Expect(1, g4.vertexSet().size)
        @Expect(g4.removeVertex(v4))
        @Expect(0, g4.vertexSet().size)
    }

    @TestCase
    public func testVertexSet(): Unit {
        @Expect(1, g1.vertexSet().size)
        @Expect(g1.containsVertex(v1))  

        @Expect(2, g2.vertexSet().size)
        @Expect(g2.containsVertex(v1)) 
        @Expect(g2.containsVertex(v2)) 

        @Expect(3, g3.vertexSet().size)
        @Expect(g3.containsVertex(v1)) 
        @Expect(g3.containsVertex(v2)) 
        @Expect(g3.containsVertex(v3)) 

        @Expect(4, g4.vertexSet().size)
        @Expect(g4.containsVertex(v1))  
        @Expect(g4.containsVertex(v2))  
        @Expect(g4.containsVertex(v3))  
        @Expect(g4.containsVertex(v4))  
    }

    @TestCase
    public func testReversedView(): Unit {
        let g : Graph<Holder<String>, DefaultEdge<String>> = SimpleIdentityDirectedGraph<Holder<String>, DefaultEdge<String>>({=> DefaultEdge<String>()})
        let r: Graph<Holder<String>, DefaultEdge<String>> =  EdgeReversedGraph<Holder<String>, DefaultEdge<String>>(g)

        g.addVertex(v1)
        g.addVertex(v2)

        let e: DefaultEdge<String> = g.addEdge(v1, v2).getOrThrow()

        verifyReversal(g, r, e)

        g.removeEdge(e)

        @Expect(r.edgeSet().isEmpty())
        @Expect(0, r.inDegreeOf(v1))
        @Expect(0, r.outDegreeOf(v1))
        @Expect(0, r.inDegreeOf(v2))
        @Expect(0, r.outDegreeOf(v2))
        @Expect(r.incomingEdgesOf(v1).isEmpty())
        @Expect(r.outgoingEdgesOf(v1).isEmpty())
        @Expect(r.incomingEdgesOf(v2).isEmpty())
        @Expect(r.outgoingEdgesOf(v2).isEmpty())
    }

    private func verifyReversal(g: Graph<Holder<String>, DefaultEdge<String>>, r: Graph<Holder<String>, DefaultEdge<String>>, e: DefaultEdge<String>) {
        @Expect(true, r.containsVertex(v1))
        @Expect(true, r.containsVertex(v2))

        let vertexSet_1 = g.vertexSet()
        let vertexSet_2 = r.vertexSet()
        let edgeSet_1 = g.edgeSet()
        let edgeSet_2 = r.edgeSet()
        @Expect(vertexSet_1.containsAll(vertexSet_2))
        @Expect(vertexSet_2.containsAll(vertexSet_1))
        @Expect(edgeSet_1.containsAll(edgeSet_2))
        @Expect(edgeSet_2.containsAll(edgeSet_1))

        @Expect(r.containsEdge(v2, v1))
        @Expect(e, r.getEdge(v2, v1))
        @Expect(r.containsEdge(v1, v2), false)
        @Expect(r.getEdge(v1, v2).isNone())

        var s: Set<DefaultEdge<String>> = r.getAllEdges(v1, v2).getOrThrow()
        @Expect(0, s.size)

        s = r.getAllEdges(v2, v1).getOrThrow()
        @Expect(1, s.size)
        let edge = s.iterator().next()
        @Expect(e, edge)

        @Expect(1, r.inDegreeOf(v1))
        @Expect(0, r.inDegreeOf(v2))
        @Expect(0, r.outDegreeOf(v1))
        @Expect(1, r.outDegreeOf(v2))

        @Expect(g.edgeSet().containsAll(r.incomingEdgesOf(v1)))
        @Expect(r.incomingEdgesOf(v1).containsAll(g.edgeSet()))

        @Expect(r.outgoingEdgesOf(v1).isEmpty())
        @Expect(r.incomingEdgesOf(v2).isEmpty())

        @Expect(g.edgeSet().containsAll(r.outgoingEdgesOf(v2)))
        @Expect(r.outgoingEdgesOf(v2).containsAll(g.edgeSet()))

        let reversedGraphOption = r as EdgeReversedGraph<Holder<String>, DefaultEdge<String>>
        if (reversedGraphOption.isSome()) {
            let reversedGraph = reversedGraphOption.getOrThrow()
            @Expect(v2, reversedGraph.swappedEdgeSource(e))
            @Expect(v1, reversedGraph.swappedEdgeTarget(e))
        } else {
            print("r is not an EdgeReversedGraph")
        }
    }

}




public class Holder<T> <: ToString & Equatable<Holder<T>> & Hashable where T <: ToString & Equatable<T> & Hashable {
    protected var value: T

    public init(value: T) {
        this.value = value
    }

    public func getValue(): T {
        return value
    }

    public func setValue(newValue: T): Unit {
        this.value = newValue
    }

    public func isEmpty(): Bool {
        return false
    }

    public func getOrThrow(): T {
        return value
    }

    public operator func ==(other: T): Bool {
        return this.value == other
    }

    public operator func !=(other: T): Bool {
        return !(this == other)
    }

    public operator func ==(other: Holder<T>): Bool {
        // return refEq(this, other)
        return this.value == other.value
    }

    public operator func !=(other: Holder<T>): Bool {
        return !(this == other)
    }

    public func toString(): String {
        return value.toString()
    }

    public func hashCode(): Int64 {
        var hasher = DefaultHasher()
        hasher.write(value.hashCode())
        return hasher.finish()
    }
}

public class SimpleIdentityDirectedGraph<V, E> <: AbstractBaseGraph<V, E> 
    where E <: Equatable<E> & ToString & Hashable, 
          V <: Equatable<V> & ToString & Hashable {

    public init(edgeSupplier: () -> E) {
        super(
            None,
            edgeSupplier,
            DefaultGraphType.builder()
                .directed()
                .allowSelfLoops(false)
                .allowMultipleEdges(false)
                .weighted(false)
                .build(),
            DefaultGraphSpecificsStrategy<V, E>()
        )
    }
}
