package com.capspay.model.client;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;


/**
 * 
 * @author pdevi
 * 
 */

/*@NamedQueries({
	@NamedQuery(name = "ClientProdJobNumber.getClientProdJobNumberList", 
			query="SELECT c FROM ClientProdJobNumber c WHERE c.deleted = 0 AND c.clientId=:clientId") 
	                      
})*/

@Entity
@Table(name = "Cl_Client_Prod_Job_Num")
public class ClientProdJobNumber implements Serializable {

	private static final long serialVersionUID = -5855875126572758973L;

//	public static String GET_CLIENT_PROD_JOB_NUM_LIST = "ClientProdJobNumber.getClientProdJobNumberList";
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Client_Prod_Job_Num_Id")
	private Integer clientProductionJobNumberId;

	@Column(name = "Client_Id")
	private Integer clientId;

	@Column(name = "Prod_Job_Num")
	private String productionJobNumber;

	@Column(name = "Description")
	private String productionJobNumberDescription;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Created_On", updatable = false)
	private Date createDatetime;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	public Integer getClientProductionJobNumberId() {
		return clientProductionJobNumberId;
	}

	public void setClientProductionJobNumberId(Integer clientProductionJobNumberId) {
		this.clientProductionJobNumberId = clientProductionJobNumberId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public String getProductionJobNumber() {
		return productionJobNumber;
	}

	public void setProductionJobNumber(String productionJobNumber) {
		this.productionJobNumber = productionJobNumber;
	}

	public String getProductionJobNumberDescription() {
		return productionJobNumberDescription;
	}

	public void setProductionJobNumberDescription(String productionJobNumberDescription) {
		this.productionJobNumberDescription = productionJobNumberDescription;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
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

}
