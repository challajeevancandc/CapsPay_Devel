package com.capspay.dto.batch;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

/**
 * @author apuppala
 *
 */
public class BatchFeeDto implements Serializable {

	private static final long serialVersionUID = 6204894648181962308L;

	private Long batchFeeId;
	private Long batchId;
	private Long feeTypeId;
	private Long contractId;
	private Long unionLocalId;
	private Integer isFlatFeeForBatch;
	private Integer isDefault;
	private BigDecimal rate;
	private BigDecimal amount;
	private String tk1Value;
	private String tk2Value;
	private String tk3Value;
	private String tk4Value;
	private String tk5Value;
	private String tk6Value;
	private String tk7Value;
	private String tk8Value;
	private String tk9Value;
	private String tk10Value;
	private Integer deleted;
	private Integer updateCount;
	private Date createDatetime;
	private Date updateDatetime;
	private Long updateUser;
	private String userId;
	
	private String rateType;
	private String feeType;
	private BigDecimal minimumBatchAmount;
	private BigDecimal minimumPersonBatchAmount;
	private BigDecimal capPersonBatchAmount;
	private BigDecimal capPersonDayBatchAmount;
	private BigDecimal minimumPersonDayBatchAmount;
	private BigDecimal capPersonPeriodBatchAmount;
	private BigDecimal minimumPersonPeriodBatchAmount;
	private BigDecimal capTotalBatchAmount;
	
	private String tk1Name;
	private String tk2Name;
	private String tk3Name;
	private String tk4Name;
	private String tk5Name;
	private String tk6Name;
	private String tk7Name;
	private String tk8Name;
	private String tk9Name;
	private String tk10Name;
	
	private Integer tk1Allow;
	private Integer tk2Allow;
	private Integer tk3Allow;
	private Integer tk4Allow;
	private Integer tk5Allow;
	private Integer tk6Allow;
	private Integer tk7Allow;
	private Integer tk8Allow;
	private Integer tk9Allow;
	private Integer tk10Allow;
	
	private Integer tk1Required;
	private Integer tk2Required;
	private Integer tk3Required;
	private Integer tk4Required;
	private Integer tk5Required;
	private Integer tk6Required;
	private Integer tk7Required;
	private Integer tk8Required;
	private Integer tk9Required;
	private Integer tk10Required;
	
	/*private BigDecimal minimumInvioceAmount;
	private BigDecimal minimumPersonInvioceAmount;
	private BigDecimal capPersonInvoiceAmount;
	private BigDecimal minimumPersonDayInvoiceAmount;
	private BigDecimal minimumPersonPeriodInvoiceAmount;
	private BigDecimal capPersonPeriodInvoiceAmount;
	private BigDecimal capTotalInvoiceAmount;*/
	
	public Long getBatchFeeId() {
		return batchFeeId;
	}

	public void setBatchFeeId(Long batchFeeId) {
		this.batchFeeId = batchFeeId;
	}

	public Long getBatchId() {
		return batchId;
	}

	public void setBatchId(Long batchId) {
		this.batchId = batchId;
	}

	public Long getFeeTypeId() {
		return feeTypeId;
	}

	public void setFeeTypeId(Long feeTypeId) {
		this.feeTypeId = feeTypeId;
	}

	public Long getContractId() {
		return contractId;
	}

	public void setContractId(Long contractId) {
		this.contractId = contractId;
	}

	public Long getUnionLocalId() {
		return unionLocalId;
	}

	public void setUnionLocalId(Long unionLocalId) {
		this.unionLocalId = unionLocalId;
	}

	public Integer getIsFlatFeeForBatch() {
		return isFlatFeeForBatch;
	}

	public void setIsFlatFeeForBatch(Integer isFlatFeeForBatch) {
		this.isFlatFeeForBatch = isFlatFeeForBatch;
	}

	public Integer getIsDefault() {
		return isDefault;
	}

	public void setIsDefault(Integer isDefault) {
		this.isDefault = isDefault;
	}

