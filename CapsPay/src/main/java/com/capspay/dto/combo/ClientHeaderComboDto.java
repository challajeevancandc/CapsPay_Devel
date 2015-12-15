package com.capspay.dto.combo;

import java.io.Serializable;

public class ClientHeaderComboDto implements Serializable {

	private static final long serialVersionUID = -3906755894687096063L;

	private Integer clientId;
	private String clientName;
	private String clientType;
	private Integer trackingKeySetId;
	private String userIdPrefix;
	private Integer isSickTimeAccrual;
	private Integer isUseShowMaint;
	private Integer useCostcodeMapping;
	private Integer ignorePremiumOt;
	private String amDept;
	private Integer diskFormatId;
	private Integer reportGroupId;

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public String getClientName() {
		return clientName;
	}

	public void setClientName(String clientName) {
		this.clientName = clientName;
	}

	public String getClientType() {
		return clientType;
	}

	public void setClientType(String clientType) {
		this.clientType = clientType;
	}

	public Integer getTrackingKeySetId() {
		return trackingKeySetId;
	}

	public void setTrackingKeySetId(Integer trackingKeySetId) {
		this.trackingKeySetId = trackingKeySetId;
	}

	public String getUserIdPrefix() {
		return userIdPrefix;
	}

	public void setUserIdPrefix(String userIdPrefix) {
		this.userIdPrefix = userIdPrefix;
	}

	public Integer getIsSickTimeAccrual() {
		return isSickTimeAccrual;
	}

	public void setIsSickTimeAccrual(Integer isSickTimeAccrual) {
		this.isSickTimeAccrual = isSickTimeAccrual;
	}

	public Integer getIsUseShowMaint() {
		return isUseShowMaint;
	}

	public void setIsUseShowMaint(Integer isUseShowMaint) {
		this.isUseShowMaint = isUseShowMaint;
	}

	public Integer getUseCostcodeMapping() {
		return useCostcodeMapping;
	}

	public void setUseCostcodeMapping(Integer useCostcodeMapping) {
		this.useCostcodeMapping = useCostcodeMapping;
	}

	public Integer getIgnorePremiumOt() {
		return ignorePremiumOt;
	}

	public void setIgnorePremiumOt(Integer ignorePremiumOt) {
		this.ignorePremiumOt = ignorePremiumOt;
	}

	public String getAmDept() {
		return amDept;
	}

	public void setAmDept(String amDept) {
		this.amDept = amDept;
	}

	public Integer getDiskFormatId() {
		return diskFormatId;
	}

	public void setDiskFormatId(Integer diskFormatId) {
		this.diskFormatId = diskFormatId;
	}

	public Integer getReportGroupId() {
		return reportGroupId;
	}

	public void setReportGroupId(Integer reportGroupId) {
		this.reportGroupId = reportGroupId;
	}

}
