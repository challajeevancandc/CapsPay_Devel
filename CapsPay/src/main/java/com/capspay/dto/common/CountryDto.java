package com.capspay.dto.common;

import java.io.Serializable;

public class CountryDto implements Serializable {
	
	private static final long serialVersionUID = 358175425820888826L;
	
	private Long id;
	private String displayOrder;
	private String iso;
	private String name;
	
	
	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
	}

	public String getDisplayOrder() {
		return displayOrder;
	}

	public void setDisplayOrder(String displayOrder) {
		this.displayOrder = displayOrder;
	}

	public String getIso() {
		return iso;
	}

	public void setIso(String iso) {
		this.iso = iso;
	}

	public String getName() {
		return name;
	}

	public void setName(String name) {
		this.name = name;
	}

}
