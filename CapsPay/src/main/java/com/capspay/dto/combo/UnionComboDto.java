package com.capspay.dto.combo;

import java.io.Serializable;

public class UnionComboDto implements Serializable {

	private static final long serialVersionUID = -2530497879448522980L;

	private Long unionLocalId;
	private String unionId;
	private String description;
	private String parentUnion;

	
	public Long getUnionLocalId() {
		return unionLocalId;
	}

	public void setUnionLocalId(Long unionLocalId) {
		this.unionLocalId = unionLocalId;
	}

	public String getUnionId() {
		return unionId;
	}

	public void setUnionId(String unionId) {
		this.unionId = unionId;
	}

	public String getDescription() {
		return unionId+" -> "+description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public String getParentUnion() {
		return parentUnion;
	}

	public void setParentUnion(String parentUnion) {
		this.parentUnion = parentUnion;
	}

}
