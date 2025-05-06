package com.capspay.dto.timecard;

import com.capspay.utils.PaymentTypeEnum;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.ArrayList;
import java.util.List;

public class ImportTimecardDto {

    private String batchId;

    private String excelImportId;

    private String fileName;

    private String studioFileReferenceId;

    private OffsetDateTime studioFileUploadedDateTime;

    private String studioFileStatus;

    private String uploadedUserName;

    private String timeZone;

    private String excelImportFileId;

    private String studioS3BucketName;

    private String studioS3BucketURL;

    private List<String> errors;

    private List<String> warnings;

    private List<String> notes;

    private String employeeType;

    private String employeeTypeId;

    private String fullName;

    private String ssn;

    private String employeeId;

    private BigDecimal estimatedGross;

    private PaymentTypeEnum paymentType;

    private String unionLocalId;

    private List<ImportTimecardDetailsDto> timecardDetailImportDtos;

    private List<ImportDeductionsDto> deductions;

    public ImportTimecardDto() {
    }

    public ImportTimecardDto batchId(String batchId) {
        this.batchId = batchId;
        return this;
    }

    public String getBatchId() {
        return batchId;
    }

    public void setBatchId(String batchId) {
        this.batchId = batchId;
    }

    public ImportTimecardDto excelImportId(String excelImportId) {
        this.excelImportId = excelImportId;
        return this;
    }

    public String getExcelImportId() {
        return excelImportId;
    }

    public void setExcelImportId(String excelImportId) {
        this.excelImportId = excelImportId;
    }

    public ImportTimecardDto fileName(String fileName) {
        this.fileName = fileName;
        return this;
    }

    public String getFileName() {
        return fileName;
    }

    public void setFileName(String fileName) {
        this.fileName = fileName;
    }

    public ImportTimecardDto studioFileReferenceId(String studioFileReferenceId) {
        this.studioFileReferenceId = studioFileReferenceId;
        return this;
    }

    public String getStudioFileReferenceId() {
        return studioFileReferenceId;
    }

    public void setStudioFileReferenceId(String studioFileReferenceId) {
        this.studioFileReferenceId = studioFileReferenceId;
    }

    public ImportTimecardDto studioFileUploadedDateTime(OffsetDateTime studioFileUploadedDateTime) {
        this.studioFileUploadedDateTime = studioFileUploadedDateTime;
        return this;
    }

    public OffsetDateTime getStudioFileUploadedDateTime() {
        return studioFileUploadedDateTime;
    }

    public void setStudioFileUploadedDateTime(OffsetDateTime studioFileUploadedDateTime) {
        this.studioFileUploadedDateTime = studioFileUploadedDateTime;
    }

    public ImportTimecardDto studioFileStatus(String studioFileStatus) {
        this.studioFileStatus = studioFileStatus;
        return this;
    }

    public String getStudioFileStatus() {
        return studioFileStatus;
    }

    public void setStudioFileStatus(String studioFileStatus) {
        this.studioFileStatus = studioFileStatus;
    }

    public ImportTimecardDto uploadedUserName(String uploadedUserName) {
        this.uploadedUserName = uploadedUserName;
        return this;
    }

    public String getUploadedUserName() {
        return uploadedUserName;
    }

    public void setUploadedUserName(String uploadedUserName) {
        this.uploadedUserName = uploadedUserName;
    }

    public ImportTimecardDto timeZone(String timeZone) {
        this.timeZone = timeZone;
        return this;
    }

    public String getTimeZone() {
        return timeZone;
    }

    public void setTimeZone(String timeZone) {
        this.timeZone = timeZone;
    }

    public ImportTimecardDto excelImportFileId(String excelImportFileId) {
        this.excelImportFileId = excelImportFileId;
        return this;
    }

    public String getExcelImportFileId() {
        return excelImportFileId;
    }

    public void setExcelImportFileId(String excelImportFileId) {
        this.excelImportFileId = excelImportFileId;
    }

    public ImportTimecardDto studioS3BucketName(String studioS3BucketName) {
        this.studioS3BucketName = studioS3BucketName;
        return this;
    }

    public String getStudioS3BucketName() {
        return studioS3BucketName;
    }

    public void setStudioS3BucketName(String studioS3BucketName) {
        this.studioS3BucketName = studioS3BucketName;
    }

    public ImportTimecardDto studioS3BucketURL(String studioS3BucketURL) {
        this.studioS3BucketURL = studioS3BucketURL;
        return this;
    }

    public String getStudioS3BucketURL() {
        return studioS3BucketURL;
    }

    public void setStudioS3BucketURL(String studioS3BucketURL) {
        this.studioS3BucketURL = studioS3BucketURL;
    }

    public ImportTimecardDto errors(List<String> errors) {
        this.errors = errors;
        return this;
    }

    public ImportTimecardDto addErrorsItem(String errorsItem) {
        if (this.errors == null) {
            this.errors = new ArrayList<>();
        }
        this.errors.add(errorsItem);
        return this;
    }

