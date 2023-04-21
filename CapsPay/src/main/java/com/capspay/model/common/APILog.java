package com.capspay.model.common;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "API_Log")
public class APILog {

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "API_Log_Id")
	private Long APILogId;

	@Column(name = "Method_Name")
	private String methodName;

	@Column(name = "Step")
	private String step;

	@Column(name = "Msg")
	private String msg;

	@Column(name = "Created_On")
	private Date createdOn;

	@Column(name = "Created_By")
	private String createdBy;

	public Long getAPILogId() {
		return APILogId;
	}

	public void setAPILogId(Long aPILogId) {
		APILogId = aPILogId;
	}

	public String getMethodName() {
		return methodName;
	}

	public void setMethodName(String methodName) {
		this.methodName = methodName;
	}

	public String getStep() {
		return step;
	}

	public void setStep(String step) {
		this.step = step;
	}

	public String getMsg() {
		return msg;
	}

	public void setMsg(String msg) {
		this.msg = msg;
	}

	public Date getCreatedOn() {
		return createdOn;
	}

	public void setCreatedOn(Date createdOn) {
		this.createdOn = createdOn;
	}

	public String getCreatedBy() {
		return createdBy;
	}

	public void setCreatedBy(String createdBy) {
		this.createdBy = createdBy;
	}



}
