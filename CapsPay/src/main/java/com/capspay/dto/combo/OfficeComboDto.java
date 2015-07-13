package com.capspay.dto.combo;

import java.io.Serializable;

public class OfficeComboDto implements Serializable {

	private static final long serialVersionUID = -7013375258906295942L;

	private Long id;
	private String officeName;
	private String officeAbrev;
	private Integer virtualOffice = 0;

	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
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

	public Integer getVirtualOffice() {
		return virtualOffice;
	}

	public void setVirtualOffice(Integer virtualOffice) {
		this.virtualOffice = virtualOffice;
	}

}
