package com.capspay.dto.common;
import lombok.Data;

@Data
public class FileNotesErrorsWarningsDto {
    private String fileName;
    private String fileReferenceId;
    private Long batchId;
    private Integer projectId;
    private Integer updateUser;
    private String fileType;
    private String sourceType;
    private Long sourceId;
    private String parentTable;
    private String notes;
    private String errors;
    private String warnings;
    private String workSheetName;
    private String fileFormat;
}