    public List<String> getErrors() {
        return errors;
    }

    public void setErrors(List<String> errors) {
        this.errors = errors;
    }

    public ImportTimecardDto warnings(List<String> warnings) {
        this.warnings = warnings;
        return this;
    }

    public ImportTimecardDto addWarningsItem(String warningsItem) {
        if (this.warnings == null) {
            this.warnings = new ArrayList<>();
        }
        this.warnings.add(warningsItem);
        return this;
    }

    public List<String> getWarnings() {
        return warnings;
    }

    public void setWarnings(List<String> warnings) {
        this.warnings = warnings;
    }

    public ImportTimecardDto notes(List<String> notes) {
        this.notes = notes;
        return this;
    }

    public ImportTimecardDto addNotesItem(String notesItem) {
        if (this.notes == null) {
            this.notes = new ArrayList<>();
        }
        this.notes.add(notesItem);
        return this;
    }

    public List<String> getNotes() {
        return notes;
    }

    public void setNotes(List<String> notes) {
        this.notes = notes;
    }

    public ImportTimecardDto employeeType(String employeeType) {
        this.employeeType = employeeType;
        return this;
    }

    public String getEmployeeType() {
        return employeeType;
    }

    public void setEmployeeType(String employeeType) {
        this.employeeType = employeeType;
    }

    public ImportTimecardDto employeeTypeId(String employeeTypeId) {

        this.employeeTypeId = employeeTypeId;
        return this;
    }

    public String getEmployeeTypeId() {
        return employeeTypeId;
    }

    public void setEmployeeTypeId(String employeeTypeId) {
        this.employeeTypeId = employeeTypeId;
    }

    public ImportTimecardDto fullName(String fullName) {

        this.fullName = fullName;
        return this;
    }

    public String getFullName() {
        return fullName;
    }

    public void setFullName(String fullName) {
        this.fullName = fullName;
    }

    public ImportTimecardDto ssn(String ssn) {

        this.ssn = ssn;
        return this;
    }

    public String getSsn() {
        return ssn;
    }

    public void setSsn(String ssn) {
        this.ssn = ssn;
    }

    public ImportTimecardDto employeeId(String employeeId) {

        this.employeeId = employeeId;
        return this;
    }

    public String getEmployeeId() {
        return employeeId;
    }

    public void setEmployeeId(String employeeId) {
        this.employeeId = employeeId;
    }

    public ImportTimecardDto estimatedGross(BigDecimal estimatedGross) {

        this.estimatedGross = estimatedGross;
        return this;
    }

    public BigDecimal getEstimatedGross() {
        return estimatedGross;
    }

    public void setEstimatedGross(BigDecimal estimatedGross) {
        this.estimatedGross = estimatedGross;
    }

    public ImportTimecardDto paymentType(PaymentTypeEnum paymentType) {

        this.paymentType = paymentType;
        return this;
    }

    public PaymentTypeEnum getPaymentType() {
        return paymentType;
    }

    public void setPaymentType(PaymentTypeEnum paymentType) {
        this.paymentType = paymentType;
    }

    public ImportTimecardDto unionLocalId(String unionLocalId) {

        this.unionLocalId = unionLocalId;
        return this;
    }

    public String getUnionLocalId() {
        return unionLocalId;
    }

    public void setUnionLocalId(String unionLocalId) {
        this.unionLocalId = unionLocalId;
    }

    public ImportTimecardDto timecardDetails(List<ImportTimecardDetailsDto> timecardDetailImportDtos) {

        this.timecardDetailImportDtos = timecardDetailImportDtos;
        return this;
    }

    public ImportTimecardDto addTimecardDetailsItem(ImportTimecardDetailsDto importTimecardDetailsDtoItem) {
        if (this.timecardDetailImportDtos == null) {
            this.timecardDetailImportDtos = new ArrayList<>();
        }
        this.timecardDetailImportDtos.add(importTimecardDetailsDtoItem);
        return this;
    }

    public List<ImportTimecardDetailsDto> getTimecardDetails() {
        return timecardDetailImportDtos;
    }

    public void setTimecardDetails(List<ImportTimecardDetailsDto> timecardDetailImportDtos) {
        this.timecardDetailImportDtos = timecardDetailImportDtos;
    }

    public ImportTimecardDto deductions(List<ImportDeductionsDto> deductions) {

        this.deductions = deductions;
        return this;
    }

    public ImportTimecardDto addDeductionsItem(ImportDeductionsDto importDeductionsDtoItem) {
        if (this.deductions == null) {
            this.deductions = new ArrayList<>();
        }
        this.deductions.add(importDeductionsDtoItem);
        return this;
    }

    public List<ImportDeductionsDto> getDeductions() {
        return deductions;
    }

    public void setDeductions(List<ImportDeductionsDto> deductions) {
        this.deductions = deductions;
    }
}