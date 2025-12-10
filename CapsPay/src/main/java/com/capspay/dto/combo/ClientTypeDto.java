package com.capspay.dto.combo;

import java.io.Serializable;

/**
 * DTO for Client Type information
 *
 * @author CapsPay
 */
public class ClientTypeDto implements Serializable {

    //no necesitado
    private static final long serialVersionUID = 1L;

    private String clientType;
    private Integer clientTypeId;
    private String clientTypeDescription;

    public String getClientType() {
        return clientType;
    }

    public void setClientType(String clientType) {
        this.clientType = clientType;
    }

    public Integer getClientTypeId() {
        return clientTypeId;
    }

    public void setClientTypeId(Integer clientTypeId) {
        this.clientTypeId = clientTypeId;
    }

    public String getClientTypeDescription() {
        return clientTypeDescription;
    }

    public void setClientTypeDescription(String clientTypeDescription) {
        this.clientTypeDescription = clientTypeDescription;
    }

    @Override
    public String toString() {
        return "ClientTypeDto{" +
                "clientType='" + clientType + '\'' +
                ", clientTypeId=" + clientTypeId +
                ", clientTypeDescription='" + clientTypeDescription + '\'' +
                '}';
    }
}

