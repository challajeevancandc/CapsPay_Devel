/**
 * 
 */
package com.capspay.dto.eor;

import java.io.Serializable;

import com.capspay.dto.gtn.GtnBatchInfoDto;

/**
 * @author vyella
 *
 */
public class PreInvoiceBatchDataVO implements  Serializable{
	/**
	 * 
	 */
	private static final long serialVersionUID = 1L;
	private GtnBatchInfoDto batchInfo;
	private PreInvoiceAuditDto result;
	private Integer isPensionAdjustment;
	private Integer updatedUser;
	
	public GtnBatchInfoDto getBatchInfo() {
		return batchInfo;
	}
	public void setBatchInfo(GtnBatchInfoDto batchInfo) {
		this.batchInfo = batchInfo;
	}
	public PreInvoiceAuditDto getResult() {
		return result;
	}
	public void setResult(PreInvoiceAuditDto result) {
		this.result = result;
	}
	public Integer getIsPensionAdjustment() {
		return isPensionAdjustment;
	}
	public void setIsPensionAdjustment(Integer isPensionAdjustment) {
		this.isPensionAdjustment = isPensionAdjustment;
	}
	public Integer getUpdatedUser() {
		return updatedUser;
	}
	public void setUpdatedUser(Integer updatedUser) {
		this.updatedUser = updatedUser;
	}
	
}
