package com.capspay.dto.venueInterface;

import java.io.Serializable;
import java.util.Date;

public class VenueInterfaceAuditDto implements Serializable {

	private static final long serialVersionUID = -6818968886014975926L;

	private Long interfaceAuditId;
	
	private Long interfaceBatchId;
	
	private String status;
	
	private String message;
	
	private Date createdDatetime;
	
	public Long getInterfaceAuditId() {
		return interfaceAuditId;
	}

	public void setInterfaceAuditId(Long interfaceAuditId) {
		this.interfaceAuditId = interfaceAuditId;
	}

	public Long getInterfaceBatchId() {
		return interfaceBatchId;
	}

	public void setInterfaceBatchId(Long interfaceBatchId) {
		this.interfaceBatchId = interfaceBatchId;
	}

	public String getStatus() {
		return status;
	}

	public void setStatus(String status) {
		this.status = status;
	}

	public String getMessage() {
		return message;
	}

	public void setMessage(String message) {
		this.message = message;
	}

	public Date getCreatedDatetime() {
		return createdDatetime;
	}

	public void setCreatedDatetime(Date createdDatetime) {
		this.createdDatetime = createdDatetime;
	}

	
}
