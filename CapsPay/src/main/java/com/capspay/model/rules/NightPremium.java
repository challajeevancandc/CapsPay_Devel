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
 * model for rules - NightPremium
 * 
 * @author svangara
 * 
 */
@NamedQueries({
	@NamedQuery(name="NightPremium.getNightPremiumListByRules" , 
	                      query="SELECT np FROM NightPremium np WHERE np.deleted = 0 ORDER BY npName, description "),
  	@NamedQuery(name="NightPremium.getNightPremiumComboListByRules" , 
  	                      query="SELECT np FROM NightPremium np WHERE np.deleted = 0 ORDER BY npName ")	                      
})


@Entity
@Table(name = "hg_night_premium")
public class NightPremium implements Serializable {

	private static final long serialVersionUID = -5002948860928867795L;
	
	public static final String GET_NIGHT_PREMIUM_LIST_BY_RULES = "NightPremium.getNightPremiumListByRules";
	public static final String GET_NIGHT_PREMIUM_COMBO_LIST_BY_RULES = "NightPremium.getNightPremiumComboListByRules";
	

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idnight_premium")
	private Long id;
	
	@Column(name = "NP_name")
	private String npName;
	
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

	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
	}

	public String getNpName() {
		return npName;
	}

	public void setNpName(String npName) {
		this.npName = npName;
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
