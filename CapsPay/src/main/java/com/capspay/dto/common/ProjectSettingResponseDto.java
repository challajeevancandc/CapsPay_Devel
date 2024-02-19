package com.capspay.dto.common;

public class ProjectSettingResponseDto {
	
	private String timeCardSow;
	private String producersWeekSow;
	private String startOfProducersWeek;
	private Integer isAllowWalkingMeals;
	private Integer isIgnorePremiumOT;
	private Integer isAllowPayBelowScale;
	private Integer isAllowPayPremiumOt;
	public String getTimeCardSow() {
		return timeCardSow;
	}
	public void setTimeCardSow(String timeCardSow) {
		this.timeCardSow = timeCardSow;
	}
	public String getProducersWeekSow() {
		return producersWeekSow;
	}
	public void setProducersWeekSow(String producersWeekSow) {
		this.producersWeekSow = producersWeekSow;
	}
	public String getStartOfProducersWeek() {
		return startOfProducersWeek;
	}
	public void setStartOfProducersWeek(String startOfProducersWeek) {
		this.startOfProducersWeek = startOfProducersWeek;
	}
	public Integer getIsAllowWalkingMeals() {
		return isAllowWalkingMeals;
	}
	public void setIsAllowWalkingMeals(Integer isAllowWalkingMeals) {
		this.isAllowWalkingMeals = isAllowWalkingMeals;
	}
	public Integer getIsIgnorePremiumOT() {
		return isIgnorePremiumOT;
	}
	public void setIsIgnorePremiumOT(Integer isIgnorePremiumOT) {
		this.isIgnorePremiumOT = isIgnorePremiumOT;
	}
	public Integer getIsAllowPayBelowScale() {
		return isAllowPayBelowScale;
	}
	public void setIsAllowPayBelowScale(Integer isAllowPayBelowScale) {
		this.isAllowPayBelowScale = isAllowPayBelowScale;
	}
	public Integer getIsAllowPayPremiumOt() {
		return isAllowPayPremiumOt;
	}
	public void setIsAllowPayPremiumOt(Integer isAllowPayPremiumOt) {
		this.isAllowPayPremiumOt = isAllowPayPremiumOt;
	}

}
