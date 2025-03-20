package cjgrapht.util

import std.collection.*

public class MinimumHeap<T> {
    private var heap: ArrayList<T>
    private let comparator: (T, T) -> Int64

    // 构造函数，传入比较函数
    public init(comparator: (T, T) -> Int64) {
        heap = ArrayList<T>()
        this.comparator = comparator
    }

    public func size(): Int {
        return heap.size
    }

    public func isEmpty(): Bool {
        return heap.isEmpty()
    }

    public func peek(): ?T {
        if (isEmpty()) {
            return None
        }
        return heap[0]
    }

    public func insert(value: T) {
        heap.append(value)
        siftUp(heap.size - 1)
    }

    public func extractMin(): ?T {
        if (isEmpty()) {
            return None
        }

        let minValue = heap[0]

        if (heap.size == 1) {
            heap.remove(0)
            return minValue
        }

        let lastElement = heap[heap.size - 1] 
        heap[0] = lastElement
        heap.remove(heap.size - 1)
        siftDown(0)

        return minValue
    }

    private func siftUp(index: Int64) {
        var current = index
        while (current > 0) {
            let parent = (current - 1) / 2
            if (comparator(heap[current], heap[parent]) >= 0) {
                break
            }
            swap(current, parent)
            current = parent
        }
    }

    private func siftDown(index: Int64) {
        var current = index

        if (heap.isEmpty()) {
            return
        }

        while (true) {
            let leftChild = 2 * current + 1
            let rightChild = 2 * current + 2
            var minIndex = current

            if (leftChild < heap.size) {
                if (comparator(heap[leftChild], heap[minIndex]) < 0) {
                    minIndex = leftChild
                }
            }

            if (rightChild < heap.size) {
                if (comparator(heap[rightChild], heap[minIndex]) < 0) {
                    minIndex = rightChild
                }
            }

            if (minIndex == current) {
                break
            }

            swap(current, minIndex)
            current = minIndex
        }
    }

    private func swap(i: Int64, j: Int64) {
        let temp = heap[i]
        heap[i] = heap[j]
        heap[j] = temp
    }
}