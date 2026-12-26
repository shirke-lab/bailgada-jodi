package com.bailgada.common;

import org.springframework.http.HttpStatus;

/**
 * व्यवसाय-स्तरीय त्रुटी (वापरकर्त्याला दाखवण्यायोग्य संदेशासह).
 */
public class BusinessException extends RuntimeException {

    private final HttpStatus status;

    public BusinessException(String message) {
        this(HttpStatus.BAD_REQUEST, message);
    }

    public BusinessException(HttpStatus status, String message) {
        super(message);
        this.status = status;
    }

    public HttpStatus getStatus() {
        return status;
    }
}
