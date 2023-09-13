package com.capspay.quartz.schedule.vo;

public class FMSDataVO {
	private String token;
	private MetadataResponseVO metadataResponseVO;
	private boolean isUploadedtoFMS;
	private String fileRefId;

	public String getToken() {
		return token;
	}

	public void setToken(String token) {
		this.token = token;
	}

	public MetadataResponseVO getMetadataResponseVO() {
		return metadataResponseVO;
	}

	public void setMetadataResponseVO(MetadataResponseVO metadataResponseVO) {
		this.metadataResponseVO = metadataResponseVO;
	}
	
	public boolean isUploadedtoFMS() {
		return isUploadedtoFMS;
	}
	
	public void setUploadedtoFMS(boolean isUploadedtoFMS) {
		this.isUploadedtoFMS = isUploadedtoFMS;
	}

	public String getFileRefId() {
		return fileRefId;
	}

	public void setFileRefId(String fileRefId) {
		this.fileRefId = fileRefId;
	}
}
