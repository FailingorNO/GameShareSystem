package com.gameshare.util;

/** 可直接展示给用户的业务校验异常。 */
public class BizException extends RuntimeException {
    public BizException(String message) {
        super(message);
    }
}
