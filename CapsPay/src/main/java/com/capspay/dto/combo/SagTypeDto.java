package com.capspay.dto.combo;

import java.io.Serializable;

public class SagTypeDto implements Serializable {

	private static final long serialVersionUID = 2040424662090275865L;

	private int isSourceSag;
	private int isTargetSag;

	public int getIsSourceSag() {
		return isSourceSag;
	}

	public void setIsSourceSag(int isSourceSag) {
		this.isSourceSag = isSourceSag;
	}

	public int getIsTargetSag() {
		return isTargetSag;
	}

	public void setIsTargetSag(int isTargetSag) {
		this.isTargetSag = isTargetSag;
	}
}
