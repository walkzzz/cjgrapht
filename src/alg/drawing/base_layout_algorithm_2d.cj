package cjgrapht.alg.drawing

import cjgrapht.graph.*
import cjgrapht.alg.drawing.model.*


// 二维布局算法的基类。
public abstract class BaseLayoutAlgorithm2D<V, E> <: LayoutAlgorithm2D<V, E> where E <: Equatable<E> & ToString & Hashable, V <: Equatable<V> & ToString & Hashable {

    // 一个用于初始化定点位置的函数
    var initializer:? (V, Point2D) -> ?Point2D

    // 创建一个新的布局算法。
    public init() {
        this.initializer = None
    }
    
    // 有初始化构造函数
    public init(initializer: (V, Point2D) -> ?Point2D) {
        this.initializer = initializer
    }

    // 获取初始化函数
    public func getInitializer():? (V, Point2D) -> ?Point2D {
        return this.initializer
    }

    // 设置初始化函数
    public func setInitializer(initializer: (V, Point2D) -> ?Point2D) {
        this.initializer = initializer
    }

    /**
     * 使用初始化器对模型进行初始化。
     * 
     * graph 要布局的图
     * model 使用的布局模型
     */
    public func inite(graph: Graph<V, E>, model: LayoutModel2D<V>) {
        initializer = getInitializer()
        match (initializer) {
            case Some(initializer) => 
                for (vertex in graph.vertexSet()) {
                    let value = initializer(vertex, Point2D(0.0, 0.0))
                    if (let Some(value) <- value) {
                        model.put(vertex, value)
                    }
                }
            case None => return
        }
    }
}
