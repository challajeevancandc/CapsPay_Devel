package com.capspay.dto.system;

import java.io.Serializable;
import java.util.Date;

public class SystemPrinterDto implements Serializable {

	private static final long serialVersionUID = -609283948790566494L;

	private Integer printerId;
	private String printerName;
	private Integer officeId;
	private int reportPrinter;
	private int checkPrinter;
	private int deleted = 0;
	private Date createDatetime;
	private int updateCount = 0;
	private Integer updateUser;
	private Date updateDatetime;
	private String officeName;
	private String userId;

	public Integer getPrinterId() {
		return printerId;
	}

	public String getPrinterName() {
		return printerName;
	}

	public Integer getOfficeId() {
		return officeId;
	}

	public int getReportPrinter() {
		return reportPrinter;
	}

	public int getCheckPrinter() {
		return checkPrinter;
	}

	public int getDeleted() {
		return deleted;
	}

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public int getUpdateCount() {
		return updateCount;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setPrinterId(Integer printerId) {
		this.printerId = printerId;
	}

	public void setPrinterName(String printerName) {
		this.printerName = printerName;
	}

	public void setOfficeId(Integer officeId) {
		this.officeId = officeId;
	}

	public void setReportPrinter(int reportPrinter) {
		this.reportPrinter = reportPrinter;
	}

	public void setCheckPrinter(int checkPrinter) {
		this.checkPrinter = checkPrinter;
	}

	public void setDeleted(int deleted) {
		this.deleted = deleted;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
	}

	public void setUpdateCount(int updateCount) {
		this.updateCount = updateCount;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public String getOfficeName() {
		return officeName;
	}

	public void setOfficeName(String officeName) {
		this.officeName = officeName;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

}
