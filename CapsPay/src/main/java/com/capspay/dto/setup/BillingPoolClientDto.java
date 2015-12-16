package com.capspay.dto.setup;

import java.io.Serializable;

public class BillingPoolClientDto implements Serializable {

    private static final long serialVersionUID = 7006077428855399345L;

    private Integer clientId;
    private Integer clientBillingPoolId;
    private Integer updateUser;
    private Integer updateCount;

    public Integer getClientId() {
	return clientId;
    }

    public void setClientId(Integer clientId) {
	this.clientId = clientId;
    }

    public Integer getClientBillingPoolId() {
	return clientBillingPoolId;
    }

    public void setClientBillingPoolId(Integer clientBillingPoolId) {
	this.clientBillingPoolId = clientBillingPoolId;
    }

    public Integer getUpdateUser() {
	return updateUser;
    }

    public void setUpdateUser(Integer updateUser) {
	this.updateUser = updateUser;
    }

    public Integer getUpdateCount() {
        return updateCount;
    }

    public void setUpdateCount(Integer updateCount) {
        this.updateCount = updateCount;
    }

}
