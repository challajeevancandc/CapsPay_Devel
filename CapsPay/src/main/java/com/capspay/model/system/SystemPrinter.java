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
@Table(name = "sys_printer")
public class SystemPrinter implements Serializable {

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
	
	@Column(name = "create_datetime", updatable = false)
	private Date createDatetime;
	
	@Column(name = "update_count")
	private int updateCount;
	
	@Column(name = "update_user")
	private Long updateUser;
	
	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();;
	
	@OneToOne(orphanRemoval = true, fetch = FetchType.EAGER)
	@JoinColumn(name = "idOffice", updatable = false, insertable = false)
	Office officeObj;

	public Long getPrinterId() {
		return printerId;
	}

	public void setPrinterId(Long printerId) {
		this.printerId = printerId;
	}
	
	public Long getOfficeId() {
		return officeId;
	}

	public void setOfficeId(Long officeId) {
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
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
