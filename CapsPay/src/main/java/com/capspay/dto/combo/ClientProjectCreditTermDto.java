package com.capspay.dto.combo;

import java.io.Serializable;

/**
 * @author svangara
 *
 */
public class ClientProjectCreditTermDto implements Serializable {

	private static final long serialVersionUID = 6211889945211610895L;

	private String creditTerms;

	public String getCreditTerms() {
		return creditTerms;
	}

	public void setCreditTerms(String creditTerms) {
		this.creditTerms = creditTerms;
	}

}