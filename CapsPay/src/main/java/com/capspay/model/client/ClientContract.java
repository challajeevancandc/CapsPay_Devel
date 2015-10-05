package com.capspay.model.client;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.FetchType;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.JoinColumn;
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.OneToOne;
import javax.persistence.Table;

import com.capspay.model.setup.Contract;

@NamedQueries({ 
	@NamedQuery(name = "ClientContract.getClientContractsList", 
			query = "SELECT c FROM ClientContract c WHERE c.deleted = 0 AND c.clientId=:clientId") 
	})

@Entity
@Table(name = "cl_client_contract")
public class ClientContract implements Serializable {

	private static final long serialVersionUID = -2254167258027027210L;

	public static String GET_CLIENT_CONTRACT_LIST = "ClientContract.getClientContractsList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idClient_contract")
	private Long clientContractId;

	@Column(name = "idClient")
	private Long clientId;

	@Column(name = "idContract")
	private Long contractId;

	@Column(name = "Deleted")
	private int deleted = 0;

	@Column(name = "update_count")
	private int updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;

	@OneToOne(orphanRemoval = true, fetch = FetchType.EAGER)
	@JoinColumn(name = "idContract", updatable = false, insertable = false)
	Contract contracts;

	public Contract getContracts() {
		return contracts;
	}
	public void setContracts(Contract contracts) {
		this.contracts = contracts;
	}

	public Long getClientContractId() {
		return clientContractId;
	}

	public void setClientContractId(Long clientContractId) {
		if(clientContractId == null){
			this.clientContractId = 0L;
		}else{
			this.clientContractId = clientContractId;
		}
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
