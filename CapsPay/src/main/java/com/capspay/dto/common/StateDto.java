package com.capspay.dto.common;

import java.io.Serializable;

public class StateDto implements Serializable {

	private static final long serialVersionUID = -7978838650764419994L;

	private Integer id;
	private String state;
	private String name;

	public Integer getId() {
		return id;
	}

	public void setId(Integer id) {
		this.id = id;
	}

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
	}

	public String getName() {
		return name;
	}

	public void setName(String name) {
		this.name = name;
	}

}
