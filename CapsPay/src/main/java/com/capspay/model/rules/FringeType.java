package com.capspay.model.rules;

import java.io.Serializable;
import java.math.BigInteger;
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
 * model for rules - Fringe Type
 * 
 * @author svangara
 * 
 */
@NamedQueries({
	@NamedQuery(name = "FringeType.getFringeTypeList",
					query = "SELECT f FROM FringeType f WHERE f.deleted = 0 ORDER BY f.fringeType, f.fringeSubType, f.printOrder "),
	@NamedQuery(name = "FringeType.getFringeTypeComboList", 
					query = "SELECT f FROM FringeType f WHERE f.deleted = 0 ORDER BY f.fringeType, f.fringeSubType ") 
})
@Entity
@Table(name = "fr_fringe_type")
public class FringeType implements Serializable {

	private static final long serialVersionUID = 8278414424838695680L;

	public static final String GET_FRINGE_TYPE_LIST = "FringeType.getFringeTypeList";
	public static final String GET_FRINGE_TYPE_COMBO_LIST = "FringeType.getFringeTypeComboList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idfr_fringe_type")
	private BigInteger fringeTypeId;

	@Column(name = "fringe_type")
	private String fringeType;

	@Column(name = "fringe_sub_type")
	private String fringeSubType;

	@Column(name = "description")
	private String description;

	@Column(name = "lia_gl_acct")
	private String liableGLAccount;

	@Column(name = "print_order")
	private Integer printOrder;

	@Column(name = "calc_order")
	private Integer calcOrder;

	@Column(name = "is_holiday")
	private Integer isHoliday;

	@Column(name = "is_vacation")
	private Integer isVacation;

	@Column(name = "is_pension")
	private Integer isPension;

	@Column(name = "is_welfare")
	private Integer isWelfare;

	@Column(name = "is_annuity")
	private Integer isAnnuity;

	@Column(name = "is_401k")
	private Integer is401k;

	@Column(name = "tk1_val")
	private String tk1Val;

	@Column(name = "tk2_val")
	private String tk2Val;

	@Column(name = "tk3_val")
	private String tk3Val;

	@Column(name = "tk4_val")
	private String tk4Val;

	@Column(name = "tk5_val")
	private String tk5Val;

	@Column(name = "tk6_val")
	private String tk6Val;
	
	@Column(name = "tk7_val")
	private String tk7Val;
	
	@Column(name = "tk8_val")
	private String tk8Val;
	
	@Column(name = "tk9_val")
	private String tk9Val;
	
	@Column(name = "tk10_val")
	private String tk10Val;
	
	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;

	public BigInteger getFringeTypeId() {
		return fringeTypeId;
	}

	public void setFringeTypeId(BigInteger fringeTypeId) {
		this.fringeTypeId = fringeTypeId;
	}

	/*public Long getFringeTypeId() {
		return fringeTypeId;
	}

	public void setFringeTypeId(Long fringeTypeId) {
		if (fringeTypeId == null) {
			this.fringeTypeId = 0L;
		} else {
			this.fringeTypeId = fringeTypeId;
		}
	}
*/
	public String getFringeType() {
		return fringeType;
	}

	public void setFringeType(String fringeType) {
		this.fringeType = fringeType;
	}

	public String getFringeSubType() {
		return fringeSubType;
	}

	public void setFringeSubType(String fringeSubType) {
		this.fringeSubType = fringeSubType;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public String getLiableGLAccount() {
		return liableGLAccount;
	}

	public void setLiableGLAccount(String liableGLAccount) {
		this.liableGLAccount = liableGLAccount;
	}

	public Integer getPrintOrder() {
		return printOrder;
	}

	public void setPrintOrder(Integer printOrder) {
		this.printOrder = printOrder;
	}

	public Integer getCalcOrder() {
		return calcOrder;
	}

	public void setCalcOrder(Integer calcOrder) {
		this.calcOrder = calcOrder;
	}

	public Integer getIsHoliday() {
		return isHoliday;
	}

	public void setIsHoliday(Integer isHoliday) {
		this.isHoliday = isHoliday;
	}

	public Integer getIsVacation() {
		return isVacation;
	}

	public void setIsVacation(Integer isVacation) {
		this.isVacation = isVacation;
	}

	public Integer getIsPension() {
		return isPension;
	}

	public void setIsPension(Integer isPension) {
		this.isPension = isPension;
	}

	public Integer getIsWelfare() {
		return isWelfare;
	}

	public void setIsWelfare(Integer isWelfare) {
		this.isWelfare = isWelfare;
	}

	public Integer getIsAnnuity() {
		return isAnnuity;
	}

	public void setIsAnnuity(Integer isAnnuity) {
		this.isAnnuity = isAnnuity;
	}

	public Integer getIs401k() {
		return is401k;
	}

	public void setIs401k(Integer is401k) {
		this.is401k = is401k;
	}

	public String getTk1Val() {
		return tk1Val;
	}

	public void setTk1Val(String tk1Val) {
		this.tk1Val = tk1Val;
	}

	public String getTk2Val() {
		return tk2Val;
	}

	public void setTk2Val(String tk2Val) {
		if (this.tk2Val == null) {
			this.tk2Val = "";
		}
		this.tk2Val = tk2Val;
	}

	public String getTk3Val() {
		return tk3Val;
	}

	public void setTk3Val(String tk3Val) {
		this.tk3Val = tk3Val;
	}

	public String getTk4Val() {
		return tk4Val;
	}

	public void setTk4Val(String tk4Val) {
		this.tk4Val = tk4Val;
	}

	public String getTk5Val() {
		return tk5Val;
	}

	public void setTk5Val(String tk5Val) {
		this.tk5Val = tk5Val;
	}

	public String getTk6Val() {
		return tk6Val;
	}

	public void setTk6Val(String tk6Val) {
		this.tk6Val = tk6Val;
	}

	public String getTk7Val() {
		return tk7Val;
	}

	public void setTk7Val(String tk7Val) {
		this.tk7Val = tk7Val;
	}

	public String getTk8Val() {
		return tk8Val;
	}

	public void setTk8Val(String tk8Val) {
		this.tk8Val = tk8Val;
	}

	public String getTk9Val() {
		return tk9Val;
	}

	public void setTk9Val(String tk9Val) {
		this.tk9Val = tk9Val;
	}

	public String getTk10Val() {
		return tk10Val;
	}

	public void setTk10Val(String tk10Val) {
		this.tk10Val = tk10Val;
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
		this.updateCount = updateCount;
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
