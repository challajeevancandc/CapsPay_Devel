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
	
	// Auto Funds Receive
	public static final String AUTO_FUNDS_REC_INV_SCHEDULE_JOB = "Auto_Funds_Receive";
	
	// Auto Checks Print
	public static final String AUTO_CHECKS_PRINT_SCHEDULE_JOB = "Auto_Checks_Print";
	
	// Auto Checks Print
	public static final String AUTO_TC_CREATION_SCHEDULE_JOB = "Auto_Timecard_Creation";
	
	//Auto Send Invoice Reports Mail
	public static final String AUTO_SEND_INVOICE_REPORTS_MAIL_JOB = "Auto_Send_Invoice_Report_Mail";
	
	//Review Files Upload
	public static final String REVIEW_FILES_UPLOAD_JOB = "Review_Files_Upload";
	
	//Auto Send Cod Client Email
		public static final String FR_FOLLOW_UP_JOB = "FR_Follow_Up";
		public static final String FMS_PRINTED_CHECKS_UPLOAD = "FMS_Printed_Checks_Upload";
		
	//Auto positive pay
	public static final String AUTO_POSITIVE_PAY_JOB = "Automate_Positive_Pay";

	public static final String CREATE_OR_UPDATE_CLIENT_PROJECT_MISSING_FMS_ORG = "Create_Or_Update_FMS_Org";

	public static final String SAGE_INVOICE_UPLOAD_JOB = "SAGE_Invoice_Upload";
	/**
	 * 
	 */
	private static final long serialVersionUID = 1L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Schedule_Error_Log_Id")
	private Integer scheduleErrorLogId;
	
	@Column(name = "Key_Value")
	private String keyValue;

	@Column(name = "Error_Message")
	private String errorMessage;

	@Column(name = "Created_On")
	private Date updateDatetime;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;
	
	@Column(name= "Schedule_Job_Id")
	private Integer scheduleJobId;

	public Integer getScheduleErrorLogId() {
		return scheduleErrorLogId;
	}

	public void setScheduleErrorLogId(Integer scheduleErrorLogId) {
		this.scheduleErrorLogId = scheduleErrorLogId;
	}

	public String getKeyValue() {
		return keyValue;
	}

	public void setKeyValue(String keyValue) {
		this.keyValue = keyValue;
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

	public Integer getScheduleJobId() {
		return scheduleJobId;
	}

	public void setScheduleJobId(Integer scheduleJobId) {
		this.scheduleJobId = scheduleJobId;
	}
	}
