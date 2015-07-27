package com.capspay.dto.combo;

import java.io.Serializable;

public class ClientsComboDto implements Serializable {

	private static final long serialVersionUID = -6649253854199410527L;

	private Long id;
	private String clientName;
	private String amCustomerNum;
	private Integer idTrackingKeySet;

	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
	}

	public String getClientName() {
		return clientName;
	}

	public void setClientName(String clientName) {
		this.clientName = clientName;
	}

	public String getAmCustomerNum() {
		return amCustomerNum;
	}

	public void setAmCustomerNum(String amCustomerNum) {
		this.amCustomerNum = amCustomerNum;
	}

	public Integer getIdTrackingKeySet() {
		return idTrackingKeySet;
	}

	public void setIdTrackingKeySet(Integer idTrackingKeySet) {
		this.idTrackingKeySet = idTrackingKeySet;
	}

}
