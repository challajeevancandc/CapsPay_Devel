package com.capspay.dto.batch;

public class BatchEventDto {

    private Long batchId;

    public BatchEventDto(Long batchId) {
        this.batchId = batchId;
    }

    public Long getBatchId() {
        return batchId;
    }

    public void setBatchId(Long batchId) {
        this.batchId = batchId;
    }
}
