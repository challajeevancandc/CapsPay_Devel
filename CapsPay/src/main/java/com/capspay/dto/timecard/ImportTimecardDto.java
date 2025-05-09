package com.capspay.dto.timecard;

import com.capspay.model.eor.TimecardMessage;
import com.capspay.utils.PaymentTypeEnum;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.ArrayList;
import java.util.List;

public class ImportTimecardDto {

    private String batchId;

    private String source;

    private String packageTrackingId;

    private String externalReferenceId;

    private Integer updateUser;

    private List<TimecardMessage> messages;
    private List<TimecardMessage> errormessages;
    private List<TimecardMessage> warningmessages;
    private List<TimecardMessage> notesmessages;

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

    public ImportTimecardDto source(String source) {
        this.source = source;
        return this;
    }

    public String getSource() {
        return source;
    }

    public void setSource(String source) {
        this.source = source;
    }

    public ImportTimecardDto packageTrackingId(String packageTrackingId) {
        this.packageTrackingId = packageTrackingId;
        return this;
    }

    public String getPackageTrackingId() {
        return packageTrackingId;
    }

    public void setPackageTrackingId(String packageTrackingId) {
        this.packageTrackingId = packageTrackingId;
    }

    public ImportTimecardDto externalReferenceId(String externalReferenceId) {
        this.externalReferenceId = externalReferenceId;
        return this;
    }

    public String getExternalReferenceId() {
        return externalReferenceId;
    }

    public void setExternalReferenceId(String externalReferenceId) {
        this.externalReferenceId = externalReferenceId;
    }

    public ImportTimecardDto updateUser(Integer updateUser) {
        this.updateUser = updateUser;
        return this;
    }

    public Integer getUpdateUser() {
        return updateUser;
    }

    public void setUpdateUser(Integer updateUser) {
        this.updateUser = updateUser;
    }

    public ImportTimecardDto messages(List<TimecardMessage> messages) {
        this.messages = messages;
        return this;
    }

    public ImportTimecardDto addMessageItem(TimecardMessage message) {
        if (this.messages == null) {
            this.messages = new ArrayList<>();
        }
        this.messages.add(message);
        return this;
    }

    public List<TimecardMessage> getMessages() {
        return messages;
    }

    public void setMessages(List<TimecardMessage> messages) {
        this.messages = messages;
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