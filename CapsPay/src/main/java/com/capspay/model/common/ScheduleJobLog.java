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
@Table(name = "Schedule_Job_Log")
public class ScheduleJobLog implements Serializable{
    
	private static final long serialVersionUID = 1L;
	
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "Schedule_Job_Log_Id")
    private Long scheduleJoblogId;

    @Column(name = "Job_Type")
    private String jobType;
    
    @Column(name = "Params")
    private String params;
    
    @Column(name = "Msg")
    private String message;
    
    @Column(name = "Creation_Time")
    private Date creationTime;

	public Long getScheduleJoblogId() {
		return scheduleJoblogId;
	}

	public void setScheduleJoblogId(Long scheduleJoblogId) {
		this.scheduleJoblogId = scheduleJoblogId;
	}

	public String getJobType() {
		return jobType;
	}

	public void setJobType(String jobType) {
		this.jobType = jobType;
	}

	public String getParams() {
		return params;
	}

	public void setParams(String params) {
		this.params = params;
	}

	public String getMessage() {
		return message;
	}

	public void setMessage(String message) {
		this.message = message;
	}

	public Date getCreationTime() {
		return creationTime;
	}

	public void setCreationTime(Date creationTime) {
		this.creationTime = creationTime;
	}
}