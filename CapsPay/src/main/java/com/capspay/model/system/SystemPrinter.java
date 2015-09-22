package com.capspay.model.system;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.Table;

@NamedQueries({
	@NamedQuery(name="SystemPrinter.getSystemPrinterList" , 
	                      query="SELECT s FROM SystemPrinter s WHERE s.deleted = 0 ")
})

@Entity
@Table(name = "sys_printer")
public class SystemPrinter implements Serializable{

	/**
	 * 
	 */
	private static final long serialVersionUID = -3288411861411322770L;
	
	public static final String GET_ALL_SYSTEM_PRINTERS_LIST = "SystemPrinter.getSystemPrinterList";
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idPrinter")
	private Long printerId;
	
	@Column(name = "printer_name")
	private String printerName;
	
	@Column(name = "idOffice")
	private Long officeId;
	
	@Column(name = "report_printer")
	private int reportPrinter;
	
	@Column(name = "check_printer")
	private int checkPrinter;
	
	@Column(name = "Deleted")
	private int deleted = 0;
	
	@Column(name = "create_datetime")
	private Date createDatetime;
	
	@Column(name = "update_count")
	private int updateCount;
	
	@Column(name = "update_user")
	private Long updateUser;
	
	@Column(name = "update_datetime")
	private Date updateDatetime;

	public Long getPrinterId() {
		return printerId;
	}

	public String getPrinterName() {
		return printerName;
	}

	public Long getOfficeId() {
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setPrinterId(Long printerId) {
		this.printerId = printerId;
	}

	public void setPrinterName(String printerName) {
		this.printerName = printerName;
	}

	public void setOfficeId(Long officeId) {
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

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

}
