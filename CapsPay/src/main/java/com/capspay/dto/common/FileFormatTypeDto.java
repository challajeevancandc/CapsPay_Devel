package com.capspay.dto.common;

import java.io.Serializable;

public class FileFormatTypeDto implements Serializable  {
	private static final long serialVersionUID = 7187553376157352627L;
	
	private Integer fileFormateId;
	private String category;
	private String fileFormatType;
	
	
	public Integer getFileFormateId() {
		return fileFormateId;
	}
	public void setFileFormateId(Integer fileFormateId) {
		this.fileFormateId = fileFormateId;
	}
	public String getCategory() {
		return category;
	}
	public void setCategory(String category) {
		this.category = category;
	}
	public String getFileFormatType() {
		return fileFormatType;
	}
	public void setFileFormatType(String fileFormatType) {
		this.fileFormatType = fileFormatType;
	}
	
	
	

}
