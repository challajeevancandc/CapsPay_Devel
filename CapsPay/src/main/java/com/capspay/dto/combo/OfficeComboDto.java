package com.capspay.dto.combo;

import java.io.Serializable;

public class OfficeComboDto implements Serializable {

	private static final long serialVersionUID = -7013375258906295942L;

	private Long officeId;
	private String officeName;
	private String officeAbrev;
	private Integer isVirtualOffice = 0;


	public Long getOfficeId() {
		return officeId;
	}

	public void setOfficeId(Long officeId) {
		this.officeId = officeId;
	}

	public String getOfficeName() {
		return officeName;
	}

	public void setOfficeName(String officeName) {
		this.officeName = officeName;
	}

	public String getOfficeAbrev() {
		return officeAbrev;
	}

	public void setOfficeAbrev(String officeAbrev) {
		this.officeAbrev = officeAbrev;
	}

	public Integer getIsVirtualOffice() {
		return isVirtualOffice;
	}

	public void setIsVirtualOffice(Integer isVirtualOffice) {
		this.isVirtualOffice = isVirtualOffice;
	}

	
}
