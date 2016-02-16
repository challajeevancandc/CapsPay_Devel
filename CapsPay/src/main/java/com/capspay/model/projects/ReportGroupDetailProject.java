package com.capspay.model.projects;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "rp_report_group_detail_project")
public class ReportGroupDetailProject implements Serializable {

	private static final long serialVersionUID = 7216985384791839089L;
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Report_Group_Detail_Project_Id")
	private Integer reportGroupDetailProjectId;

	@Column(name = "Report_Group_Id")
	private Integer reportGroupId;
	
	@Column(name = "Project_Id")
	private Integer projectId;

	@Column(name = "Report_Id")
	private Integer reportId;

	@Column(name = "Report_Order")
	private Integer reportOrder;

	@Column(name = "Is_Break_Cost_Code")
	private Integer isBreakOnCostCode;

	@Column(name = "Is_Edit_Copies")
	private Integer editCopies;

	@Column(name = "Invoice_Copies")
	private Integer invoiceCopies;

	@Column(name = "Is_Batch_Copies")
	private Integer batchCopies;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	public Integer getReportGroupDetailProjectId() {
		return reportGroupDetailProjectId;
	}

	public void setReportGroupDetailProjectId(Integer reportGroupDetailProjectId) {
		this.reportGroupDetailProjectId = reportGroupDetailProjectId;
	}

	public Integer getReportGroupId() {
		return reportGroupId;
	}

	public void setReportGroupId(Integer reportGroupId) {
		this.reportGroupId = reportGroupId;
	}

	public Integer getProjectId() {
		return projectId;
	}

	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}

	public Integer getReportId() {
		return reportId;
	}

	public void setReportId(Integer reportId) {
		this.reportId = reportId;
	}

	public Integer getReportOrder() {
		return reportOrder;
	}

	public void setReportOrder(Integer reportOrder) {
		this.reportOrder = reportOrder;
	}

	public Integer getIsBreakOnCostCode() {
		return isBreakOnCostCode;
	}

	public void setIsBreakOnCostCode(Integer isBreakOnCostCode) {
		this.isBreakOnCostCode = isBreakOnCostCode;
	}

	public Integer getEditCopies() {
		return editCopies;
	}

	public void setEditCopies(Integer editCopies) {
		this.editCopies = editCopies;
	}

	public Integer getInvoiceCopies() {
		return invoiceCopies;
	}

	public void setInvoiceCopies(Integer invoiceCopies) {
		this.invoiceCopies = invoiceCopies;
	}

	public Integer getBatchCopies() {
		return batchCopies;
	}

	public void setBatchCopies(Integer batchCopies) {
		this.batchCopies = batchCopies;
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

}
