package com.capspay.model.rules;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Hg_Ot_Rule_Multiplier_Detail")
public class OtRuleMultiplierDetail implements Serializable {

	private static final long serialVersionUID = 7317610416439334359L;
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Ot_Rule_Multiplier_Detail_Id")
	private Long otRuleMultiplierDetailId;
	
	@Column(name = "Rule_Multiplier")
	private Integer ruleMultiplier;
	
	@Column(name = "Rule_Hours", precision = 5, scale = 5)
	private BigDecimal ruleHours;
	
	@Column(name = "Ot_Rule_Detail_Id")
	private Long otRuleDetailId;
	
	@Column(name = "Ot_Rule_Multiplier_Id")
	private Integer otRuleMultiplierId;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;
	
	@Column(name = "Created_On", updatable = false)
	private Date createDatetime;
	
	@Column(name = "Updated_On")
	private Date updateDatetime;
	
	@Column(name = "Updated_By")
	private Integer updateUser;

	public Long getOtRuleMultiplierDetailId() {
		return otRuleMultiplierDetailId;
	}

	public void setOtRuleMultiplierDetailId(Long otRuleMultiplierDetailId) {
		this.otRuleMultiplierDetailId = otRuleMultiplierDetailId;
	}

	public Integer getRuleMultiplier() {
		return ruleMultiplier;
	}

	public void setRuleMultiplier(Integer ruleMultiplier) {
		this.ruleMultiplier = ruleMultiplier;
	}

	public BigDecimal getRuleHours() {
		return ruleHours;
	}

	public void setRuleHours(BigDecimal ruleHours) {
		this.ruleHours = ruleHours;
	}

	public Long getOtRuleDetailId() {
		return otRuleDetailId;
	}

	public void setOtRuleDetailId(Long otRuleDetailId) {
		this.otRuleDetailId = otRuleDetailId;
	}

	public Integer getOtRuleMultiplierId() {
		return otRuleMultiplierId;
	}

	public void setOtRuleMultiplierId(Integer otRuleMultiplierId) {
		this.otRuleMultiplierId = otRuleMultiplierId;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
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
		this.updateDatetime = updateDatetime;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}
}
