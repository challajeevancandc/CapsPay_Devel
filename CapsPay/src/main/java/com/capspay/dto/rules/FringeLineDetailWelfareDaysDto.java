package com.capspay.dto.rules;

public class FringeLineDetailWelfareDaysDto {
    private Integer fringeLineDetailWelfareDayId;
    private Integer fringeLineDetailId;
    private Integer partialShiftsInWeek;
    private Integer totalFringe;
    private Integer isDeleted;
    private Integer createdBy;
    private String createdOn;
    private Integer updatedBy;
    private String updatedOn;
    private Integer updateCount;

    public Integer getFringeLineDetailWelfareDayId() {
        return fringeLineDetailWelfareDayId;
    }

    public void setFringeLineDetailWelfareDayId(Integer fringeLineDetailWelfareDayId) {
        this.fringeLineDetailWelfareDayId = fringeLineDetailWelfareDayId;
    }

    public Integer getFringeLineDetailId() {
        return fringeLineDetailId;
    }

    public void setFringeLineDetailId(Integer fringeLineDetailId) {
        this.fringeLineDetailId = fringeLineDetailId;
    }

    public Integer getPartialShiftsInWeek() {
        return partialShiftsInWeek;
    }

    public void setPartialShiftsInWeek(Integer totalPartialShiftsInWeek) {
        this.partialShiftsInWeek = totalPartialShiftsInWeek;
    }

    public Integer getTotalFringe() {
        return totalFringe;
    }

    public void setTotalFringe(Integer totalFringe) {
        this.totalFringe = totalFringe;
    }

    public Integer getIsDeleted() {
        return isDeleted;
    }

    public void setIsDeleted(Integer isDeleted) {
        this.isDeleted = isDeleted;
    }

    public Integer getCreatedBy() {
        return createdBy;
    }

    public void setCreatedBy(Integer createdBy) {
        this.createdBy = createdBy;
    }

    public String getCreatedOn() {
        return createdOn;
    }

    public void setCreatedOn(String createdOn) {
        this.createdOn = createdOn;
    }

    public Integer getUpdatedBy() {
        return updatedBy;
    }

    public void setUpdatedBy(Integer updatedBy) {
        this.updatedBy = updatedBy;
    }

    public String getUpdatedOn() {
        return updatedOn;
    }

    public void setUpdatedOn(String updatedOn) {
        this.updatedOn = updatedOn;
    }

    public Integer getUpdateCount() {
        return updateCount;
    }

    public void setUpdateCount(Integer updateCount) {
        this.updateCount = updateCount;
    }
}
