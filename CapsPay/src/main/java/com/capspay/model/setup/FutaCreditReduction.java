package com.capspay.model.setup;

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

/**
 * model for set up FutaCreditReduction
 * 
 * @author pdevi
 * 
 */
@NamedQueries({
	@NamedQuery(name = "FutaCreditReduction.getFutaCreditReductionList", 
			query = "SELECT fcreduction FROM FutaCreditReduction fcreduction WHERE fcreduction.deleted = 0 ORDER BY fcreduction.state , fcreduction.year , fcreduction.effectiveDate , fcreduction.updateDatetime "),
	@NamedQuery(name = "FutaCreditReduction.checkFutaCreditReduction", 
			query = "SELECT Count(fcreduction) FROM FutaCreditReduction fcreduction WHERE fcreduction.deleted = 0 AND fcreduction.state = :state AND fcreduction.year = :year AND fcreduction.effectiveDate = :effectiveDate ") 
	})

@Entity
@Table(name = "pr_futa_credit_reduction")
public class FutaCreditReduction implements Serializable {

	private static final long serialVersionUID = -2792541879744772801L;
	public static final String GET_FUTA_CREDIT_REDUCTION_LIST = "FutaCreditReduction.getFutaCreditReductionList";
	public static final String CHECK_FUTA_CREDIT_REDUCTION = "FutaCreditReduction.checkFutaCreditReduction";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idfuta_credit_reduction")
	private Long futaCreditReductionId;

	@Column(name = "state")
	private String state;

	@Column(name = "year")
	private Integer year;

	@Column(name = "rate")
	private Double rate;

	@Column(name = "effective_date")
	private Date effectiveDate;

	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "create_datetime", updatable = false)
	private Date createDatetime;

	@Column(name = "update_datetime")
	private Date updateDatetime;

	@Column(name = "update_user")
	private Long updateUser;

	

	public Long getFutaCreditReductionId() {
		return futaCreditReductionId;
	}

	public void setFutaCreditReductionId(Long futaCreditReductionId) {
		this.futaCreditReductionId = futaCreditReductionId;
	}

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
	}

	public Integer getYear() {
		return year;
	}

	public void setYear(Integer year) {
		this.year = year;
	}

	public Double getRate() {
		return rate;
	}

	public void setRate(Double rate) {
		this.rate = rate;
	}

	public Date getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(Date effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		if (deleted == null) {
			this.deleted = 0;
		} else {
			this.deleted = deleted;
		}
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		if (updateCount == null) {
			this.updateCount = 0;
		} else {
			this.updateCount = updateCount + 1;
		}
	}

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		Date today = new Date();
		if (updateDatetime == null) {
			this.updateDatetime = today;
		} else {
			this.updateDatetime = updateDatetime;
		}
	}

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

}