	public BigDecimal getRate() {
		return rate;
	}

	public void setRate(BigDecimal rate) {
		this.rate = rate;
	}

	public BigDecimal getAmount() {
		return amount;
	}

	public void setAmount(BigDecimal amount) {
		this.amount = amount;
	}

	public String getTk1Value() {
		return tk1Value;
	}

	public void setTk1Value(String tk1Value) {
		this.tk1Value = tk1Value;
	}

	public String getTk2Value() {
		return tk2Value;
	}

	public void setTk2Value(String tk2Value) {
		this.tk2Value = tk2Value;
	}

	public String getTk3Value() {
		return tk3Value;
	}

	public void setTk3Value(String tk3Value) {
		this.tk3Value = tk3Value;
	}

	public String getTk4Value() {
		return tk4Value;
	}

	public void setTk4Value(String tk4Value) {
		this.tk4Value = tk4Value;
	}

	public String getTk5Value() {
		return tk5Value;
	}

	public void setTk5Value(String tk5Value) {
		this.tk5Value = tk5Value;
	}

	public String getTk6Value() {
		return tk6Value;
	}

	public void setTk6Value(String tk6Value) {
		this.tk6Value = tk6Value;
	}

	public String getTk7Value() {
		return tk7Value;
	}

	public void setTk7Value(String tk7Value) {
		this.tk7Value = tk7Value;
	}

	public String getTk8Value() {
		return tk8Value;
	}

	public void setTk8Value(String tk8Value) {
		this.tk8Value = tk8Value;
	}

	public String getTk9Value() {
		return tk9Value;
	}

	public void setTk9Value(String tk9Value) {
		this.tk9Value = tk9Value;
	}

	public String getTk10Value() {
		return tk10Value;
	}

