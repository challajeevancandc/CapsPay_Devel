package com.capspay.dto.setup;

import java.io.Serializable;
import java.util.Date;

public class FutaCreditReductionBCRDto implements Serializable {

    private static final long serialVersionUID = 2556185271932164174L;

    private Integer futaCreditReductionBCRBillingId;
    private String state;
    private Integer year;
    private Double rate;
    private String effectiveDate;
    private Integer deleted = 0;
    private Integer updateCount = 0;
    private Date updateDatetime;
    private Integer updateUser;
    private String message = "";
    private String userId;
    private Integer count = 0;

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

    public String getMessage() {
        return message;
    }

    public void setMessage(String message) {
        this.message = message;
    }

    public String getUserId() {
        return userId;
    }

    public void setUserId(String userId) {
        this.userId = userId;
    }

    public Integer getCount() {
        return count;
    }

    public void setCount(Integer count) {
        this.count = count;
    }
}
