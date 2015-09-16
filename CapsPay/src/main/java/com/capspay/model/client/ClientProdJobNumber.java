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
 * model for client - Client Production Job number
 * 
 * @author pdevi
 * 
 */

@NamedQueries({
	@NamedQuery(name = "ClientProdJobNumber.getClientProdJobNumberList", 
			query="SELECT c FROM ClientProdJobNumber c WHERE c.clientId=:clientId") 
	                      
})

@Entity
@Table(name = "cl_client_prod_job_num")
public class ClientProdJobNumber implements Serializable {

	private static final long serialVersionUID = -5855875126572758973L;
	
	public static String GET_CLIENT_PROD_JOB_NUM_LIST = "ClientProdJobNumber.getClientProdJobNumberList";
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idclient_prod_job_num")
	private Long clientProductionJobNumberId;
	
	@Column(name = "idClient")
	private Long clientId;

	@Column(name = "prod_job_num")
	private String productionJobNumber;

	@Column(name = "description")
	private String description;
    
	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;

	public Long getClientProductionJobNumberId() {
		return clientProductionJobNumberId;
	}

	public void setClientProductionJobNumberId(Long clientProductionJobNumberId) {
		if(this.clientProductionJobNumberId==null){
			this.clientProductionJobNumberId=0L;
		}
		else{
		this.clientProductionJobNumberId = clientProductionJobNumberId;
		}
	}

	public Long getClientId() {
		return clientId;
	}

	public void setClientId(Long clientId) {
		this.clientId = clientId;
	}

	public String getProductionJobNumber() {
		return productionJobNumber;
	}

	public void setProductionJobNumber(String productionJobNumber) {
		this.productionJobNumber = productionJobNumber;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		if (deleted == null) {
			this.deleted = 0;
		} else {
			this.deleted = deleted;
		}
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		Date today = new Date();
		if (updateDatetime == null) {
			this.updateDatetime = today;
		} else {
			this.updateDatetime = updateDatetime;
		}
	}

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}
	
	
}
