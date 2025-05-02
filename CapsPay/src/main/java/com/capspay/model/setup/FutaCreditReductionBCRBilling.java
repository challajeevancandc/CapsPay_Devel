package com.capspay.model.setup;

import javax.persistence.*;
import java.io.Serializable;
import java.util.Date;
@NamedQueries({
        @NamedQuery(name = "FutaCreditReductionBCRBilling.getFutaCreditReductionBCRBillingList",
                query = "SELECT fcreductionbcrbilling FROM FutaCreditReductionBCRBilling fcreductionbcrbilling WHERE fcreductionbcrbilling.deleted = 0 ORDER BY fcreductionbcrbilling.state , fcreductionbcrbilling.year , fcreductionbcrbilling.effectiveDate , fcreductionbcrbilling.updateDatetime ")
})

@Entity
@Table(name = "Pr_Futa_Credit_Reduction_BCR_Billing")
public class FutaCreditReductionBCRBilling implements Serializable {

    private static final long serialVersionUID = -2792541879744772801L;
    public static final String GET_FUTA_CREDIT_REDUCTION_BCR_BILLING_LIST = "FutaCreditReductionBCRBilling.getFutaCreditReductionBCRBillingList";

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "Futa_Credit_Reduction_BCR_Billing_Id")
    private Integer futaCreditReductionBCRBillingId;

    @Column(name = "State")
    private String state;

    @Column(name = "Year")
    private Integer year;

    @Column(name = "Rate")
    private Double rate;

    @Column(name = "Effective_Date")
    private String effectiveDate;

    @Column(name = "Is_Deleted")
    private Integer deleted;

    @Column(name = "Update_Count")
    private Integer updateCount;

    @Column(name = "Created_On", updatable = false)
    private Date createDatetime;

    @Column(name = "Created_By")
    private Integer createdUser;

    @Column(name = "Updated_On")
    private Date updateDatetime;

    @Column(name = "Updated_By")
    private Integer updateUser;

    public Integer getFutaCreditReductionBCRBillingId() {
        return futaCreditReductionBCRBillingId;
    }

    public void setFutaCreditReductionBCRBillingId(Integer futaCreditReductionBCRBillingId) {
        this.futaCreditReductionBCRBillingId = futaCreditReductionBCRBillingId;
    }

    public String getState() {
        return state;
    }

    public void setState(String state) {
        this.state = state;
    }

    public Integer getYear() {
        return year;
    }

    public void setYear(Integer year) {
        this.year = year;
    }

    public Double getRate() {
        return rate;
    }

    public void setRate(Double rate) {
        this.rate = rate;
    }

    public String getEffectiveDate() {
        return effectiveDate;
    }

    public void setEffectiveDate(String effectiveDate) {
        this.effectiveDate = effectiveDate;
    }

    public Integer getDeleted() {
        return deleted;
    }

    public void setDeleted(Integer deleted) {
        this.deleted = deleted;
    }

    public Integer getUpdateCount() {
        return updateCount;
    }

    public void setUpdateCount(Integer updateCount) {
        this.updateCount = updateCount;
    }

    public Date getCreateDatetime() {
        return createDatetime;
    }

    public void setCreateDatetime(Date createDatetime) {
        this.createDatetime = createDatetime;
    }

    public Integer getCreatedUser() {
        return createdUser;
    }

    public void setCreatedUser(Integer createdUser) {
        this.createdUser = createdUser;
    }

    public Date getUpdateDatetime() {
        return updateDatetime;
    }

    public void setUpdateDatetime(Date updateDatetime) {
        this.updateDatetime = updateDatetime;
    }

    public Integer getUpdateUser() {
        return updateUser;
    }

    public void setUpdateUser(Integer updateUser) {
        this.updateUser = updateUser;
    }

}