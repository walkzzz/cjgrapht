package cjgrapht.alg.drawing.model

import std.collection.*

/**
 * 二维布局模型的通用接口。
 * 
 * 布局模型为 LayoutAlgorithm2D 提供必要的组件以绘制图。
 * 它的职责包括提供可用的可绘制区域、存储并响应关于顶点坐标的查询，
 * 并允许将某个顶点位置设为固定（永久性）。
 * 
*/
public interface LayoutModel2D<V> where V <: Equatable<V> & ToString & Hashable{

    // 获取可用的可绘制区域
    func getDrawableArea(): Box2D

    // 设置可用的可绘制区域
    func setDrawableArea(drawableArea: Box2D): Unit

    /**
     * 获取模型中特定顶点的最后位置。
     * 如果该顶点尚未分配位置或当前实现不存储坐标，则可能返回 null。
     */
    func get(vertex: V):? Point2D

    // 设置模型中特定顶点的位置。如果该顶点尚未分配位置，则返回 null。
    func put(vertex: V, point: Point2D):? Point2D

    /**
     * 将一个顶点设置为 固定点 或 非固定点。
     *
     * 模型应确保通过调用 put(Vertex, Point2D) 修改固定点的坐标无效。
     */
    func setFixed(vertex: V, fixed: Bool): Unit

    /**
     * 检查一个顶点是否为 固定点。
     * 如果是固定点则返回 true，否则返回 false
     *
     * 模型应确保通过调用 put(Object, Point2D) 修改固定点的坐标无效。
     */
    func isFixed(vertex: V): Bool

    /*
     * 收集并返回所有顶点位置的集合。
     * 这里由于每个实现该接口的模型，都会有一个 HashMap 存储
     * 故这里只做封装，不做具体的实现
     * 迭代器同理
    */
    func collect(): HashMap<V, Point2D>

}