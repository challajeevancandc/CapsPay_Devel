package com.capspay.dto.common;

import java.io.Serializable;

public class ExternalRequestDto implements Serializable {

    private static final long serialVersionUID = 358175425820888826L;

    private Long payrollInputId;
    private Long batchId;
    private String packageTrackingId;
    private Integer updateUser;
    private String batchStatus;

    public Long getPayrollInputId() {
        return payrollInputId;
    }

    public void setPayrollInputId(Long payrollInputId) {
        this.payrollInputId = payrollInputId;
    }

    public Long getBatchId() {
        return batchId;
    }

    public void setBatchId(Long batchId) {
        this.batchId = batchId;
    }

    public String getPackageTrackingId() {
        return packageTrackingId;
    }

    public void setPackageTrackingId(String packageTrackingId) {
        this.packageTrackingId = packageTrackingId;
    }

    public Integer getUpdateUser() {
        return updateUser;
    }

    public void setUpdateUser(Integer updateUser) {
        this.updateUser = updateUser;
    }

    public String getBatchStatus() {
        return batchStatus;
    }

    public void setBatchStatus(String batchStatus) {
        this.batchStatus = batchStatus;
    }
}