package com.capspay.dto.timecard;

import java.util.List;

public class TimecardTrackingKeysDto {
	private long timecardHeaderId;
	private String tk1Value;
	private String tk2Value;
    private String tk3Value;
    private String tk4Value;
    private String tk5Value;
    private String tk6Value;
    private String tk7Value;
    private String tk8Value;
    private String tk9Value;
    private String tk10Value;
    private Integer userId;
    
    private String recordType;
    
    List<TimecardDayTrackingKeysDto> timecardDayTrackingKeysList;
    List<TimecardExpenseTrackingKeysDto> timecardExpenseTrackingKeysList;
    
	public long getTimecardHeaderId() {
		return timecardHeaderId;
	}
	public void setTimecardHeaderId(long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}
	public String getTk1Value() {
		return tk1Value;
	}
	public void setTk1Value(String tk1Value) {
		this.tk1Value = tk1Value;
	}
	public String getTk2Value() {
		return tk2Value;
	}
	public void setTk2Value(String tk2Value) {
		this.tk2Value = tk2Value;
	}
	public String getTk3Value() {
		return tk3Value;
	}
	public void setTk3Value(String tk3Value) {
		this.tk3Value = tk3Value;
	}
	public String getTk4Value() {
		return tk4Value;
	}
	public void setTk4Value(String tk4Value) {
		this.tk4Value = tk4Value;
	}
	public String getTk5Value() {
		return tk5Value;
	}
	public void setTk5Value(String tk5Value) {
		this.tk5Value = tk5Value;
	}
	public String getTk6Value() {
		return tk6Value;
	}
	public void setTk6Value(String tk6Value) {
		this.tk6Value = tk6Value;
	}
	public String getTk7Value() {
		return tk7Value;
	}
	public void setTk7Value(String tk7Value) {
		this.tk7Value = tk7Value;
	}
	public String getTk8Value() {
		return tk8Value;
	}
	public void setTk8Value(String tk8Value) {
		this.tk8Value = tk8Value;
	}
	public String getTk9Value() {
		return tk9Value;
	}
	public void setTk9Value(String tk9Value) {
		this.tk9Value = tk9Value;
	}
	public String getTk10Value() {
		return tk10Value;
	}
	public void setTk10Value(String tk10Value) {
		this.tk10Value = tk10Value;
	}
	public List<TimecardDayTrackingKeysDto> getTimecardDayTrackingKeysList() {
		return timecardDayTrackingKeysList;
	}
	public void setTimecardDayTrackingKeysList(List<TimecardDayTrackingKeysDto> timecardDayTrackingKeysList) {
		this.timecardDayTrackingKeysList = timecardDayTrackingKeysList;
	}
	public List<TimecardExpenseTrackingKeysDto> getTimecardExpenseTrackingKeysList() {
		return timecardExpenseTrackingKeysList;
	}
	public void setTimecardExpenseTrackingKeysList(List<TimecardExpenseTrackingKeysDto> timecardExpenseTrackingKeysList) {
		this.timecardExpenseTrackingKeysList = timecardExpenseTrackingKeysList;
	}
	public String getRecordType() {
		return recordType;
	}
	public void setRecordType(String recordType) {
		this.recordType = recordType;
	}
	public Integer getUserId() {
		return userId;
	}
	public void setUserId(Integer userId) {
		this.userId = userId;
	}

}
