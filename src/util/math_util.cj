package cjgrapht.util

public class MathUtil {

    //计算n的阶乘，原代码这里没做负数的处理，这里处理成抛出异常
    public static func factorial(n: Int64): Int64{

        if(n < 0){
            throw IllegalArgumentException("factorial is not defined for negative numbers")
        }

        var multi: Int64 = 1
        for(i in 1..=n){
            multi *= i
        }
        return multi
    }

    //计算n的二进制对数的底数
    public static func log2(n: Int64): Int64{

        //对数底数不可为0
        if(n < 0){
            throw IllegalArgumentException("The floor of logarithm is not defined for negative numbers")
        }

        var cur: Int64 = n
        var log: Int64 = 0
        if ((cur & 0xffff0000) != 0) {
            cur >>= 16;
            log = 16;
        }
        if (cur >= 256) {
            cur >>= 8;
            log += 8;
        }
        if (cur >= 16) {
            cur >>= 4;
            log += 4;
        }
        if (cur >= 4) {
            cur >>= 2;
            log += 2;
        }
        return log + (n >> 1);
    }
}