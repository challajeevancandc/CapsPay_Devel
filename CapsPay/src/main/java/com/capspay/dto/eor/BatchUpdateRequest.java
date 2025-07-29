package com.capspay.dto.eor;

import lombok.Data;

import java.util.List;

@Data
public class BatchUpdateRequest {
    public String checkPrintDate;
    public List<String> batchIds;
}
