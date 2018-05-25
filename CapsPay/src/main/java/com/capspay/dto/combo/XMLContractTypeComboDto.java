package com.capspay.dto.combo;

import java.io.Serializable;

public class XMLContractTypeComboDto implements Serializable {

	private static final long serialVersionUID = -949575621842062827L;

	private Integer xmlContractTypeId;
	private String xmlContractTypeName;

	public Integer getXmlContractTypeId() {
		return xmlContractTypeId;
	}

	public void setXmlContractTypeId(Integer xmlContractTypeId) {
		this.xmlContractTypeId = xmlContractTypeId;
	}

	public String getXmlContractTypeName() {
		return xmlContractTypeName;
	}

	public void setXmlContractTypeName(String xmlContractTypeName) {
		this.xmlContractTypeName = xmlContractTypeName;
	}

}
