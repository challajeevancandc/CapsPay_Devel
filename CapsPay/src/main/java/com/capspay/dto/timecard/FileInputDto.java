package com.capspay.dto.timecard;

public class FileInputDto {

	private Integer fileInputId;
	private String fileRefId;
	private String uploadFileName;
	private String url;

	private Integer batchId;
	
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

	public String getUploadFileName() {
		return uploadFileName;
	}

	public void setUploadFileName(String uploadFileName) {
		this.uploadFileName = uploadFileName;
	}

	public String getUrl() {
		return url;
	}

	public void setUrl(String url) {
		this.url = url;
	}

	public Integer getBatchId() {
		return batchId;
	}

	public void setBatchId(Integer batchId) {
		this.batchId = batchId;
	}
	
	
}
