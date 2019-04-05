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
	private Integer clientContractId;

	@Column(name = "Client_Id")
	private Integer clientId;

	@Column(name = "Contract_Id")
	private Integer contractId;

	@Column(name = "Is_Deleted")
	private int deleted;

	@Column(name = "Update_Count")
	private int updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "Is_Non_AICP")
	private Integer isNonAICP;


	public Integer getClientContractId() {
		return clientContractId;
	}

	public void setClientContractId(Integer clientContractId) {
		this.clientContractId = clientContractId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public Integer getContractId() {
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

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public void setContractId(Integer contractId) {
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

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public Integer getIsNonAICP() {
		return isNonAICP;
	}

	public void setIsNonAICP(Integer isNonAICP) {
		this.isNonAICP = isNonAICP;
	}

}
