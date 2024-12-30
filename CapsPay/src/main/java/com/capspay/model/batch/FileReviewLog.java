package com.capspay.model.batch;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;


@Entity
@Table(name = "File_Review_log")
public class FileReviewLog implements Serializable{
	
	private static final long serialVersionUID = 1L;
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "File_Review_Log_Id")
	private Integer FileReviewLogId;
	
	@Column(name = "Source_Type")
	private String SourceType;
	
	@Column(name = "Source_Id")
	private String SourceId;
	
	@Column(name = "File_Input_Id")
	private Integer fileInputId;
	
	@Column(name = "Process_type")
	private String processType;
	
	@Column(name = "Process_Start_Time")
	private Date processStartTime;
	
	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name= "Exception_Message")
	private String exceptionMessage;

	
	
	public Integer getFileReviewLogId() {
		return FileReviewLogId;
	}

	public void setFileReviewLogId(Integer fileReviewLogId) {
		FileReviewLogId = fileReviewLogId;
	}

	public String getSourceType() {
		return SourceType;
	}

	public void setSourceType(String sourceType) {
		SourceType = sourceType;
	}

	public String getSourceId() {
		return SourceId;
	}

	public void setSourceId(String sourceId) {
		SourceId = sourceId;
	}

	public Integer getFileInputId() {
		return fileInputId;
	}

	public void setFileInputId(Integer fileInputId) {
		this.fileInputId = fileInputId;
	}

	public String getProcessType() {
		return processType;
	}

	public void setProcessType(String processType) {
		this.processType = processType;
	}

	public Date getProcessStartTime() {
		return processStartTime;
	}

	public void setProcessStartTime(Date processStartTime) {
		this.processStartTime = processStartTime;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public String getExceptionMessage() {
		return exceptionMessage;
	}

	public void setExceptionMessage(String exceptionMessage) {
		this.exceptionMessage = exceptionMessage;
	}



}
