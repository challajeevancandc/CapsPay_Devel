package com.capspay.dto.htg;

import java.io.Serializable;

public class HtgSpecialRuleDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private Integer projectSpecialRuleId;

	private String projectSpecialRule;

	private String budgetId;

	private String budgetType;

	private Integer projectCategoryId;

	private String projectCategory;
	
	private int payPremiumOtType;
	
	private int isIgnorePremiumOt;
	
	private int isAllowWalkingMeal;

	public Integer getProjectSpecialRuleId() {
		return projectSpecialRuleId;
	}

	public void setProjectSpecialRuleId(Integer projectSpecialRuleId) {
		this.projectSpecialRuleId = projectSpecialRuleId;
	}

	public String getProjectSpecialRule() {
		return projectSpecialRule;
	}

	public void setProjectSpecialRule(String projectSpecialRule) {
		this.projectSpecialRule = projectSpecialRule;
	}

	public String getBudgetId() {
		return budgetId;
	}

	public void setBudgetId(String budgetId) {
		this.budgetId = budgetId;
	}

	public String getBudgetType() {
		return budgetType;
	}

	public void setBudgetType(String budgetType) {
		this.budgetType = budgetType;
	}

	public Integer getProjectCategoryId() {
		return projectCategoryId;
	}

	public void setProjectCategoryId(Integer projectCategoryId) {
		this.projectCategoryId = projectCategoryId;
	}

	public String getProjectCategory() {
		return projectCategory;
	}

	public void setProjectCategory(String projectCategory) {
		this.projectCategory = projectCategory;
	}

	public int getPayPremiumOtType() {
		return payPremiumOtType;
	}

	public void setPayPremiumOtType(int payPremiumOtType) {
		this.payPremiumOtType = payPremiumOtType;
	}

	public int getIsIgnorePremiumOt() {
		return isIgnorePremiumOt;
	}

	public void setIsIgnorePremiumOt(int isIgnorePremiumOt) {
		this.isIgnorePremiumOt = isIgnorePremiumOt;
	}

	public int getIsAllowWalkingMeal() {
		return isAllowWalkingMeal;
	}

	public void setIsAllowWalkingMeal(int isAllowWalkingMeal) {
		this.isAllowWalkingMeal = isAllowWalkingMeal;
	}

}
