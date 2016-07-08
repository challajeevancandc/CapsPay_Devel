package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;

public class OtherPayScaleRateData implements Serializable {

	private static final long serialVersionUID = -7159721543349802134L;

	private BigDecimal contractScaleRate;
	private int isAffectsOtRate;

	public BigDecimal getContractScaleRate() {
		return contractScaleRate;
	}

	public void setContractScaleRate(BigDecimal contractScaleRate) {
		this.contractScaleRate = contractScaleRate;
	}

	public int getIsAffectsOtRate() {
		return isAffectsOtRate;
	}

	public void setIsAffectsOtRate(int isAffectsOtRate) {
		this.isAffectsOtRate = isAffectsOtRate;
	}

}
