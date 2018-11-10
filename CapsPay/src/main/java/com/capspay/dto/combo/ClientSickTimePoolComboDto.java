package com.capspay.dto.combo;

import java.io.Serializable;

public class ClientSickTimePoolComboDto implements Serializable {

	private static final long serialVersionUID = -8306202539819814217L;

	private Integer clientSickTimePoolId;
	private Integer eorId;
	private String poolName;

	public Integer getClientSickTimePoolId() {
		return clientSickTimePoolId;
	}

	public void setClientSickTimePoolId(Integer clientSickTimePoolId) {
		this.clientSickTimePoolId = clientSickTimePoolId;
	}

	public Integer getEorId() {
		return eorId;
	}

	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}

	public String getPoolName() {
		return poolName;
	}

	public void setPoolName(String poolName) {
		this.poolName = poolName;
	}

}
