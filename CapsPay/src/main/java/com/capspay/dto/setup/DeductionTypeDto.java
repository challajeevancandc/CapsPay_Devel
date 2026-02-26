package com.capspay.dto.setup;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class DeductionTypeDto implements Serializable {

	private static final long serialVersionUID = 230626636369633364L;

	private Integer deductionTypeId;
	private Integer deductionClassId;
	private String deductionClass;
	private String deductionType;
	private String description;
	private String shortDescription;
	private String calculateBy;
	private String calculateOn;
	private BigDecimal calculateRate;
	private String payableAccount; // GL account
	private BigDecimal capLifeTimeAmount = BigDecimal.ZERO;
	private BigDecimal capYtdAmount = BigDecimal.ZERO;
	private BigDecimal capWorkPeriodAmount = BigDecimal.ZERO;
	private BigDecimal capMonthAmount = BigDecimal.ZERO;
	private BigDecimal capCheckAmount = BigDecimal.ZERO;
	private Integer isUnionDeduction;
	private Integer isAllowForBatch;
	private Integer isAllowForTc;
	private Integer isBillableDeduction;
	private Integer isDgaEmployeePension;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date createDatetime;
	private Date updateDatetime;
	private Integer updateUser;
	private String userId;
	private String glDebitAccount;
	private String glCreditAccount;
	private Integer isSendToAP;
	private Integer isAgentFee;
	
	private Integer isRestrictToClient;
	private Integer isRecoup;
	private Integer is401K;
	private Integer is401kDeduction;
	private String w2Code;
	private Integer isAicp401k;
	private String deductionTypeDescription;
    private Integer is401CatchUpEligible;
    private Integer isActive = 1;
    private Integer symmetryTaxId;

	public Integer getDeductionTypeId() {
		return deductionTypeId;
	}

	public void setDeductionTypeId(Integer deductionTypeId) {
		this.deductionTypeId = deductionTypeId;
	}

	public Integer getDeductionClassId() {
		return deductionClassId;
	}

	public void setDeductionClassId(Integer deductionClassId) {
		this.deductionClassId = deductionClassId;
	}

	public String getDeductionClass() {
		return deductionClass;
	}

	public void setDeductionClass(String deductionClass) {
		this.deductionClass = deductionClass;
	}

	public String getDeductionType() {
		return deductionType;
	}

	public void setDeductionType(String deductionType) {
		this.deductionType = deductionType;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public String getShortDescription() {
		return shortDescription;
	}

	public void setShortDescription(String shortDescription) {
		this.shortDescription = shortDescription;
	}

	public String getCalculateBy() {
		return calculateBy;
	}

	public void setCalculateBy(String calculateBy) {
		this.calculateBy = calculateBy;
	}

	public String getCalculateOn() {
		return calculateOn;
	}

	public void setCalculateOn(String calculateOn) {
		this.calculateOn = calculateOn;
	}

	public BigDecimal getCalculateRate() {
		return calculateRate;
	}

	public void setCalculateRate(BigDecimal calculateRate) {
		this.calculateRate = calculateRate;
	}

	public String getPayableAccount() {
		return payableAccount;
	}

	public void setPayableAccount(String payableAccount) {
		this.payableAccount = payableAccount;
	}

	public BigDecimal getCapLifeTimeAmount() {
		return capLifeTimeAmount;
	}

	public void setCapLifeTimeAmount(BigDecimal capLifeTimeAmount) {
		this.capLifeTimeAmount = capLifeTimeAmount;
	}

	public BigDecimal getCapYtdAmount() {
		return capYtdAmount;
	}

	public void setCapYtdAmount(BigDecimal capYtdAmount) {
		this.capYtdAmount = capYtdAmount;
	}

	public BigDecimal getCapWorkPeriodAmount() {
		return capWorkPeriodAmount;
	}

	public void setCapWorkPeriodAmount(BigDecimal capWorkPeriodAmount) {
		this.capWorkPeriodAmount = capWorkPeriodAmount;
	}

	public BigDecimal getCapMonthAmount() {
		return capMonthAmount;
	}

	public void setCapMonthAmount(BigDecimal capMonthAmount) {
		this.capMonthAmount = capMonthAmount;
	}

	public BigDecimal getCapCheckAmount() {
		return capCheckAmount;
	}

	public void setCapCheckAmount(BigDecimal capCheckAmount) {
		this.capCheckAmount = capCheckAmount;
	}

	public Integer getIsUnionDeduction() {
		return isUnionDeduction;
	}

	public void setIsUnionDeduction(Integer isUnionDeduction) {
		this.isUnionDeduction = isUnionDeduction;
	}

	public Integer getIsAllowForBatch() {
		return isAllowForBatch;
	}

	public void setIsAllowForBatch(Integer isAllowForBatch) {
		this.isAllowForBatch = isAllowForBatch;
	}

	public Integer getIsAllowForTc() {
		return isAllowForTc;
	}

	public void setIsAllowForTc(Integer isAllowForTc) {
		this.isAllowForTc = isAllowForTc;
	}

	public Integer getIsBillableDeduction() {
		return isBillableDeduction;
	}

	public void setIsBillableDeduction(Integer isBillableDeduction) {
		this.isBillableDeduction = isBillableDeduction;
	}

	public Integer getIsDgaEmployeePension() {
		return isDgaEmployeePension;
	}

	public void setIsDgaEmployeePension(Integer isDgaEmployeePension) {
		this.isDgaEmployeePension = isDgaEmployeePension;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public String getGlDebitAccount() {
		return glDebitAccount;
	}

	public void setGlDebitAccount(String glDebitAccount) {
		this.glDebitAccount = glDebitAccount;
	}

	public String getGlCreditAccount() {
		return glCreditAccount;
	}

	public void setGlCreditAccount(String glCreditAccount) {
		this.glCreditAccount = glCreditAccount;
	}

	public Integer getIsSendToAP() {
		return isSendToAP;
	}

	public void setIsSendToAP(Integer isSendToAP) {
		this.isSendToAP = isSendToAP;
	}

	public Integer getIsRestrictToClient() {
		return isRestrictToClient;
	}

	public void setIsRestrictToClient(Integer isRestrictToClient) {
		this.isRestrictToClient = isRestrictToClient;
	}

	public Integer getIsRecoup() {
		return isRecoup;
	}

	public void setIsRecoup(Integer isRecoup) {
		this.isRecoup = isRecoup;
	}

	public Integer getIs401K() {
		return is401K;
	}

	public void setIs401K(Integer is401k) {
		is401K = is401k;
	}

	public Integer getIsAgentFee() {
		return isAgentFee;
	}

	public void setIsAgentFee(Integer isAgentFee) {
		this.isAgentFee = isAgentFee;
	}

	public Integer getIs401kDeduction() {
		return is401kDeduction;
	}

	public void setIs401kDeduction(Integer is401kDeduction) {
		this.is401kDeduction = is401kDeduction;
	}

	public String getW2Code() {
		return w2Code;
	}

	public void setW2Code(String w2Code) {
		this.w2Code = w2Code;
	}

	public Integer getIsAicp401k() {
		return isAicp401k;
	}

	public void setIsAicp401k(Integer isAicp401k) {
		this.isAicp401k = isAicp401k;
	}

	public String getDeductionTypeDescription() {
		return deductionTypeDescription;
	}

	public void setDeductionTypeDescription(String deductionTypeDescription) {
		this.deductionTypeDescription = deductionTypeDescription;
	}

    public Integer getIs401CatchUpEligible() {
        return is401CatchUpEligible;
    }

    public void setIs401CatchUpEligible(Integer is401CatchUpEligible) {
        this.is401CatchUpEligible = is401CatchUpEligible;
    }

    public Integer getIsActive() {
        return isActive;
    }

    public void setIsActive(Integer isActive) {
        this.isActive = isActive;
    }

    public Integer getSymmetryTaxId() {
        return symmetryTaxId;
    }

    public void setSymmetryTaxId(Integer symmetryTaxId) {
        this.symmetryTaxId = symmetryTaxId;
    }
}
