package com.capspay.model.setup;

import java.io.Serializable;
import java.math.BigDecimal;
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

@NamedQueries({
	@NamedQuery(name = "WcGroupDetail.getWcGroupDetailListByWcGroup", 
			query="SELECT wc FROM WcGroupDetail wc WHERE wc.deleted = 0 AND wc.wcGroupId = :wcGroupId AND wc.state = :state "
					+ "ORDER BY wc.state, wc.effectiveDate ") 
	                      
})

@Entity
@Table(name = "cf_wc_state")
public class WcGroupDetail implements Serializable {

	private static final long serialVersionUID = -2745180043033316823L;

	public static String GET_WC_GROUP_DETAIL_LIST_BY_WC_GROUP = "WcGroupDetail.getWcGroupDetailListByWcGroup";
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idwc_state")
	private Long wcGroupDetailId;
	
	@Column(name = "idwc_group")
	private Long wcGroupId;
	
	@Column(name = "idwc_code")
	private Long wcCodeId;
	
	@Column(name = "state")
	private String state;
	
	@Column(name = "effective_date")
	private String effectiveDate;
	
	@Column(name = "import_datetime")
	private Date importDatetime;
	
	@Column(name = "import_file_name")
	private String importFileName;
	
	@Column(name = "is_based_on_hours")
	private Integer isBasedOnHours;
	
	@Column(name = "is_exclude_corp")
	private Integer isExcludeCorporations;
	
	@Column(name = "rate", precision = 9, scale = 2)
	private BigDecimal rate;
	
	@Column(name = "limit", precision = 9, scale = 2)
	private BigDecimal limit;
	
	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;

	@OneToOne(orphanRemoval = true, fetch = FetchType.EAGER)
	@JoinColumn(name = "idwc_code", updatable = false, insertable = false)
	WcCode wcCodeObj;
	
	public Long getWcGroupDetailId() {
		return wcGroupDetailId;
	}

	public void setWcGroupDetailId(Long wcGroupDetailId) {
		this.wcGroupDetailId = wcGroupDetailId;
	}

	public Long getWcGroupId() {
		return wcGroupId;
	}

	public void setWcGroupId(Long wcGroupId) {
		this.wcGroupId = wcGroupId;
	}

	public Long getWcCodeId() {
		return wcCodeId;
	}

	public void setWcCodeId(Long wcCodeId) {
		this.wcCodeId = wcCodeId;
	}

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
	}

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public Date getImportDatetime() {
		return importDatetime;
	}

	public void setImportDatetime(Date importDatetime) {
		this.importDatetime = importDatetime;
	}

	public String getImportFileName() {
		return importFileName;
	}

	public void setImportFileName(String importFileName) {
		this.importFileName = importFileName;
	}

	public Integer getIsBasedOnHours() {
		return isBasedOnHours;
	}

	public void setIsBasedOnHours(Integer isBasedOnHours) {
		this.isBasedOnHours = isBasedOnHours;
	}

	public Integer getIsExcludeCorporations() {
		return isExcludeCorporations;
	}

	public void setIsExcludeCorporations(Integer isExcludeCorporations) {
		this.isExcludeCorporations = isExcludeCorporations;
	}

	public BigDecimal getRate() {
		return rate;
	}

	public void setRate(BigDecimal rate) {
		this.rate = rate;
	}

	public BigDecimal getLimit() {
		return limit;
	}

	public void setLimit(BigDecimal limit) {
		this.limit = limit;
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

	public WcCode getWcCodeObj() {
		return wcCodeObj;
	}

	public void setWcCodeObj(WcCode wcCodeObj) {
		this.wcCodeObj = wcCodeObj;
	}
	
}
