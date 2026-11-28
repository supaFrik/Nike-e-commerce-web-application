package vn.demo.nike.shared.dto;

import com.fasterxml.jackson.annotation.JsonInclude;

import java.util.Collections;
import java.util.List;

@JsonInclude(JsonInclude.Include.NON_NULL)
public record ErrorResponse(
        int status,
        String message,
        Long timestamp,
        String code,
        String path,
        List<FieldErrorDetail> errors
) {
    public record FieldErrorDetail(String field, String message) {}

    public ErrorResponse(int status, String message, Long timestamp) {
        this(status, message, timestamp, null, null, Collections.emptyList());
    }

    public ErrorResponse(int status, String message, Long timestamp, String code) {
        this(status, message, timestamp, code, null, Collections.emptyList());
    }

    public ErrorResponse(int status, String message, Long timestamp, String code, List<FieldErrorDetail> errors) {
        this(status, message, timestamp, code, null, errors != null ? errors : Collections.emptyList());
    }
}
