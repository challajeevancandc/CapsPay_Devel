package com.capspay.dto.common;

import java.io.Serializable;

public class ExternalRequestDto implements Serializable {

    private static final long serialVersionUID = 358175425820888826L;

    private Long payrollInputId;
    private String packageTrackingId;
    private String ssn;
    private Long batchId;
    private Integer updateUser;
    private Long updatePayrollInputId;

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

    public String getSsn() {
        return ssn;
    }

    public void setSsn(String ssn) {
        this.ssn = ssn;
    }

    public Integer getUpdateUser() {
        return updateUser;
    }

    public void setUpdateUser(Integer updateUser) {
        this.updateUser = updateUser;
    }

    public Long getUpdatePayrollInputId() {
        return updatePayrollInputId;
    }

    public void setUpdatePayrollInputId(Long updatePayrollInputId) {
        this.updatePayrollInputId = updatePayrollInputId;
    }
}