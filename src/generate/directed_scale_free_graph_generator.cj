package cjgrapht.generate

import std.random.*
import cjgrapht.graph.*
import std.collection.*

public class DirectedScaleFreeGraphGenerator<V, E> <: GraphGenerator<V, E, V> where V <: Equatable<V> & ToString & Hashable,
    E <: Equatable<E> & ToString & Hashable {
    let rng: Random
    let alpha: Float64
    let alphaPlusBeta: Float64
    let deltaIn: Float64
    let deltaOut: Float64
    let targetNodes: Int64
    let targetEdges: Int64
    var maxFailures: Int64 = 1000
    var allowingMultipleEdges: Bool = true
    var allowingSelfLoops: Bool = true

    public init(alpha: Float64, gamma: Float64, deltaIn: Float64, deltaOut: Float64, targetEdges: Int64,
        targetNodes: Int64) {
        this(alpha, gamma, deltaIn, deltaOut, targetEdges, targetNodes, Random());
    }

    public init(alpha: Float64, gamma: Float64, deltaIn: Float64, deltaOut: Float64, targetEdges: Int64,
        targetNodes: Int64, seed: UInt) {
        this(alpha, gamma, deltaIn, deltaOut, targetEdges, targetNodes, Random(seed));
    }

    public init(alpha: Float64, gamma: Float64, deltaIn: Float64, deltaOut: Float64, targetEdges: Int64,
        targetNodes: Int64, seed: UInt, allowingMultipleEdges: Bool, allowingSelfLoops: Bool) {
        this(alpha, gamma, deltaIn, deltaOut, targetEdges, targetNodes, seed);
        this.allowingMultipleEdges = allowingMultipleEdges
        this.allowingSelfLoops = allowingSelfLoops
    }

    public init(alpha: Float64, gamma: Float64, deltaIn: Float64, deltaOut: Float64, targetEdges: Int64,
        targetNodes: Int64, rng: Random) {
        this.alpha = alpha
        this.alphaPlusBeta = 1.0 - gamma
        this.deltaIn = deltaIn
        this.deltaOut = deltaOut
        this.targetEdges = targetEdges
        this.targetNodes = targetNodes
        this.rng = rng

        if (alpha < 0.0 || gamma < 0.0 || alpha + gamma > 1.0) {
            throw IllegalArgumentException("alpha and gamma values of (${alpha}, ${gamma}) are invalid");
        }
        if (deltaIn < 0.00 || deltaOut < 0.00) {
            throw IllegalArgumentException("deltaIn and deltaOut values of (${deltaIn}, ${deltaOut}) are invalid")
        }
        if (targetEdges < 0 && targetNodes < 0) {
            throw IllegalArgumentException("can not have both targetEdges and targetNodes not set.");
        }
    }

    public init(alpha: Float64, gamma: Float64, deltaIn: Float64, deltaOut: Float64, targetEdges: Int64,
        targetNodes: Int64, rng: Random, allowingMultipleEdges: Bool, allowingSelfLoops: Bool) {
        this(alpha, gamma, deltaIn, deltaOut, targetEdges, targetNodes, rng);
        this.allowingMultipleEdges = allowingMultipleEdges
        this.allowingSelfLoops = allowingSelfLoops
    }

    public func generateGraph(target: Graph<V, E>, resultMap: ?Map<String, V>): Unit {
        if (this.allowingMultipleEdges && !target.getType().isAllowingMultipleEdges()) {
            throw IllegalArgumentException(
                "Generator allows Multiple Edges while graph does not. Consider changing this generator parameters or the target graph type."
            );
        }
        if (this.allowingSelfLoops && !target.getType().isAllowingSelfLoops()) {
            throw IllegalArgumentException(
                "Generator allows Self loops while graph does not. Consider changing this generator parameters or the target graph type."
            );
        }

        let newNodesSet: Set<V> = HashSet<V>()
        let newEdgesSet: Set<E> = HashSet<E>()

        if (targetEdges == 0 || (targetEdges < 0 && targetNodes == 0)) {
            return
        }
        let initV: V = target.addVertex().getOrThrow();
        newNodesSet.put(initV)

        var failuresCounter: Int64 = 0;

        while (if (targetEdges >= 0) {
                targetEdges > newEdgesSet.size
            } else {
                targetNodes >= newNodesSet.size
            }) {
            if (failuresCounter >= maxFailures) {
                throw Exception(
                    " ${failuresCounter} consecutive failures is more than maximum allowed number (${maxFailures } )")
            }

            var v: ?V = None
            var w: ?V = None
            var newV: Bool = false
            var newW: Bool = false;
            var e: E
            let tributaries: Float32 = 0.7323115

            if (Float64(tributaries) <= alpha) {
                if (targetEdges < 0 && newNodesSet.size == targetNodes) {
                    break;
                }
                newV = true
                w = pickAVertex(target, newNodesSet, newEdgesSet, Direction.IN, deltaIn)
            } else if (Float64(tributaries) <= alphaPlusBeta) {
                v = pickAVertex(target, newNodesSet, newEdgesSet, Direction.OUT, deltaOut)
                w = pickAVertex(target, newNodesSet, newEdgesSet, Direction.IN, deltaIn)
            } else { 
                if (targetEdges < 0 && newNodesSet.size == targetNodes) {
                    break;
                }
                v = pickAVertex(target, newNodesSet, newEdgesSet, Direction.OUT, deltaOut)
                newW = true
            }

            if ((newV && w == None) || (newW && v == None)) {
                failuresCounter++;
                continue;
            }

            if (!allowingSelfLoops && v == w) {
                failuresCounter++;
                continue;
            }

            if (newV) {
                v = target.addVertex().getOrThrow()
            }

            if (newW) {
                w = target.addVertex().getOrThrow()
            }
            e = target.addEdge(v.getOrThrow(), w.getOrThrow()).getOrThrow()
            failuresCounter = 0
            newNodesSet.put(v.getOrThrow());
            newNodesSet.put(w.getOrThrow());
            newEdgesSet.put(e);
        }
    }
    private func pickAVertex(target: Graph<V, E>, allNewNodes: Set<V>, allNewEdgesSet: Set<E>, direction: Direction,
        bias: Float64): V {
        let allNewNodesSize: Int64 = allNewNodes.size;

        if (allNewNodesSize == 1) {
            return allNewNodes.iterator().next().getOrThrow()
        }

        var indicatorAccumulator: Float64 = 0.00;
        var ret: V
        let denominator: Float64 = Float64(allNewEdgesSet.size) + Float64(allNewNodesSize) * bias;
        var numerator: Float64
        let directionIsIn = match (direction) {
            case IN => true
            case OUT => false
        }
        var r: Float64 = rng.nextFloat64();
        r *= denominator
        let verticesIterator: Iterator<V> = allNewNodes.iterator();
        ret = verticesIterator.next().getOrThrow()

        if (directionIsIn) {
            numerator = Float64(target.inDegreeOf(ret)) + bias
        } else {
            numerator = Float64(target.outDegreeOf(ret)) + bias
        }

        indicatorAccumulator += numerator
        while (verticesIterator.next() != None && indicatorAccumulator < r) {
            if (verticesIterator.next() != None) {
                let b = verticesIterator.next()
                if (b == None) {
                } else {
                    ret = b.getOrThrow()
                    if (directionIsIn) {
                        numerator = Float64(target.inDegreeOf(ret)) + bias
                    } else {
                        numerator = Float64(target.outDegreeOf(ret)) + bias
                    }
                    indicatorAccumulator += numerator
                }
            }
        }
        return ret
    }

    public func getMaxFailures(): Int64 {
        return maxFailures
    }

    public func setMaxFailures(maxFailures: Int64): Unit {
        if (maxFailures < 0) {
            throw IllegalArgumentException("value must be non negative");
        }
        this.maxFailures = maxFailures
    }

    public func isAllowingMultipleEdges(): Bool {
        return allowingMultipleEdges
    }

    public func setAllowingMultipleEdges(allowingMultipleEdges: Bool): Unit {
        this.allowingMultipleEdges = allowingMultipleEdges
    }

    public func isAllowingSelfLoops(): Bool {
        return allowingSelfLoops;
    }

    public func setAllowingSelfLoops(allowingSelfLoops: Bool) {
        this.allowingSelfLoops = allowingSelfLoops
    }
}

private enum Direction {
    | IN
    | OUT
}
