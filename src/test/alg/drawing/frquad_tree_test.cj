package cjgrapht.test.alg.drawing

import cjgrapht.alg.drawing.*
import cjgrapht.alg.drawing.model.*
import cjgrapht.util.*
import std.collection.*
import std.random.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class FRQuadTreeTest {
    @TestCase
    public func testQuadTree(): Unit {
        let box: Box2D = Box2D(0.0, 0.0, 100.0, 100.0)
        let tree: FRQuadTree = FRQuadTree(box)
        let points: Int64 = 10000
        let rng: Random = Random(17)

        for (i in 0..points) {
            let x: Float64 = rng.nextFloat64() * box.getWidth()
            let y: Float64 = rng.nextFloat64() * box.getHeight()
            let point: Point2D = Point2D.of(x, y)
            tree.
            insert(point)
        }
        let queue: ArrayList<Node> = ArrayList<Node>()
        let root: Node = tree.getRoot()
        @Expect(10000, root.getNumberOfPoints())
        queue.append(root)

        while (!queue.isEmpty()) {
            let cur: Node = queue.get(0).getOrThrow()
            queue.remove(0)
            if (cur.hasPoints()) {
                let centroid: Point2D = centroid(cur.getPoints())
                @Expect(centroid.getX(), cur.getCentroid().getX())
                @Expect(centroid.getY(), cur.getCentroid().getY())
            }  

            let totalPoints: Int64 = cur.getNumberOfPoints()
            if (!cur.isLeaf()) {
                for (i in 0..=cur.getChildren().size - 1) {
                    let child: Node = cur.getChildren().get(i).getOrThrow()
                    queue.append(child)
                }
            } else {
                @Expect(totalPoints, cur.getNumberOfPoints())
            }
        }
    }

    private func centroid(points: ArrayList<Point2D>): Point2D {
        if (points.isEmpty()) {
            return Point2D.of(0.0, 0.0) 
        }

        var sumX: Float64 = 0.0
        var sumY: Float64 = 0.0

        for (point in points) {
            sumX += point.getX()
            sumY += point.getY()
        }
        
        let numPointsAsFloat: Float64 = Float64(points.size)

        let x: Float64 = sumX / numPointsAsFloat
        let y: Float64 = sumY / numPointsAsFloat
        
        return Point2D.of(x, y)
    }
}