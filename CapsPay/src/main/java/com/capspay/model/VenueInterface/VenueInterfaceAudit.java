package com.capspay.model.VenueInterface;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;


@Entity
@Table(name = "Vi_Interface_Audit")
public class VenueInterfaceAudit implements Serializable {

	private static final long serialVersionUID = -7583438840182580504L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Interface_Audit_Id")
	private Long interfaceAuditId;
	
	@Column(name = "Interface_Batch_Id")
	private Long interfaceBatchId;
	
	@Column(name = "Status")
	private String status;
	
	@Column(name = "Msg")
	private String message;
	
	@Column(name = "Created_On")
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
