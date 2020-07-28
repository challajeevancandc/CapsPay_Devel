package com.capspay.model.system;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Schedule_Error_Log")
public class ScheduleErrorLog implements Serializable {
	
	// This category from Checkstub reports
	public static final String CHECKSTUB_REPORTS_CATEGORY_TYPE="FMS_Checkstub_Upload";
	
	// This category from INVOICE reports
	public static final String INVOICE_REPORTS_CATEGORY_TYPE="FMS_Invoice_Upload";
	
	/**
	 * 
	 */
	private static final long serialVersionUID = 1L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Audit_Id")
	private Integer auditId;
	
	@Column(name = "Category_Id")
	private String categoryId;

	@Column(name = "Error_Message")
	private String errorMessage;

	@Column(name = "Updated_On")
	private Date updateDatetime;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;
	
	@Column(name= "Category_Type")
	private Integer categoryType;

	public Integer getAuditId() {
		return auditId;
	}

	public void setAuditId(Integer auditId) {
		this.auditId = auditId;
	}

	public String getCategoryId() {
		return categoryId;
	}

	public void setCategoryId(String categoryId) {
		this.categoryId = categoryId;
	}

	public String getErrorMessage() {
		return errorMessage;
	}

	public void setErrorMessage(String errorMessage) {
		this.errorMessage = errorMessage;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Integer getCategoryType() {
		return categoryType;
	}

	public void setCategoryType(Integer categoryType) {
		this.categoryType = categoryType;
	}

}
