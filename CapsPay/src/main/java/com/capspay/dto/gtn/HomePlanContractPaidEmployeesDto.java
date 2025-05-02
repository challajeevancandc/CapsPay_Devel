package com.capspay.dto.gtn;

import javax.persistence.Column;

public class HomePlanContractPaidEmployeesDto {
    private static final long serialVersionUID = 2269821570744625161L;

    private Integer eorEmployeeId;

    private Integer unionLocalId;

    private Integer contractId;

    private Integer isDeleted;

    private String createdOn;

    private Integer createdBy;

    private String updatedOn;

    private Integer updatedBy;

    public Integer getEorEmployeeId() {
        return eorEmployeeId;
    }

    public void setEorEmployeeId(Integer eorEmployeeId) {
        this.eorEmployeeId = eorEmployeeId;
    }

    public Integer getUnionLocalId() {
        return unionLocalId;
    }

    public void setUnionLocalId(Integer unionLocalId) {
        this.unionLocalId = unionLocalId;
    }

    public Integer getContractId() {
        return contractId;
    }

    public void setContractId(Integer contractId) {
        this.contractId = contractId;
    }

    public Integer getIsDeleted() {
        return isDeleted;
    }

    public void setIsDeleted(Integer isDeleted) {
        this.isDeleted = isDeleted;
    }

    public String getCreatedOn() {
        return createdOn;
    }

    public void setCreatedOn(String createdOn) {
        this.createdOn = createdOn;
    }

    public Integer getCreatedBy() {
        return createdBy;
    }

    public void setCreatedBy(Integer createdBy) {
        this.createdBy = createdBy;
    }

    public String getUpdatedOn() {
        return updatedOn;
    }

    public void setUpdatedOn(String updatedOn) {
        this.updatedOn = updatedOn;
    }

    public Integer getUpdatedBy() {
        return updatedBy;
    }

    public void setUpdatedBy(Integer updatedBy) {
        this.updatedBy = updatedBy;
    }
}
