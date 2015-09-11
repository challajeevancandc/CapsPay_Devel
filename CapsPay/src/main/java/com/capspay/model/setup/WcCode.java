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
 * model for set up WcCode
 * 
 * @author bpatil
 * 
 */

@NamedQueries({
	@NamedQuery(name = "WcCode.getWcCodeList", 
							query = "SELECT wc FROM WcCode wc WHERE wc.deleted = 0  ORDER BY wc.wcCodeId, wc.wcCode, wc.description  "),
	@NamedQuery(name = "WcCode.getWcCodeComboList", 
							query = "SELECT wc FROM WcCode wc WHERE wc.deleted = 0  ORDER BY wc.wcCodeId, wc.wcCode, wc.description  ") 							
})


@Entity
@Table(name = "cf_wc_code")
public class WcCode implements Serializable {

	private static final long serialVersionUID = -1317945505018898124L;

	public static final String GET_WC_CODE_LIST = "WcCode.getWcCodeList";
	public static final String GET_WC_CODE_COMBO_LIST = "WcCode.getWcCodeComboList";


	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idwc_code")
	private Long wcCodeId;

	@Column(name = "wc_code")
	private String wcCode;

	@Column(name = "description")
	private String description;

	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;

	

	public Long getWcCodeId() {
		return wcCodeId;
	}

	public void setWcCodeId(Long wcCodeId) {
		 if(wcCodeId == null){
            this.wcCodeId =0L;
       }else{
    	   this.wcCodeId = wcCodeId;
       }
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
