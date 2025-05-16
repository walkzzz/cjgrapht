package cjgrapht.alg.drawing

import cjgrapht.alg.drawing.model.*
import std.collection.*
import std.core.*
import std.random.*

public class FRQuadTree {
    private let NW: Int = 0 
    private let NE: Int = 1 
    private let SW: Int = 2 
    private let SE: Int = 3 
                           
    private var root: Node

    public init(box: Box2D) {
        this.root = Node(box)
    }

    public func insert(pointToInsert: Point2D): Unit {
        var cur: Node = this.root
        while (true) {
            if (cur.isLeaf()) {
                if (!cur.hasPoints()) { 
                    cur.points.append(pointToInsert)
                    cur.updateCentroidFromPointsList() 
                }

                let oldPointsInLeaf: ArrayList<Point2D> = ArrayList<Point2D>()
                for(old_p in cur.getPoints()){ 
                    oldPointsInLeaf.append(old_p)
                }
                cur.points.clear() 

                let rect: Box2D = cur.getBox()
    
                let minX: Float64 = rect.getMinX()
                let minY: Float64 = rect.getMinY()
                let width: Float64 = rect.getWidth()
                let height: Float64 = rect.getHeight()
                let halfWidth: Float64 = width / 2.0
                let halfHeight: Float64 = height / 2.0
                let midX: Float64 = minX + halfWidth
                let midY: Float64 = minY + halfHeight

                let nwBox: Box2D = Box2D(minX, midY, halfWidth, halfHeight)
                let neBox: Box2D = Box2D(midX, midY, halfWidth, halfHeight)
                let swBox: Box2D = Box2D(minX, minY, halfWidth, halfHeight)
                let seBox: Box2D = Box2D(midX, minY, halfWidth, halfHeight)

                cur.children = ArrayList<Node>(4, {_idx => Node(Box2D(0.0,0.0,0.0,0.0))})
                cur.children[NW] = Node(nwBox)
                cur.children[NE] = Node(neBox)
                cur.children[SW] = Node(swBox)
                cur.children[SE] = Node(seBox)
                
                cur.totalPoints = 0 

                for (old_point in oldPointsInLeaf) {
                    if (Boxes.containsPoint(cur.children[NW].getBox(), old_point)) {
                        cur.children[NW].points.append(old_point)
                        cur.children[NW].updateCentroidFromPointsList()
                    } else if (Boxes.containsPoint(cur.children[NE].getBox(), old_point)) {
                        cur.children[NE].points.append(old_point)
                        cur.children[NE].updateCentroidFromPointsList()
                    } else if (Boxes.containsPoint(cur.children[SW].getBox(), old_point)) {
                        cur.children[SW].points.append(old_point)
                        cur.children[SW].updateCentroidFromPointsList()
                    } else if (Boxes.containsPoint(cur.children[SE].getBox(), old_point)) {
                        cur.children[SE].points.append(old_point)
                        cur.children[SE].updateCentroidFromPointsList()
                    } 
                }
            }

            cur.totalPoints += 1
            if (cur.totalPoints == 1 && cur.isLeaf()) {
            } else if (cur.totalPoints > 0) { 
                 let prevTotalPoints: Float64 =Float64((cur.totalPoints - 1))
                 let currentTotalPointsFloat: Float64 = Float64(cur.totalPoints)
                 let oldCentroidX: Float64 = cur.getCentroid().getX()
                 let oldCentroidY: Float64 = cur.getCentroid().getY()

                 cur.centroid = Point2D.of(
                    (oldCentroidX * prevTotalPoints + pointToInsert.getX()) / currentTotalPointsFloat,
                    (oldCentroidY * prevTotalPoints + pointToInsert.getY()) / currentTotalPointsFloat
                 )
            }

            if (Boxes.containsPoint(cur.children[NW].getBox(), pointToInsert)) {
                cur = cur.children[NW]
            } else if (Boxes.containsPoint(cur.children[NE].getBox(), pointToInsert)) {
                cur = cur.children[NE]
            } else if (Boxes.containsPoint(cur.children[SW].getBox(), pointToInsert)) {
                cur = cur.children[SW]
            } else if (Boxes.containsPoint(cur.children[SE].getBox(), pointToInsert)) {
                cur = cur.children[SE]
            } else {
                let currentTotalPointsFloatOnError: Float64 = Float64(cur.totalPoints)
                if (cur.totalPoints > 1) { 
                    let prevTotalPointsOnError: Float64 = Float64(cur.totalPoints - 1)
                    cur.centroid = Point2D.of(
                        (cur.getCentroid().getX() * currentTotalPointsFloatOnError - pointToInsert.getX()) / prevTotalPointsOnError,
                        (cur.getCentroid().getY() * currentTotalPointsFloatOnError - pointToInsert.getY()) / prevTotalPointsOnError
                    )
                } else { 
                     cur.centroid = Point2D.of(cur.box.getMinX() + cur.box.getWidth() / 2.0, 
                                       cur.box.getMinY() + cur.box.getHeight() / 2.0)
                }
                cur.totalPoints -= 1
                return 
            }
        }
    }

    public func getRoot(): Node {
        return root
    }
}

public class Node {
    let box: Box2D
    var points: ArrayList<Point2D> 
    var children: ArrayList<Node>
    var totalPoints: Int           
    var centroid: Point2D          

    public init(box: Box2D) {
        this.box = box
        this.points = ArrayList<Point2D>()
        this.children = ArrayList<Node>()
        this.totalPoints = 0
        this.centroid = Point2D.of(box.getMinX() + box.getWidth() / 2.0, 
                                   box.getMinY() + box.getHeight() / 2.0) 
    }

    public func isLeaf(): Bool {
        return children.isEmpty()
    }

    public func getPoints(): ArrayList<Point2D> { 
        return points
    }

    public func hasPoints(): Bool { 
        return !points.isEmpty()
    }

    public func getBox(): Box2D {
        return box
    }

    public func getNumberOfPoints(): Int {
        return totalPoints
    }

    public func getCentroid(): Point2D {
        return centroid
    }

    public func getChildren(): ArrayList<Node> {
        return children
    }

    public func updateCentroidFromPointsList(): Unit {
        if (this.points.isEmpty()) {
            this.centroid = Point2D.of(this.box.getMinX() + this.box.getWidth() / 2.0, 
                                       this.box.getMinY() + this.box.getHeight() / 2.0)
            this.totalPoints = 0
            return
        }
        var sumX: Float64 = 0.0
        var sumY: Float64 = 0.0
        for (p_item in this.points) {
            sumX += p_item.getX()
            sumY += p_item.getY()
        }
        this.totalPoints = this.points.size
        if (this.totalPoints > 0) {
            this.centroid = Point2D.of(sumX / Float64(this.totalPoints), sumY / Float64(this.totalPoints))
        }
    }
}