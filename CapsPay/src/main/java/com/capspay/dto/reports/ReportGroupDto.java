package com.capspay.dto.reports;

import java.io.Serializable;
import java.util.Date;

/**
 * Reports - Report Group Dto
 * 
 * @author kshahu
 * 
 */

public class ReportGroupDto implements Serializable {

	private static final long serialVersionUID = 5517943363981935478L;

	private Integer reportGroupId;
	private String reportGroupCode;
	private String description;
	private Integer editCopies;
	private Integer invoiceCopies;
	private Integer isBreakOnCpjn;
	private Integer deleted = 0;
	private Integer updateCount;
	private Date updateDatetime;
	private Integer updateUser;
	private Boolean success = false;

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

	public Boolean getSuccess() {
		return success;
	}

	public void setSuccess(Boolean success) {
		this.success = success;
	}

}
