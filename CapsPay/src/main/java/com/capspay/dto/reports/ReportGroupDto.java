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

	private Long id;
	private String reportGroupCode;
	private String description;
	private Integer editCopies;
	private Integer invoiceCopies;
	private Integer isBreakOnCPJN;
	private Integer deleted = 0;
	private Integer updateCount;
	private Date updateDatetime;
	private Long updateUser;
	private Boolean success = false;

	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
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

	public Integer getIsBreakOnCPJN() {
		return isBreakOnCPJN;
	}

	public void setIsBreakOnCPJN(Integer isBreakOnCPJN) {
		this.isBreakOnCPJN = isBreakOnCPJN;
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

	public Boolean getSuccess() {
		return success;
	}

	public void setSuccess(Boolean success) {
		this.success = success;
	}

}
