package cjgrapht.alg.drawing.model

import cjgrapht.util.*

import std.math.*

// 用于辅助点操作的工具集合。
public abstract class Points {
    private static let TOLERANCE_DOUBLE_COMPARATOR = ToleranceDoubleComparator(1e-9)

    /**
     * 计算向量的长度。向量 (x,y) 的长度由公式 sqrt{x^2+y^2} 给出。
     * 
     * v 向量
     * 返回向量的长度
     */
    public static func length(v: Point2D): Float64 {
        return sqrt(v.getX() * v.getX() + v.getY() * v.getY())
    }
    
    // 对两个二维向量相加。
    public static func add(a: Point2D, b: Point2D): Point2D {
        return Point2D.of(a.getX() + b.getX(), a.getY() + b.getY())
    }

    // 对两个二维向量进行减法运算。
    public static func subtract(a: Point2D, b: Point2D): Point2D {
        return Point2D.of(a.getX() - b.getX(), a.getY() - b.getY())
    }

    // 给定一个向量 a，计算 -a。
    public static func negate(a: Point2D): Point2D {
        return scalarMultiply(a, -1.0)
    }

    // 将向量与标量相乘。
    public static func scalarMultiply(a: Point2D, scalar: Float64): Point2D {
        return scalarMultiply<Float64>(a, scalar, 
            { x: Float64, y: Float64 => x * y })
    }

    /**
     * 将向量与任意类型的标量相乘。
     * 
     * a 向量
     * scalar 标量
     * mult 乘法运算符
     * 返回标量乘法的结果
     * 
     * <T> 标量类型
     */
    public static func scalarMultiply<T>(a: Point2D, scalar: T, mult: (Float64, T) -> Float64): Point2D {
        return Point2D.of(mult(a.getX(), scalar), mult(a.getY(), scalar))
    }

    // 使用容差 1e-9 比较两个点是否相等。
    public static func equals(a: Point2D, b: Point2D): Bool {
        let xEquals = TOLERANCE_DOUBLE_COMPARATOR.compare(a.getX(), b.getX())
        if (xEquals != 0) {
            return false
        }

        return TOLERANCE_DOUBLE_COMPARATOR.compare(a.getY(), b.getY()) == 0
    }
}