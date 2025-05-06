package com.capspay.dto.timecard;

import java.time.LocalDate;

public class ImportTimecardDetailsDto {

    private LocalDate startDate;

    private LocalDate endDate;

    private LocalDate workDate;

    private ImportProjectWorkLocationDto projectWorkLocation;

    private String scheduleId;

    private String scheduleOccupationId;

    private ImportCostCodeDto costCode;

    private ImportPaytypeDto paytype;

    public ImportTimecardDetailsDto() {
    }

    public ImportTimecardDetailsDto startDate(LocalDate startDate) {
        this.startDate = startDate;
        return this;
    }

    public LocalDate getStartDate() {
        return startDate;
    }

    public void setStartDate(LocalDate startDate) {
        this.startDate = startDate;
    }

    public ImportTimecardDetailsDto endDate(LocalDate endDate) {
        this.endDate = endDate;
        return this;
    }

    public LocalDate getEndDate() {
        return endDate;
    }

    public void setEndDate(LocalDate endDate) {
        this.endDate = endDate;
    }

    public ImportTimecardDetailsDto workDate(LocalDate workDate) {
        this.workDate = workDate;
        return this;
    }

    public LocalDate getWorkDate() {
        return workDate;
    }

    public void setWorkDate(LocalDate workDate) {
        this.workDate = workDate;
    }

    public ImportTimecardDetailsDto projectWorkLocation(ImportProjectWorkLocationDto projectWorkLocation) {
        this.projectWorkLocation = projectWorkLocation;
        return this;
    }

    public ImportProjectWorkLocationDto getProjectWorkLocation() {
        return projectWorkLocation;
    }

    public void setProjectWorkLocation(ImportProjectWorkLocationDto projectWorkLocation) {
        this.projectWorkLocation = projectWorkLocation;
    }

    public ImportTimecardDetailsDto scheduleId(String scheduleId) {
        this.scheduleId = scheduleId;
        return this;
    }

    public String getScheduleId() {
        return scheduleId;
    }

    public void setScheduleId(String scheduleId) {
        this.scheduleId = scheduleId;
    }

    public ImportTimecardDetailsDto scheduleOccupationId(String scheduleOccupationId) {
        this.scheduleOccupationId = scheduleOccupationId;
        return this;
    }

    public String getScheduleOccupationId() {
        return scheduleOccupationId;
    }

    public void setScheduleOccupationId(String scheduleOccupationId) {
        this.scheduleOccupationId = scheduleOccupationId;
    }

    public ImportTimecardDetailsDto costCode(ImportCostCodeDto costCode) {

        this.costCode = costCode;
        return this;
    }

    public ImportCostCodeDto getCostCode() {
        return costCode;
    }

    public void setCostCode(ImportCostCodeDto costCode) {
        this.costCode = costCode;
    }

    public ImportTimecardDetailsDto paytype(ImportPaytypeDto paytype) {
        this.paytype = paytype;
        return this;
    }

    public ImportPaytypeDto getPaytype() {
        return paytype;
    }

    public void setPaytype(ImportPaytypeDto paytype) {
        this.paytype = paytype;
    }
}