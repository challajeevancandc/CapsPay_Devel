package com.capspay.model.common;

import lombok.Getter;
import lombok.Setter;

import javax.persistence.*;
import java.util.Date;

@Entity
@Table(name = "Symmetry_Tax_Log")
@Setter
@Getter


public class SymmetryTaxLog {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)

    @Column(name = "Symmetry_Tax_Log_Id")
    private Long symmetryTaxLogId;

    @Column(name = "Invoice_Group_Id")
    private Long invoiceGroupId;

    @Column(name = "Eor_Employee_Id")
    private Integer eorEmployeeId;

    @Column(name = "Log_Msg")
    private String logMsg;

    @Column(name = "Created_On")
    private Date createdOn;

    @Column(name = "Created_By")
    private String createdBy;

    @Column(name = "Timecard_Header_Id")
    private Long timecardHeaderId;


    public Long getSymmetryTaxLogId() {
        return symmetryTaxLogId;
    }

    public void setSymmetryTaxLogId(Long symmetryTaxLogId) {
        this.symmetryTaxLogId = symmetryTaxLogId;
    }

    public Long getInvoiceGroupId() {
        return invoiceGroupId;
    }

    public void setInvoiceGroupId(Long invoiceGroupId) {
        this.invoiceGroupId = invoiceGroupId;
    }

    public Integer getEorEmployeeId() {
        return eorEmployeeId;
    }

    public void setEorEmployeeId(Integer eorEmployeeId) {
        this.eorEmployeeId = eorEmployeeId;
    }

    public String getLogMsg() {
        return logMsg;
    }

    public void setLogMsg(String logMsg) {
        this.logMsg = logMsg;
    }

    public Date getCreatedOn() {
        return createdOn;
    }

    public void setCreatedOn(Date createdOn) {
        this.createdOn = createdOn;
    }

    public String getCreatedBy() {
        return createdBy;
    }

    public void setCreatedBy(String createdBy) {
        this.createdBy = createdBy;
    }
    public Long getTimecardHeaderId() { return timecardHeaderId;}

    public void setTimecardHeaderId(Long timecardHeaderId) { this.timecardHeaderId = timecardHeaderId;}
}
