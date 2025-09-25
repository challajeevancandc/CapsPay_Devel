package com.capspay.dto.gtn;

import java.io.Serializable;
import java.util.Date;

public class BankCheckNumberDto implements Serializable {

	/**
	 * 
	 */
	private static final long serialVersionUID = -1169441328544832966L;

	private Integer bankCheckNumberId;

	private Integer bankId;

	private Long nextCheckNumber;

	private Long lockNumber;

	private Date lockDatetime;

	private int lockUser;

	private long invoiceGroupId;

	private int checksCount;

	private String errorMessage;

	private boolean ok = true;

	private boolean noNewChecksInBatch = false;

	private long firstCheckNumber;

	private long lastCheckNumber;

	private String sumNetAmount;

	private String checkSortOrder;

	private Long eorId;

	public Integer getBankCheckNumberId() {
		return bankCheckNumberId;
	}

	public void setBankCheckNumberId(Integer bankCheckNumberId) {
		this.bankCheckNumberId = bankCheckNumberId;
	}

	public Integer getBankId() {
		return bankId;
	}

	public void setBankId(Integer bankId) {
		this.bankId = bankId;
	}

	public Long getNextCheckNumber() {
		return nextCheckNumber;
	}

	public void setNextCheckNumber(Long nextCheckNumber) {
		this.nextCheckNumber = nextCheckNumber;
	}

	public Long getLockNumber() {
		return lockNumber;
	}

	public void setLockNumber(Long lockNumber) {
		this.lockNumber = lockNumber;
	}

	public Date getLockDatetime() {
		return lockDatetime;
	}

	public void setLockDatetime(Date lockDatetime) {
		this.lockDatetime = lockDatetime;
	}

	public int getLockUser() {
		return lockUser;
	}

	public void setLockUser(int lockUser) {
		this.lockUser = lockUser;
	}

	public long getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}

	public int getChecksCount() {
		return checksCount;
	}

	public void setChecksCount(int checksCount) {
		this.checksCount = checksCount;
	}

	public String getErrorMessage() {
		return errorMessage;
	}

	public void setErrorMessage(String errorMessage) {
		this.errorMessage = errorMessage;
	}

	public boolean isOk() {
		return ok;
	}

	public void setOk(boolean ok) {
		this.ok = ok;
	}

	public boolean isNoNewChecksInBatch() {
		return noNewChecksInBatch;
	}

	public void setNoNewChecksInBatch(boolean noNewChecksInBatch) {
		this.noNewChecksInBatch = noNewChecksInBatch;
	}

	public long getFirstCheckNumber() {
		return firstCheckNumber;
	}

	public void setFirstCheckNumber(long firstCheckNumber) {
		this.firstCheckNumber = firstCheckNumber;
	}

	public long getLastCheckNumber() {
		return lastCheckNumber;
	}

	public void setLastCheckNumber(long lastCheckNumber) {
		this.lastCheckNumber = lastCheckNumber;
	}

	public String getSumNetAmount() {
		return sumNetAmount;
	}

	public void setSumNetAmount(String sumNetAmount) {
		this.sumNetAmount = sumNetAmount;
	}

	public String getCheckSortOrder() {
		return checkSortOrder;
	}

	public void setCheckSortOrder(String checkSortOrder) {
		this.checkSortOrder = checkSortOrder;
	}

	public Long getEorId() {
		return eorId;
	}

	public void setEorId(Long eorId) {
		this.eorId = eorId;
	}
}
