package com.capspay.dto.combo;

import java.io.Serializable;

public class OfficeComboDto implements Serializable {

	private static final long serialVersionUID = -7013375258906295942L;

	private Integer officeId;
//	private String officeName;
	private String officeAbbreviation;
	private Integer isVirtualOffice;
	private String processCenterName;
	
	public Integer getOfficeId() {
		return officeId;
	}

	public void setOfficeId(Integer officeId) {
		this.officeId = officeId;
	}

	/*public String getOfficeName() {
		return officeName;
	}

	public void setOfficeName(String officeName) {
		this.officeName = officeName;
	}*/

	public String getOfficeAbbreviation() {
		return officeAbbreviation;
	}

	public void setOfficeAbbreviation(String officeAbbreviation) {
		this.officeAbbreviation = officeAbbreviation;
	}

	public Integer getIsVirtualOffice() {
		return isVirtualOffice;
	}

	public void setIsVirtualOffice(Integer isVirtualOffice) {
		this.isVirtualOffice = isVirtualOffice;
	}

	public String getProcessCenterName() {
		return processCenterName;
	}

	public void setProcessCenterName(String processCenterName) {
		this.processCenterName = processCenterName;
	}

	
}
