package com.capspay.dto.batch;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import javax.validation.constraints.NotNull;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class PreInvoiceAuditUploadRequestDto {

    @NotNull
    private Integer eorId;
    @NotNull
    private Long batchId;

}
