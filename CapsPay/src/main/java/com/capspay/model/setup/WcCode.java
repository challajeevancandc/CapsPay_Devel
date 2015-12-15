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
 * 
 * @author bpatil
 * 
 */

@NamedQueries({
	@NamedQuery(name = "WcCode.getWcCodeList", 
							query = "SELECT wc FROM WcCode wc WHERE wc.deleted = 0  ORDER BY wc.wcCodeId, wc.wcCode, wc.description  "),
	@NamedQuery(name = "WcCode.getWcCodeComboList", 
							query = "SELECT wc FROM WcCode wc WHERE wc.deleted = 0  ORDER BY wc.wcCode, wc.description  ") 							
})


@Entity
@Table(name = "Cf_Wc_Code")
public class WcCode implements Serializable {

	private static final long serialVersionUID = -1317945505018898124L;

	public static final String GET_WC_CODE_LIST = "WcCode.getWcCodeList";
	public static final String GET_WC_CODE_COMBO_LIST = "WcCode.getWcCodeComboList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Wc_Code_Id")
	private Integer wcCodeId;

	@Column(name = "Wc_Code")
	private String wcCode;

	@Column(name = "Description")
	private String description;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	public Integer getWcCodeId() {
		return wcCodeId;
	}

	public void setWcCodeId(Integer wcCodeId) {
		this.wcCodeId = wcCodeId;
	}

	public String getWcCode() {
		return wcCode;
	}

	public void setWcCode(String wcCode) {
		this.wcCode = wcCode;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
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

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

}
