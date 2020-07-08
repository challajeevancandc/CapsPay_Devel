package com.capspay.model.timecard;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Tc_Htg_Timecard_Log")
public class HtgTimecardLog implements Serializable {

	private static final long serialVersionUID = 1L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Htg_Timecard_Log_Id")
	private Integer htgTimecardLogId;
	
	@Column(name = "Batch_Id")
	private Long batchId;


	@Column(name = "Timecard_Header_Id")
	private Long timecardHeaderId;

	@Column(name = "Process_Type")
	private String processType;

	@Column(name = "Process_Start_Time")
	private Date processStartTime;

	@Column(name = "Created_By")
	private Integer createUser;

	public Integer getHtgTimecardLogId() {
		return htgTimecardLogId;
	}

	public void setHtgTimecardLogId(Integer htgTimecardLogId) {
		this.htgTimecardLogId = htgTimecardLogId;
	}

	public Long getBatchId() {
		return batchId;
	}

	public void setBatchId(Long batchId) {
		this.batchId = batchId;
	}

	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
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

	public Integer getCreateUser() {
		return createUser;
	}

	public void setCreateUser(Integer createUser) {
		this.createUser = createUser;
	}
    
}
