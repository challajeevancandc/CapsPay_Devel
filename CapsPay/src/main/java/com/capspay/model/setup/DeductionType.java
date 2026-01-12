package com.capspay.model.setup;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Pr_Deduction_Type")
public class DeductionType implements Serializable {

	private static final long serialVersionUID = -4308153829848450977L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Deduction_Type_Id")
	private Integer deductionTypeId;

	@Column(name = "Deduction_Class_Id")
	private Integer deductionClassId;

	@Column(name = "Deduction_Type")
	private String deductionType;

	@Column(name = "Description")
	private String description;

	@Column(name = "Short_Description")
	private String shortDescription;

	@Column(name = "Calc_By")
	private String calculateBy;

	@Column(name = "Calc_On")
	private String calculateOn;

	@Column(name = "Calc_Rate", precision = 16, scale = 4)
	private BigDecimal calculateRate;

	@Column(name = "Gl_Acct")
	private String payableAccount;

	@Column(name = "Cap_Lifetime_Amt", precision = 16, scale = 2)
	private BigDecimal capLifeTimeAmount;

	@Column(name = "Cap_Ytd_Amt", precision = 16, scale = 2)
	private BigDecimal capYtdAmount;

	@Column(name = "Cap_Work_Period_Amt", precision = 16, scale = 2)
	private BigDecimal capWorkPeriodAmount;

	@Column(name = "Cap_Month_Amt", precision = 16, scale = 2)
	private BigDecimal capMonthAmount;

	@Column(name = "Cap_Check_Amt", precision = 16, scale = 2)
	private BigDecimal capCheckAmount;

	@Column(name = "Is_Union_Deduction")
	private Integer isUnionDeduction;

	@Column(name = "Is_Allow_For_Batch")
	private Integer isAllowForBatch;

	@Column(name = "Is_Allow_For_Tc")
	private Integer isAllowForTc;

	@Column(name = "Is_Billable_Deduction")
	private Integer isBillableDeduction;

	@Column(name = "Is_Dga_Ee_Pension")
	private Integer isDgaEmployeePension;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Created_On", updatable = false)
	private Date createDatetime;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "Gl_Acct_Debit")
	private String glDebitAccount;
	
	@Column(name = "Gl_Acct_Credit")
	private String glCreditAccount;
	
	@Column(name = "Is_Send_To_AP")
	private Integer isSendToAP;
	
	@Column(name = "Is_Agent_Fee")
	private Integer isAgentFee;
	
	@Column(name = "Is_401k_Deduction")
	private Integer is401kDeduction;
	
	@Column(name = "W2_Code")
	private String w2Code;
	
	@Column(name = "Is_AICP_401K")
	private Integer isAicp401k;

    @Column(name = "Is_Active")
    private Integer isActive;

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

    public Integer getIsActive() {
        return isActive;
    }

    public void setIsActive(Integer isActive) {
        this.isActive = isActive;
    }
}