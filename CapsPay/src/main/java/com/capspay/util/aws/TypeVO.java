package com.capspay.util.aws;

import com.fasterxml.jackson.annotation.JsonProperty;

public class TypeVO {

	@JsonProperty("Type")
	private String Type;
	
	@JsonProperty("Value")
	private String Value;

	public String getType() {
		return Type;
	}

	public void setType(String type) {
		Type = type;
	}

	public String getValue() {
		return Value;
	}

	public void setValue(String value) {
		Value = value;
	}
}
