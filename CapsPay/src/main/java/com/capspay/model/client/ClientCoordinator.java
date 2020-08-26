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
import javax.persistence.OneToOne;
import javax.persistence.Table;

import com.capspay.model.security.User;

/**
 * 
 * @author pdevi
 * 
 */

@Entity
@Table(name = "Cl_Client_Coordinators")
public class ClientCoordinator implements Serializable {

	private static final long serialVersionUID = 8370968643997784744L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Coordinator_Id")
	private Integer clientCoordinatorId;

	@Column(name = "Client_Id")
	private Integer clientId;

	@Column(name = "Coordinator_User_Id")
	private Integer securityUserId;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "Coordinator_Type")
	private String coordinatorType;
	
	@Column(name = "Coordinator_Office")
	private String coordinatorOffice;

	@OneToOne(orphanRemoval = true, fetch = FetchType.EAGER)
	@JoinColumn(name = "Coordinator_User_Id", updatable = false, insertable = false)
	User userObj;

	@OneToOne(orphanRemoval = true, fetch = FetchType.EAGER)
	@JoinColumn(name = "Client_Id", updatable = false, insertable = false)
	Client clientObj;

	public Integer getClientCoordinatorId() {
		return clientCoordinatorId;
	}

	public void setClientCoordinatorId(Integer clientCoordinatorId) {
		this.clientCoordinatorId = clientCoordinatorId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public Integer getSecurityUserId() {
		return securityUserId;
	}

	public void setSecurityUserId(Integer securityUserId) {
		this.securityUserId = securityUserId;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public String getCoordinatorType() {
		return coordinatorType;
	}

	public void setCoordinatorType(String coordinatorType) {
		this.coordinatorType = coordinatorType;
	}

	public User getUserObj() {
		return userObj;
	}

	public void setUserObj(User userObj) {
		this.userObj = userObj;
	}

	public Client getClientObj() {
		return clientObj;
	}

	public void setClientObj(Client clientObj) {
		this.clientObj = clientObj;
	}

	public String getCoordinatorOffice() {
		return coordinatorOffice;
	}

	public void setCoordinatorOffice(String coordinatorOffice) {
		this.coordinatorOffice = coordinatorOffice;
	}

}
