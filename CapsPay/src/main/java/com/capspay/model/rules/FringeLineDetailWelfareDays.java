package com.capspay.model.rules;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;
import java.io.Serializable;
import java.util.Date;

@Entity
@Table(name = "Fr_Fringe_Line_Detail_Welfare_Days")
public class FringeLineDetailWelfareDays implements Serializable {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "Fringe_Line_Detail_Welfare_Day_Id ")
    private Integer fringeLineDetailWelfareDayId;
    @Column(name = "Fr_Fringe_Line_Detail_Id")
    private Integer fringeLineDetailId;
    @Column(name = "Partial_Shifts_In_Week")
    private Integer partialShiftsInWeek;
    @Column(name = "Welfare_Days")
    private Integer totalFringe;
    @Column(name = "Is_Deleted")
   private Integer isDeleted;
    @Column(name = "Created_By")
    private Integer createdBy;
    @Column(name = "Created_On")
    private Date createdOn;
    @Column(name = "Updated_By")
    private Integer updatedBy;
    @Column(name = "Updated_On")
    private Date updatedOn;
    @Column(name = "Update_Count")
    private Integer updateCount;
    public Integer getFringeLineDetailWelfareDayId() {return fringeLineDetailWelfareDayId;}
    public void setFringeLineDetailWelfareDayId(Integer fringeLineDetailWelfareDayId) {this.fringeLineDetailWelfareDayId = fringeLineDetailWelfareDayId;}
    public Integer getFringeLineDetailId() {return fringeLineDetailId;}
    public void setFringeLineDetailId(Integer fringeLineDetailId) {this.fringeLineDetailId = fringeLineDetailId;}
    public Integer getPartialShiftsInWeek() {return partialShiftsInWeek;}
    public void setPartialShiftsInWeek(Integer partialShiftsInWeek) {this.partialShiftsInWeek = partialShiftsInWeek;}
    public Integer getTotalFringe() {return totalFringe;}
    public void setTotalFringe(Integer totalFringe) {this.totalFringe = totalFringe;}
    public Integer getIsDeleted() {return isDeleted;}
    public void setIsDeleted(Integer isDeleted) {this.isDeleted = isDeleted;}
    public Integer getCreatedBy() {return createdBy;}
    public void setCreatedBy(Integer createdBy) {this.createdBy = createdBy;}
    public Date getCreatedOn() {return createdOn;}
    public void setCreatedOn(Date createdOn) {this.createdOn = createdOn;}
    public Integer getUpdatedBy() {return updatedBy;}

    public void setUpdatedBy(Integer updatedBy) {this.updatedBy = updatedBy;}

    public Date getUpdatedOn() {return updatedOn;}

    public void setUpdatedOn(Date updatedOn) {this.updatedOn = updatedOn;}

    public Integer getUpdateCount() {return updateCount;}

    public void setUpdateCount(Integer updateCount) {this.updateCount = updateCount;}
}

