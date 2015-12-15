package com.capspay.model.reports;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.Table;

/**
 * Reports - Report Group Model
 * 
 * @author kshahu
 * 
 */
@NamedQueries({
	@NamedQuery(name="ReportGroup.getReportGroupListByReports" , 
	                      query="SELECT r FROM ReportGroup r WHERE r.deleted = 0 ORDER BY r.reportGroupCode, r.description, r.editCopies, r.invoiceCopies ")                  
})

@Entity
@Table(name = "Rp_Report_Group")
public class ReportGroup implements Serializable {

	private static final long serialVersionUID = 6846005569907247160L;

	public static final String GET_REPORT_GROUP_LIST_BY_REPORTS = "ReportGroup.getReportGroupListByReports";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Report_Group_Id")
	private Integer reportGroupId;

	@Column(name = "Report_Group_Code")
	private String reportGroupCode;

	@Column(name = "Description")
	private String description;

	@Column(name = "Is_Edit_Copies")
	private Integer editCopies;

	@Column(name = "Invoice_Copies")
	private Integer invoiceCopies;

	@Column(name = "Is_Break_On_Cpjn")
	private Integer isBreakOnCpjn;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	public Integer getReportGroupId() {
		return reportGroupId;
	}

	public void setReportGroupId(Integer reportGroupId) {
		this.reportGroupId = reportGroupId;
	}

	public String getReportGroupCode() {
		return reportGroupCode;
	}

	public void setReportGroupCode(String reportGroupCode) {
		this.reportGroupCode = reportGroupCode;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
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

	public Integer getIsBreakOnCpjn() {
		return isBreakOnCpjn;
	}

	public void setIsBreakOnCpjn(Integer isBreakOnCpjn) {
		this.isBreakOnCpjn = isBreakOnCpjn;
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
