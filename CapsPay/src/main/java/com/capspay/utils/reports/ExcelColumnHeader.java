package com.capspay.utils.reports;

public class ExcelColumnHeader {

	public String headerName;
	public int isHidden;
	public int isGrouped;

	public String getHeaderName() {
		return headerName;
	}

	public void setHeaderName(String headerName) {
		this.headerName = headerName;
	}

	public int getIsHidden() {
		return isHidden;
	}

	public void setIsHidden(int isHidden) {
		this.isHidden = isHidden;
	}

	public int getIsGrouped() {
		return isGrouped;
	}

	public void setIsGrouped(int isGrouped) {
		this.isGrouped = isGrouped;
	}

}
