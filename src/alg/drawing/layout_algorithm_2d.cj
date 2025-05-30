package cjgrapht.alg.drawing

import cjgrapht.alg.drawing.model.*
import cjgrapht.util.*
import cjgrapht.graph.*

/**
 * 二维布局算法的通用接口。
 * 
 * 布局算法以图作为输入，并为图中的每个顶点计算坐标点。
 * 可绘制区域的尺寸、顶点坐标的存储等细节通过 LayoutModel2D 提供。
 */
public interface LayoutAlgorithm2D<V, E> where E <: Equatable<E> & ToString & Hashable, V <: Equatable<V> & ToString & Hashable{

    /**
     * 对图进行布局计算。
     *
     * graph 要布局的图
     * model 使用的布局模型
     */
    func layout(graph: Graph<V, E>, model: LayoutModel2D<V>) {}
}