package com.capspay.dto.eor;

import com.fasterxml.jackson.annotation.JsonFormat;

import java.util.Date;

public class EorEmployeeW4StateDto {

    private Long eorEmployeeW4StateId;
    private Integer eorEmployeeId;
    private String state;
    private String effectiveDate;
    private String internalParamName;
    private String paramValue;
    private Integer deleted;
    private Integer updateCount;
    private Integer updateUser;
    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "yyyy-MM-dd HH:mm:ss")
    private Date updateDatetime;
    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "yyyy-MM-dd HH:mm:ss")
    private Date createDatetime;
    private Integer isCurrentStateW4;
    private Long lastPayrollInputId;

    public Long getEorEmployeeW4StateId() {
        return this.eorEmployeeW4StateId;
    }

    public void setEorEmployeeW4StateId(final Long eorEmployeeW4StateId) {
        this.eorEmployeeW4StateId = eorEmployeeW4StateId;
    }

    public Integer getEorEmployeeId() {
        return this.eorEmployeeId;
    }

    public void setEorEmployeeId(final Integer eorEmployeeId) {
        this.eorEmployeeId = eorEmployeeId;
    }

    public String getState() {
        return this.state;
    }

    public void setState(final String state) {
        this.state = state;
    }

    public String getEffectiveDate() {
        return this.effectiveDate;
    }

    public void setEffectiveDate(final String effectiveDate) {
        this.effectiveDate = effectiveDate;
    }

    public String getInternalParamName() {
        return this.internalParamName;
    }

    public void setInternalParamName(final String internalParamName) {
        this.internalParamName = internalParamName;
    }

    public String getParamValue() {
        return this.paramValue;
    }

    public void setParamValue(final String paramValue) {
        this.paramValue = paramValue;
    }

    public Integer getDeleted() {
        return this.deleted;
    }

    public void setDeleted(final Integer deleted) {
        this.deleted = deleted;
    }

    public Integer getUpdateCount() {
        return this.updateCount;
    }

    public void setUpdateCount(final Integer updateCount) {
        this.updateCount = updateCount;
    }

    public Integer getUpdateUser() {
        return this.updateUser;
    }

    public void setUpdateUser(final Integer updateUser) {
        this.updateUser = updateUser;
    }

    public Date getUpdateDatetime() {
        return this.updateDatetime;
    }

    public void setUpdateDatetime(final Date updateDatetime) {
        this.updateDatetime = updateDatetime;
    }

    public Date getCreateDatetime() {
        return this.createDatetime;
    }

    public void setCreateDatetime(final Date createDatetime) {
        this.createDatetime = createDatetime;
    }

    public Integer getIsCurrentStateW4() {
        return this.isCurrentStateW4;
    }

    public void setIsCurrentStateW4(final Integer isCurrentStateW4) {
        this.isCurrentStateW4 = isCurrentStateW4;
    }

    public Long getLastPayrollInputId() {
        return this.lastPayrollInputId;
    }

    public void setLastPayrollInputId(final Long lastPayrollInputId) {
        this.lastPayrollInputId = lastPayrollInputId;
    }
}
