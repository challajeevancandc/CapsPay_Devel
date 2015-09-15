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
	                      query="SELECT r FROM ReportGroup r WHERE r.deleted = 0 ORDER BY r.reportGroupCode, r.description, r.editCopies, r.invoiceCopies "),
  	@NamedQuery(name="ReportGroup.getReportGroupComboList" , 
  	                      query="SELECT r FROM ReportGroup r WHERE r.deleted = 0  ORDER BY r.reportGroupCode ")	                      
})


@Entity
@Table(name = "rp_report_group")
public class ReportGroup implements Serializable {

	private static final long serialVersionUID = 6846005569907247160L;

	public static final String GET_REPORT_GROUP_LIST_BY_REPORTS = "ReportGroup.getReportGroupListByReports";
	public static final String GET_REPORT_GROUP_COMBO_LIST_BY_REPORTS = "ReportGroup.getReportGroupComboList";
	
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idReport_group")
	private Long reportGroupId;

	@Column(name = "report_group_code")
	private String reportGroupCode;

	@Column(name = "description")
	private String description;

	@Column(name = "edit_copies")
	private Integer editCopies;

	@Column(name = "invoice_copies")
	private Integer invoiceCopies;

	@Column(name = "is_break_on_cpjn")
	private Integer isBreakOnCpjn;

	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;

	public Long getReportGroupId() {
		return reportGroupId;
	}

	public void setReportGroupId(Long reportGroupId) {
		if(reportGroupId == null){
			this.reportGroupId = 0L; 
		}else{
			this.reportGroupId = reportGroupId;
		}
		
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
		if (updateCount == null) {
			this.updateCount = 0;
		} else {
			this.updateCount = updateCount + 1;
		}
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		Date today = new Date();
		if (updateDatetime == null) {
			this.updateDatetime = today;
		} else {
			this.updateDatetime = updateDatetime;
		}
	}

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

}
