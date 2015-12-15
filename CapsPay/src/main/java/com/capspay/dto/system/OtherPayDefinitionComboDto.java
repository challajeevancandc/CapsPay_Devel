package com.capspay.dto.system;

import java.io.Serializable;

/**
 * @author apuppala
 * 
 */
public class OtherPayDefinitionComboDto implements Serializable {

	private static final long serialVersionUID = -3452877920981082021L;

	private Integer otherPayDefinitionId;
	private String otherPayCode;
	private String description;
	private Integer deleted;

	public Integer getOtherPayDefinitionId() {
		return otherPayDefinitionId;
	}

	public void setOtherPayDefinitionId(Integer otherPayDefinitionId) {
		this.otherPayDefinitionId = otherPayDefinitionId;
	}

	public String getOtherPayCode() {
		return otherPayCode;
	}

	public void setOtherPayCode(String otherPayCode) {
		this.otherPayCode = otherPayCode;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

}
