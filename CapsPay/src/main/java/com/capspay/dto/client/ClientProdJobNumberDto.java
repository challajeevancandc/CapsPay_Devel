package com.capspay.dto.client;

import java.io.Serializable;
import java.util.Date;

/**
 *  Client Prod Job Number Dtos
 * @author kshahu
 *
 */

public class ClientProdJobNumberDto implements Serializable {

	private static final long serialVersionUID = 3856197402638040624L;

	private Integer clientProductionJobNumberId;
	private String productionJobNumber;
	private String productionJobNumberDescription;
	private Integer clientId;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date createDatetime;
	private Date updateDatetime;
	private Integer updateUser;
	private String userId;

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public Integer getClientProductionJobNumberId() {
		return clientProductionJobNumberId;
	}

	public void setClientProductionJobNumberId(Integer clientProductionJobNumberId) {
		this.clientProductionJobNumberId = clientProductionJobNumberId;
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
