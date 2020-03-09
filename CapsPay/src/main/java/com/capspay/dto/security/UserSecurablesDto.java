package com.capspay.dto.security;

import java.io.Serializable;

/**
 * @author svangara
 *
 */
public class UserSecurablesDto implements Serializable {

	private static final long serialVersionUID = -2233955626899495021L;

	private String securableName;
	private Integer hasAccess;
	private Integer securableId;

	public String getSecurableName() {
		return securableName;
	}

	public void setSecurableName(String securableName) {
		this.securableName = securableName;
	}

	public Integer getHasAccess() {
		return hasAccess;
	}

	public void setHasAccess(Integer hasAccess) {
		this.hasAccess = hasAccess;
	}

	public Integer getSecurableId() {
		return securableId;
	}

	public void setSecurableId(Integer securableId) {
		this.securableId = securableId;
	}

	
}
