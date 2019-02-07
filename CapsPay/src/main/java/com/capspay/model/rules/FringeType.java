package com.capspay.model.rules;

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
 * 
 * @author svangara
 * 
 */
@NamedQueries({
	@NamedQuery(name = "FringeType.getFringeTypeComboList", 
					query = "SELECT f FROM FringeType f WHERE f.deleted = 0 ORDER BY f.fringeType, f.fringeSubType ") 
})

@Entity
@Table(name = "Fr_Fringe_Type")
public class FringeType implements Serializable {

	private static final long serialVersionUID = 8278414424838695680L;

	public static final String GET_FRINGE_TYPE_COMBO_LIST = "FringeType.getFringeTypeComboList";

	/**
	 * 
	 */
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Fr_Fringe_Type_Id")
	private Integer fringeTypeId;

	@Column(name = "Fringe_Type")
	private String fringeType;

	@Column(name = "Fringe_Sub_Type")
	private String fringeSubType;

	@Column(name = "Description")
	private String description;

	@Column(name = "Lia_Gl_Acct")
	private String liableGLAccount;

	@Column(name = "Print_Order")
	private Integer printOrder;

	@Column(name = "Calc_Order")
	private Integer calcOrder;

	@Column(name = "Is_Holiday")
	private Integer isHoliday;

	@Column(name = "Is_Vacation")
	private Integer isVacation;

	@Column(name = "Is_Pension")
	private Integer isPension;

	@Column(name = "Is_Welfare")
	private Integer isWelfare;

	@Column(name = "Is_Annuity")
	private Integer isAnnuity;

	@Column(name = "Is_401K")
	private Integer is401k;

	@Column(name = "Tk1_Val")
	private String tk1Val;

	@Column(name = "Tk2_Val")
	private String tk2Val;

	@Column(name = "Tk3_Val")
	private String tk3Val;

	@Column(name = "Tk4_Val")
	private String tk4Val;

	@Column(name = "Tk5_Val")
	private String tk5Val;

	@Column(name = "Tk6_Val")
	private String tk6Val;

	@Column(name = "Tk7_Val")
	private String tk7Val;

	@Column(name = "Tk8_Val")
	private String tk8Val;

	@Column(name = "Tk9_Val")
	private String tk9Val;

	@Column(name = "Tk10_Val")
	private String tk10Val;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "Is_Send_To_AP")
	private Integer isSendToAp;


	public String getFringeType() {
		return fringeType;
	}

	public Integer getFringeTypeId() {
		return fringeTypeId;
	}

	public void setFringeTypeId(Integer fringeTypeId) {
		this.fringeTypeId = fringeTypeId;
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

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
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

	public Integer getIsSendToAp() {
		return isSendToAp;
	}

	public void setIsSendToAp(Integer isSendToAp) {
		this.isSendToAp = isSendToAp;
	}

}
