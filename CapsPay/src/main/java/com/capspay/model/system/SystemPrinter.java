package com.capspay.model.system;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.FetchType;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.JoinColumn;
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.OneToOne;
import javax.persistence.Table;

import com.capspay.model.setup.Office;

@NamedQueries({
	@NamedQuery(name="SystemPrinter.getSystemPrinterList" , 
	                      query="SELECT s FROM SystemPrinter s WHERE s.deleted = 0 ORDER BY s.printerName")
})

@Entity
@Table(name = "Sys_Printer")
public class SystemPrinter implements Serializable {

	private static final long serialVersionUID = -3288411861411322770L;

	public static final String GET_ALL_SYSTEM_PRINTERS_LIST = "SystemPrinter.getSystemPrinterList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Printer_Id")
	private Integer printerId;

	@Column(name = "Printer_Name")
	private String printerName;

	@Column(name = "Office_Id")
	private Integer officeId;

	@Column(name = "Is_Report_Printer")
	private int reportPrinter;

	@Column(name = "Is_Check_Printer")
	private int checkPrinter;

	@Column(name = "Is_Deleted")
	private int deleted;

	@Column(name = "Created_On", updatable = false)
	private Date createDatetime;

	@Column(name = "Update_Count")
	private int updateCount;

	@Column(name = "Updated_By")
	private Integer updateUser;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@OneToOne(orphanRemoval = true, fetch = FetchType.EAGER)
	@JoinColumn(name = "Office_Id", updatable = false, insertable = false)
	Office officeObj;

	public Integer getPrinterId() {
		return printerId;
	}

	public void setPrinterId(Integer printerId) {
		this.printerId = printerId;
	}

	public Integer getOfficeId() {
		return officeId;
	}

	public void setOfficeId(Integer officeId) {
		this.officeId = officeId;
	}

	public String getPrinterName() {
		return printerName;
	}

	public void setPrinterName(String printerName) {
		this.printerName = printerName;
	}

	public int getReportPrinter() {
		return reportPrinter;
	}

	public void setReportPrinter(int reportPrinter) {
		this.reportPrinter = reportPrinter;
	}

	public int getCheckPrinter() {
		return checkPrinter;
	}

	public void setCheckPrinter(int checkPrinter) {
		this.checkPrinter = checkPrinter;
	}

	public int getDeleted() {
		return deleted;
	}

	public void setDeleted(int deleted) {
		this.deleted = deleted;
	}

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
	}

	public int getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(int updateCount) {
		this.updateCount = updateCount;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Office getOfficeObj() {
		return officeObj;
	}

	public void setOfficeObj(Office officeObj) {
		this.officeObj = officeObj;
	}

}
