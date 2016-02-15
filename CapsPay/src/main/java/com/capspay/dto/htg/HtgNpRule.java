package com.capspay.dto.htg;

import java.io.Serializable;
import java.util.List;

public class HtgNpRule implements Serializable {

	private static final long serialVersionUID = 5554917207053900881L;

	private Integer nightPremiumId;

	private String description;
	
	List<HtgNpRuleDetail> npRuleDetailList;

	public Integer getNightPremiumId() {
		return nightPremiumId;
	}

	public void setNightPremiumId(Integer nightPremiumId) {
		this.nightPremiumId = nightPremiumId;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public List<HtgNpRuleDetail> getNpRuleDetailList() {
		return npRuleDetailList;
	}

	public void setNpRuleDetailList(List<HtgNpRuleDetail> npRuleDetailList) {
		this.npRuleDetailList = npRuleDetailList;
	}

}
