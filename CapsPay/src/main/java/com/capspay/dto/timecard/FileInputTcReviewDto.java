package com.capspay.dto.timecard;

public class FileInputTcReviewDto {
	
	private String reviewFileName;
	private String reviewFileReferenceId;
	private String url;
	public String getReviewFileName() {
		return reviewFileName;
	}
	public void setReviewFileName(String reviewFileName) {
		this.reviewFileName = reviewFileName;
	}
	public String getReviewFileReferenceId() {
		return reviewFileReferenceId;
	}
	public void setReviewFileReferenceId(String reviewFileReferenceId) {
		this.reviewFileReferenceId = reviewFileReferenceId;
	}
	public String getUrl() {
		return url;
	}
	public void setUrl(String url) {
		this.url = url;
	}

}
