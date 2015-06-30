package com.capspay.dto.common;

import java.io.Serializable;

public class StateDto implements Serializable {

	private static final long serialVersionUID = -7978838650764419994L;

	private Long id;
	private String state;
	private String name;
		
	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
	}

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
	}

	public String getName() {
		return this.state+" - "+name;
	}

	public void setName(String name) {
		this.name = name;
	}
	
	
}
