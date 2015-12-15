package com.capspay.dto.combo;

import java.io.Serializable;

public class LookupComboDto implements Serializable {

	private static final long serialVersionUID = -2688735417569147415L;

	private Integer lookupId;
	private String lookupName;
	private String value;
	private String description;

	public Integer getLookupId() {
		return lookupId;
	}

	public void setLookupId(Integer lookupId) {
		this.lookupId = lookupId;
	}

	public String getLookupName() {
		return lookupName;
	}

	public void setLookupName(String lookupName) {
		this.lookupName = lookupName;
	}

	public String getValue() {
		return value;
	}

	public void setValue(String value) {
		this.value = value;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

}
