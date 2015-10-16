package com.capspay.model.rules;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "fr_fringe_line")
public class FringeRuleLine implements Serializable {

	private static final long serialVersionUID = 1999549113236075464L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idfr_fringe_line")
	private Long fringeLineId;

	@Column(name = "idfr_fringe_rule")
	private Long fringeRuleId;

	@Column(name = "idfr_fringe_type")
	private Long fringeTypeId;

	@Column(name = "overhead_type")
	private String overheadType;

	@Column(name = "pay_to_employee")
	private Integer payToEmployee;

	@Column(name = "bill_to_client")
	private Integer billToClient;

	@Column(name = "send_to_AM")
	private Integer sentToAm;

	@Column(name = "pay_type_code")
	private String payTypeCode;

	@Column(name = "include_mp")
	private Integer includeMp;

	@Column(name = "include_np")
	private Integer includeNp;

	@Column(name = "include_ld")
	private Integer includeLd;

	@Column(name = "include_rv")
	private Integer includeRv;

	@Column(name = "include_pf")
	private Integer includePf;

	@Column(name = "incl_gross")
	private Integer includeGross;

	@Column(name = "incl_holiday")
	private Integer includeHoliday;

	@Column(name = "incl_vacation")
	private Integer includeVacation;

	@Column(name = "incl_travel_day")
	private Integer includeTravelday;

	@Column(name = "incl_idle_day")
	private Integer includeIdleDay;

	@Column(name = "include_expenses")
	private Integer includeExpense;

	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;

	public Long getFringeLineId() {
		return fringeLineId;
	}

	public void setFringeLineId(Long fringeLineId) {
		this.fringeLineId = fringeLineId;
	}

	public Long getFringeRuleId() {
		return fringeRuleId;
	}

	public void setFringeRuleId(Long fringeRuleId) {
		this.fringeRuleId = fringeRuleId;
	}

	public Long getFringeTypeId() {
		return fringeTypeId;
	}

	public void setFringeTypeId(Long fringeTypeId) {
		this.fringeTypeId = fringeTypeId;
	}

	public String getOverheadType() {
		return overheadType;
	}

	public void setOverheadType(String overheadType) {
		this.overheadType = overheadType;
	}

	public Integer getPayToEmployee() {
		return payToEmployee;
	}

	public void setPayToEmployee(Integer payToEmployee) {
		this.payToEmployee = payToEmployee;
	}

	public Integer getBillToClient() {
		return billToClient;
	}

	public void setBillToClient(Integer billToClient) {
		this.billToClient = billToClient;
	}

	public Integer getSentToAm() {
		return sentToAm;
	}

	public void setSentToAm(Integer sentToAm) {
		this.sentToAm = sentToAm;
	}

	public String getPayTypeCode() {
		return payTypeCode;
	}

	public void setPayTypeCode(String payTypeCode) {
		this.payTypeCode = payTypeCode;
	}

	public Integer getIncludeMp() {
		return includeMp;
	}

	public void setIncludeMp(Integer includeMp) {
		this.includeMp = includeMp;
	}

	public Integer getIncludeNp() {
		return includeNp;
	}

	public void setIncludeNp(Integer includeNp) {
		this.includeNp = includeNp;
	}

	public Integer getIncludeLd() {
		return includeLd;
	}

	public void setIncludeLd(Integer includeLd) {
		this.includeLd = includeLd;
	}

	public Integer getIncludeRv() {
		return includeRv;
	}

	public void setIncludeRv(Integer includeRv) {
		this.includeRv = includeRv;
	}

	public Integer getIncludePf() {
		return includePf;
	}

	public void setIncludePf(Integer includePf) {
		this.includePf = includePf;
	}

	public Integer getIncludeGross() {
		return includeGross;
	}

	public void setIncludeGross(Integer includeGross) {
		this.includeGross = includeGross;
	}

	public Integer getIncludeHoliday() {
		return includeHoliday;
	}

	public void setIncludeHoliday(Integer includeHoliday) {
		this.includeHoliday = includeHoliday;
	}

	public Integer getIncludeVacation() {
		return includeVacation;
	}

	public void setIncludeVacation(Integer includeVacation) {
		this.includeVacation = includeVacation;
	}

	public Integer getIncludeTravelday() {
		return includeTravelday;
	}

	public void setIncludeTravelday(Integer includeTravelday) {
		this.includeTravelday = includeTravelday;
	}

	public Integer getIncludeIdleDay() {
		return includeIdleDay;
	}

	public void setIncludeIdleDay(Integer includeIdleDay) {
		this.includeIdleDay = includeIdleDay;
	}

	public Integer getIncludeExpense() {
		return includeExpense;
	}

	public void setIncludeExpense(Integer includeExpense) {
		this.includeExpense = includeExpense;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

}
