package com.capspay.model.gtn;

import javax.persistence.*;
import java.io.Serializable;

@Entity
@Table(name = "Home_Plan_Contract_Paid_Employees")
public class HomePlanContractPaidEmployees implements Serializable {
    private static final long serialVersionUID = 1L;

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "Home_Plan_Contract_Paid_Employee_Id")
    private Long homePlanContractPaidEmployeeId;

    @Column(name = "Eor_Employee_Id")
    private Integer eorEmployeeId;

    @Column(name = "Union_Local_Id")
    private Integer unionLocalId;

    @Column(name = "Contract_Id")
    private Integer contractId;

    @Column(name = "Is_Deleted")
    private Integer isDeleted;

    @Column(name = "Created_On", updatable = false)
    private String createdOn;

    @Column(name = "Created_By", updatable = false)
    private Integer createdBy;

    @Column(name="Updated_On")
    private String updatedOn;

    @Column(name="Updated_By")
    private Integer updatedBy;

    public Long getHomePlanContractPaidEmployeeId() {
        return homePlanContractPaidEmployeeId;
    }

    public void setHomePlanContractPaidEmployeeId(Long homePlanContractPaidEmployeeId) {
        this.homePlanContractPaidEmployeeId = homePlanContractPaidEmployeeId;
    }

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