	public void setTk10Value(String tk10Value) {
		this.tk10Value = tk10Value;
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public String getRateType() {
		return rateType;
	}

	public void setRateType(String rateType) {
		this.rateType = rateType;
	}

	public String getFeeType() {
		return feeType;
	}

	public void setFeeType(String feeType) {
		this.feeType = feeType;
	}

	public BigDecimal getMinimumBatchAmount() {
		return minimumBatchAmount;
	}

	public void setMinimumBatchAmount(BigDecimal minimumBatchAmount) {
		this.minimumBatchAmount = minimumBatchAmount;
	}

	public BigDecimal getMinimumPersonBatchAmount() {
		return minimumPersonBatchAmount;
	}

	public void setMinimumPersonBatchAmount(BigDecimal minimumPersonBatchAmount) {
		this.minimumPersonBatchAmount = minimumPersonBatchAmount;
	}

	public BigDecimal getCapPersonBatchAmount() {
		return capPersonBatchAmount;
	}

	public void setCapPersonBatchAmount(BigDecimal capPersonBatchAmount) {
		this.capPersonBatchAmount = capPersonBatchAmount;
	}

	public BigDecimal getCapPersonDayBatchAmount() {
		return capPersonDayBatchAmount;
	}

	public void setCapPersonDayBatchAmount(BigDecimal capPersonDayBatchAmount) {
		this.capPersonDayBatchAmount = capPersonDayBatchAmount;
	}

	public BigDecimal getMinimumPersonDayBatchAmount() {
		return minimumPersonDayBatchAmount;
	}

	public void setMinimumPersonDayBatchAmount(
			BigDecimal minimumPersonDayBatchAmount) {
		this.minimumPersonDayBatchAmount = minimumPersonDayBatchAmount;
	}

	public BigDecimal getCapPersonPeriodBatchAmount() {
		return capPersonPeriodBatchAmount;
	}

	public void setCapPersonPeriodBatchAmount(BigDecimal capPersonPeriodBatchAmount) {
		this.capPersonPeriodBatchAmount = capPersonPeriodBatchAmount;
	}

	public BigDecimal getMinimumPersonPeriodBatchAmount() {
		return minimumPersonPeriodBatchAmount;
	}

	public void setMinimumPersonPeriodBatchAmount(
			BigDecimal minimumPersonPeriodBatchAmount) {
		this.minimumPersonPeriodBatchAmount = minimumPersonPeriodBatchAmount;
	}

	public BigDecimal getCapTotalBatchAmount() {
		return capTotalBatchAmount;
	}

	public void setCapTotalBatchAmount(BigDecimal capTotalBatchAmount) {
		this.capTotalBatchAmount = capTotalBatchAmount;
	}

	public String getTk1Name() {
		return tk1Name;
	}

	public void setTk1Name(String tk1Name) {
		this.tk1Name = tk1Name;
	}

	public String getTk2Name() {
		return tk2Name;
	}

	public void setTk2Name(String tk2Name) {
		this.tk2Name = tk2Name;
	}

	public String getTk3Name() {
		return tk3Name;
	}

	public void setTk3Name(String tk3Name) {
		this.tk3Name = tk3Name;
	}

	public String getTk4Name() {
		return tk4Name;
	}

	public void setTk4Name(String tk4Name) {
		this.tk4Name = tk4Name;
	}

	public String getTk5Name() {
		return tk5Name;
	}

	public void setTk5Name(String tk5Name) {
		this.tk5Name = tk5Name;
	}

	public String getTk6Name() {
		return tk6Name;
	}

	public void setTk6Name(String tk6Name) {
		this.tk6Name = tk6Name;
	}

	public String getTk7Name() {
		return tk7Name;
	}

	public void setTk7Name(String tk7Name) {
		this.tk7Name = tk7Name;
	}

	public String getTk8Name() {
		return tk8Name;
	}

	public void setTk8Name(String tk8Name) {
		this.tk8Name = tk8Name;
	}

	public String getTk9Name() {
		return tk9Name;
	}

	public void setTk9Name(String tk9Name) {
		this.tk9Name = tk9Name;
	}

	public String getTk10Name() {
		return tk10Name;
	}

	public void setTk10Name(String tk10Name) {
		this.tk10Name = tk10Name;
	}

	public Integer getTk1Allow() {
		return tk1Allow;
	}

	public void setTk1Allow(Integer tk1Allow) {
		this.tk1Allow = tk1Allow;
	}

	public Integer getTk2Allow() {
		return tk2Allow;
	}

	public void setTk2Allow(Integer tk2Allow) {
		this.tk2Allow = tk2Allow;
	}

	public Integer getTk3Allow() {
		return tk3Allow;
	}

	public void setTk3Allow(Integer tk3Allow) {
		this.tk3Allow = tk3Allow;
	}

	public Integer getTk4Allow() {
		return tk4Allow;
	}

	public void setTk4Allow(Integer tk4Allow) {
		this.tk4Allow = tk4Allow;
	}

	public Integer getTk5Allow() {
		return tk5Allow;
	}

	public void setTk5Allow(Integer tk5Allow) {
		this.tk5Allow = tk5Allow;
	}

	public Integer getTk6Allow() {
		return tk6Allow;
	}

	public void setTk6Allow(Integer tk6Allow) {
		this.tk6Allow = tk6Allow;
	}

	public Integer getTk7Allow() {
		return tk7Allow;
	}

	public void setTk7Allow(Integer tk7Allow) {
		this.tk7Allow = tk7Allow;
	}

	public Integer getTk8Allow() {
		return tk8Allow;
	}

	public void setTk8Allow(Integer tk8Allow) {
		this.tk8Allow = tk8Allow;
	}

	public Integer getTk9Allow() {
		return tk9Allow;
	}

	public void setTk9Allow(Integer tk9Allow) {
		this.tk9Allow = tk9Allow;
	}

	public Integer getTk10Allow() {
		return tk10Allow;
	}

	public void setTk10Allow(Integer tk10Allow) {
		this.tk10Allow = tk10Allow;
	}

	public Integer getTk1Required() {
		return tk1Required;
	}

	public void setTk1Required(Integer tk1Required) {
		this.tk1Required = tk1Required;
	}

	public Integer getTk2Required() {
		return tk2Required;
	}

	public void setTk2Required(Integer tk2Required) {
		this.tk2Required = tk2Required;
	}

	public Integer getTk3Required() {
		return tk3Required;
	}

	public void setTk3Required(Integer tk3Required) {
		this.tk3Required = tk3Required;
	}

	public Integer getTk4Required() {
		return tk4Required;
	}

	public void setTk4Required(Integer tk4Required) {
		this.tk4Required = tk4Required;
	}

	public Integer getTk5Required() {
		return tk5Required;
	}

	public void setTk5Required(Integer tk5Required) {
		this.tk5Required = tk5Required;
	}

	public Integer getTk6Required() {
		return tk6Required;
	}

	public void setTk6Required(Integer tk6Required) {
		this.tk6Required = tk6Required;
	}

	public Integer getTk7Required() {
		return tk7Required;
	}

	public void setTk7Required(Integer tk7Required) {
		this.tk7Required = tk7Required;
	}

	public Integer getTk8Required() {
		return tk8Required;
	}

	public void setTk8Required(Integer tk8Required) {
		this.tk8Required = tk8Required;
	}

	public Integer getTk9Required() {
		return tk9Required;
	}

	public void setTk9Required(Integer tk9Required) {
		this.tk9Required = tk9Required;
	}

	public Integer getTk10Required() {
		return tk10Required;
	}

	public void setTk10Required(Integer tk10Required) {
		this.tk10Required = tk10Required;
	}
	
	/*public BigDecimal getMinimumInvioceAmount() {
	return minimumInvioceAmount;
	}
	
	public void setMinimumInvioceAmount(BigDecimal minimumInvioceAmount) {
		this.minimumInvioceAmount = minimumInvioceAmount;
	}
	
	public BigDecimal getMinimumPersonInvioceAmount() {
		return minimumPersonInvioceAmount;
	}
	
	public void setMinimumPersonInvioceAmount(BigDecimal minimumPersonInvioceAmount) {
		this.minimumPersonInvioceAmount = minimumPersonInvioceAmount;
	}
	
	public BigDecimal getCapPersonInvoiceAmount() {
		return capPersonInvoiceAmount;
	}
	
	public void setCapPersonInvoiceAmount(BigDecimal capPersonInvoiceAmount) {
		this.capPersonInvoiceAmount = capPersonInvoiceAmount;
	}
	
	public BigDecimal getMinimumPersonDayInvoiceAmount() {
		return minimumPersonDayInvoiceAmount;
	}
	
	public void setMinimumPersonDayInvoiceAmount(
			BigDecimal minimumPersonDayInvoiceAmount) {
		this.minimumPersonDayInvoiceAmount = minimumPersonDayInvoiceAmount;
	}
	
	public BigDecimal getMinimumPersonPeriodInvoiceAmount() {
		return minimumPersonPeriodInvoiceAmount;
	}
	
	public void setMinimumPersonPeriodInvoiceAmount(
			BigDecimal minimumPersonPeriodInvoiceAmount) {
		this.minimumPersonPeriodInvoiceAmount = minimumPersonPeriodInvoiceAmount;
	}
	
	public BigDecimal getCapPersonPeriodInvoiceAmount() {
		return capPersonPeriodInvoiceAmount;
	}
	
	public void setCapPersonPeriodInvoiceAmount(
			BigDecimal capPersonPeriodInvoiceAmount) {
		this.capPersonPeriodInvoiceAmount = capPersonPeriodInvoiceAmount;
	}
	
	public BigDecimal getCapTotalInvoiceAmount() {
		return capTotalInvoiceAmount;
	}
	
	public void setCapTotalInvoiceAmount(BigDecimal capTotalInvoiceAmount) {
		this.capTotalInvoiceAmount = capTotalInvoiceAmount;
	}*/

	
}
