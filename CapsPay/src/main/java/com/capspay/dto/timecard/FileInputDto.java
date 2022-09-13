package com.capspay.dto.timecard;

public class FileInputDto {
	
	Integer fileInputId;
	String fileRefId;
	
	public FileInputDto() {}
	
	public Integer getFileInputId() {
		return fileInputId;
	}
	public void setFileInputId(Integer fileInputId) {
		this.fileInputId = fileInputId;
	}
	public String getFileRefId() {
		return fileRefId;
	}
	public void setFileRefId(String fileRefId) {
		this.fileRefId = fileRefId;
	}
	
}
