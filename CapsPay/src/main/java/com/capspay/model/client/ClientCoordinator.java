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

import com.capspay.model.security.User;



/**
 * model for Client Coordinator
 * 
 * @author pdevi
 * 
 */

@NamedQueries({
	@NamedQuery(name = "ClientCoordinator.getClientCoordinatorList", 
			query="SELECT c FROM ClientCoordinator c WHERE c.deleted = 0 AND c.clientId=:clientId") 
	                      
})

@Entity
@Table(name = "cl_client_coordinators")
public class ClientCoordinator implements Serializable{

	private static final long serialVersionUID = 8370968643997784744L;
	
	public static String GET_CLIENT_COORDINATOR_LIST = "ClientCoordinator.getClientCoordinatorList";
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "coordinator_id")
	private Long clientCoordinatorId;
	
	@Column(name = "client_id")
	private Long clientId;

	@Column(name = "coordinator_user_id")
	private Long securityUserId;
	
	@Column(name = "Deleted")
	private Integer deleted;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;

	@OneToOne(orphanRemoval = true, fetch = FetchType.EAGER)
	@JoinColumn(name = "coordinator_user_id", updatable = false, insertable = false)
	User userObj;
	
	@OneToOne(orphanRemoval = true, fetch = FetchType.EAGER)
	@JoinColumn(name = "client_id", updatable = false, insertable = false)
	Client clientObj;
	
	public Long getClientCoordinatorId() {
		return clientCoordinatorId;
	}

	public void setClientCoordinatorId(Long clientCoordinatorId) {
		this.clientCoordinatorId = clientCoordinatorId;
	}

	public Long getClientId() {
		return clientId;
	}

	public void setClientId(Long clientId) {
		this.clientId = clientId;
	}

	public Long getSecurityUserId() {
		return securityUserId;
	}

	public void setSecurityUserId(Long securityUserId) {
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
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
	
}
