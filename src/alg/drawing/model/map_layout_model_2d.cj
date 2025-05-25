package cjgrapht.alg.drawing.model

import std.collection.*

// 一个使用哈希表存储顶点位置的布局模型。
public class MapLayoutModel2D<V> <: LayoutModel2D<V> where V <: Equatable<V> & ToString & Hashable {
    
    var drawbleArea: Box2D
    
    let points: HashMap<V, Point2D>

    let fixed: HashSet<V>

    // 构造函数
    public init(drawbleArea: Box2D) {
        this.drawbleArea = drawbleArea
        this.points = HashMap<V, Point2D>()
        this.fixed = HashSet<V>()
    }

    // override
    public override func getDrawableArea(): Box2D {
        return drawbleArea
    }

    // override
    public override func setDrawableArea(drawableArea: Box2D) {
        this.drawbleArea = drawableArea
    }

    // override
    public func iterator<V>() {
        return points.iterator()
    } 
    // override
    public override func get(vertex: V):? Point2D {
        return points.get(vertex)
    }

    // override
    public override func put(vertex: V, point: Point2D):? Point2D {
        let isFixed = fixed.contains(vertex)
        if (!isFixed) {
            return points.put(vertex, point)
        }
        if (points.putIfAbsent(vertex, point)) {
            return point
        } else {
            return points.get(vertex)
        }
    }

    // override
    public override func setFixed(vertex: V, fixed: Bool) {
        if (fixed) {
            this.fixed.put(vertex)
        } else {
            this.fixed.remove(vertex)
        }
        return
    }

    // override
    public override func isFixed(vertex: V): Bool {
        return fixed.contains(vertex)
    }

    // override
    public override func collect() {
        return points
    }
}