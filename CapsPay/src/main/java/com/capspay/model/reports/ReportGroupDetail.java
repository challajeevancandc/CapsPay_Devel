package com.capspay.model.reports;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.FetchType;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.JoinColumn;
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.OneToOne;
import javax.persistence.Table;

@NamedQueries({
	@NamedQuery(name = "ReportGroupDetail.getReportGroupDetailListByReportGroup", 
			query="SELECT rg FROM ReportGroupDetail rg WHERE rg.deleted = 0 AND rg.reportGroupId = :reportGroupId "
					+ "ORDER BY rg.reportOrder ") 
	                      
})

@Entity
@Table(name = "Rp_Report_Group_Detail")
public class ReportGroupDetail implements Serializable {

	private static final long serialVersionUID = 2504639523349551887L;

	public static String GET_REPORT_GROUP_DETAIL_LIST_BY_REPORT_GROUP = "ReportGroupDetail.getReportGroupDetailListByReportGroup";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Report_Group_Detail_Id")
	private Integer reportGroupDetailId;

	@Column(name = "Report_Group_Id")
	private Integer reportGroupId;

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

	@OneToOne(orphanRemoval = true, fetch = FetchType.EAGER)
	@JoinColumn(name = "idreport", updatable = false, insertable = false)
	Report reportObj;

	public Integer getReportGroupDetailId() {
		return reportGroupDetailId;
	}

	public void setReportGroupDetailId(Integer reportGroupDetailId) {
		this.reportGroupDetailId = reportGroupDetailId;
	}

	public Integer getReportGroupId() {
		return reportGroupId;
	}

	public void setReportGroupId(Integer reportGroupId) {
		this.reportGroupId = reportGroupId;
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

	public Report getReportObj() {
		return reportObj;
	}

	public void setReportObj(Report reportObj) {
		this.reportObj = reportObj;
	}

}
