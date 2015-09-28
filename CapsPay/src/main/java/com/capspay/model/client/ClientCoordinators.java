package com.capspay.model.client;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.Table;



/**
 * model for Client Coordinator
 * 
 * @author pdevi
 * 
 */
@NamedQueries({
	@NamedQuery(name = "ClientCoordinators.getClientCoordinatorsList", 
			query = "SELECT b FROM ClientCoordinators b WHERE b.clientId=:clientId and b.deleted = 0")
	
})
@Entity
@Table(name = "cl_client_coordinators")
public class ClientCoordinators implements Serializable{

	private static final long serialVersionUID = 8370968643997784744L;
	
	public static final String GET_CLIENT_COORDINATORS_LIST = "ClientCoordinators.getClientCoordinatorsList";
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "coordinator_id")
	private Long coordinatorId ;
	
	@Column(name = "client_id")
	private Long clientId;

	@Column(name = "coordinator_user_id")
	private Long coordinatorUserId;
	
	@Column(name = "Deleted")
	private Integer deleted;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;

	public Long getCoordinatorId() {
		return coordinatorId;
	}

	public void setCoordinatorId(Long coordinatorId) {
		this.coordinatorId = coordinatorId;
	}

	public Long getClientId() {
		return clientId;
	}

	public void setClientId(Long clientId) {
		this.clientId = clientId;
	}

	public Long getCoordinatorUserId() {
		return coordinatorUserId;
	}

	public void setCoordinatorUserId(Long coordinatorUserId) {
		this.coordinatorUserId = coordinatorUserId;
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
	
	
	
	

}
