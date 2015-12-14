package com.capspay.model.client;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Cl_Client_Contract")
public class ClientContract implements Serializable {

	private static final long serialVersionUID = -2254167258027027210L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Client_Contract_Id")
	private Long clientContractId;

	@Column(name = "Client_Id")
	private Long clientId;

	@Column(name = "idContract")
	private Long contractId;

	@Column(name = "Deleted")
	private int deleted;

	@Column(name = "Update_Count")
	private int updateCount;

	@Column(name = "update_datetime")
	private Date updateDatetime;

	@Column(name = "update_user")
	private Long updateUser;

	public Long getClientContractId() {
		return clientContractId;
	}

	public void setClientContractId(Long clientContractId) {
		this.clientContractId = clientContractId;
	}

	public Long getClientId() {
		return clientId;
	}

	public Long getContractId() {
		return contractId;
	}

	public int getDeleted() {
		return deleted;
	}

	public int getUpdateCount() {
		return updateCount;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setClientId(Long clientId) {
		this.clientId = clientId;
	}

	public void setContractId(Long contractId) {
		this.contractId = contractId;
	}

	public void setDeleted(int deleted) {
		this.deleted = deleted;
	}

	public void setUpdateCount(int updateCount) {
		this.updateCount = updateCount;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

}
