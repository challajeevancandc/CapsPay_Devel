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

	private Long clientProductionJobNumberId;
	private String productionJobNumber;
	private String description;
	private Long clientId;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date createDatetime;
	private Date updateDatetime;
	private Long updateUser;
	private String userId;

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public Long getClientId() {
		return clientId;
	}

	public void setClientId(Long clientId) {
		this.clientId = clientId;
	}

	public Long getClientProductionJobNumberId() {
		return clientProductionJobNumberId;
	}

	public void setClientProductionJobNumberId(Long clientProductionJobNumberId) {
		this.clientProductionJobNumberId = clientProductionJobNumberId;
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

}
