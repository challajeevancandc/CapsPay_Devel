package com.capspay.dto.mastertax;

import lombok.Data;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

@Data
public class FileHeader {
    private char recordType;      // e.g. '1' for 100 record
    private String subType;       // subtype if applicable
    private String customerId;    // client/customer ID
    private String field4;        // extra field (depends on spec)
    private String processDate;   // yyyymmdd
    private String processTime;   // hhmmss
    private String fileType;      // e.g. "RTS"
    private String version;       // file format version
    private String field9;        // reserved/extra

    public FileHeader(char recordType, String subType, String customerId,
                      String field4, String fileType, String version, String field9) {
        this.recordType = recordType;
        this.subType = subType;
        this.customerId = customerId;
        this.field4 = field4;

        LocalDateTime now = LocalDateTime.now();
        this.processDate = now.format(DateTimeFormatter.ofPattern("yyyyMMdd"));
        this.processTime = now.format(DateTimeFormatter.ofPattern("HHmmss"));

        this.fileType = fileType;
        this.version = version;
        this.field9 = field9;
    }

    public String getRecord() {
        // Match your RTS flat-file format. Example:
        return String.format("%c00|%s|%s|%s|%s|%s|%s|%s|%s",
                recordType, subType, customerId, field4,
                processDate, processTime, fileType, version, field9);
    }
}
