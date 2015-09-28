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
@Table(name = "rp_report_group_detail")
public class ReportGroupDetail implements Serializable {

	private static final long serialVersionUID = 2504639523349551887L;

	public static String GET_REPORT_GROUP_DETAIL_LIST_BY_REPORT_GROUP = "ReportGroupDetail.getReportGroupDetailListByReportGroup";
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idReport_group_detail")
	private Long reportGroupDetailId;

	@Column(name = "idReport_group")
	private Long reportGroupId;

	@Column(name = "idReport")
	private Long reportId;

	@Column(name = "report_order")
	private Integer reportOrder;

	@Column(name = "is_break_cost_code")
	private Integer isBreakOnCostCode;

	@Column(name = "edit_copies")
	private Integer editCopies;

	@Column(name = "invoice_copies")
	private Integer invoiceCopies;

	@Column(name = "batch_copies")
	private Integer batchCopies;

	@Column(name = "Deleted")
	private Integer deleted;

	@Column(name = "update_count")
	private Integer updateCount;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;
	
	@OneToOne(orphanRemoval = true, fetch = FetchType.EAGER)
	@JoinColumn(name = "idreport", updatable = false, insertable = false)
	Report reportObj;

	public Long getReportGroupDetailId() {
		return reportGroupDetailId;
	}

	public void setReportGroupDetailId(Long reportGroupDetailId) {
		this.reportGroupDetailId = reportGroupDetailId;
	}

	public Long getReportGroupId() {
		return reportGroupId;
	}

	public void setReportGroupId(Long reportGroupId) {
		this.reportGroupId = reportGroupId;
	}

	public Long getReportId() {
		return reportId;
	}

	public void setReportId(Long reportId) {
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

	public Report getReportObj() {
		return reportObj;
	}

	public void setReportObj(Report reportObj) {
		this.reportObj = reportObj;
	}

}
