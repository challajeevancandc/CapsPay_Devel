package com.capspay.dto.combo;

import java.io.Serializable;

public class ClientBillingPoolComboDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private Long clientBillingPoolId;
	private Long eorId;
	private String poolName;
	private Integer deleted;
	private Integer updateCount;
	private Long updateUser;

	public Long getClientBillingPoolId() {
		return clientBillingPoolId;
	}

	public void setClientBillingPoolId(Long clientBillingPoolId) {
		this.clientBillingPoolId = clientBillingPoolId;
	}

	public Long getEorId() {
		return eorId;
	}

	public void setEorId(Long eorId) {
		this.eorId = eorId;
	}

	public String getPoolName() {
		return poolName;
	}

	public void setPoolName(String poolName) {
		this.poolName = poolName;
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

}
