package com.capspay.model.setup;

import lombok.Data;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.PrePersist;
import javax.persistence.PreUpdate;
import javax.persistence.Table;
import javax.persistence.Temporal;
import javax.persistence.TemporalType;

/**
 * Entity representing a Fee Period
 * Uses JPA lifecycle callbacks for automatic audit field management
 *
 * @author CAPSPay
 */
@Data
@Entity
@Table(name = "Cf_Fee_Period")
public class FeePeriod implements Serializable {

	private static final long serialVersionUID = 1L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Fee_Period_Id")
	private Integer feePeriodId;

	@Temporal(TemporalType.DATE)
	@Column(name = "Start_Date")
	private Date startDate;

	@Temporal(TemporalType.DATE)
	@Column(name = "End_Date")
	private Date endDate;

	@Column(name = "Cap_Amount")
	private BigDecimal capAmount;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Created_On", updatable = false)
	@Temporal(TemporalType.TIMESTAMP)
	private Date createDatetime;

	@Column(name = "Created_By", updatable = false)
	private Integer createUser;

	@Column(name = "Updated_On")
	@Temporal(TemporalType.TIMESTAMP)
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	/**
	 * JPA lifecycle callback executed before entity is persisted
	 * Automatically sets creation audit fields
	 */
	@PrePersist
	protected void onCreate() {
		Date now = new Date();
		if (this.createDatetime == null) {
			this.createDatetime = now;
		}
		if (this.updateDatetime == null) {
			this.updateDatetime = now;
		}
		if (this.updateCount == null) {
			this.updateCount = 0;
		}
		if (this.deleted == null) {
			this.deleted = 0;
		}
	}

	/**
	 * JPA lifecycle callback executed before entity is updated
	 * Automatically updates modification audit fields and increments update count
	 */
	@PreUpdate
	protected void onUpdate() {
		this.updateDatetime = new Date();
		if (this.updateCount != null) {
			this.updateCount++;
		}
	}
}

