package com.capspay.model.system;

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
 * model for System Tracking Key Set
 * 
 * @author svangara
 * 
 */

@NamedQueries({
	@NamedQuery(name="TrackingKeySet.getTrackingKeySetList" , 
	                      query="SELECT t FROM TrackingKeySet t WHERE t.deleted = 0 ORDER BY t.setName,t.tk1Name"),
	@NamedQuery(name="TrackingKeySet.getTrackingKeySetListByTrackingKeySet" , 
	                      query="SELECT t FROM TrackingKeySet t WHERE t.deleted = 0 AND trackingKeySetId =:trackingKeySetId")
})

@Entity
@Table(name = "su_tracking_key_set")
public class TrackingKeySet implements Serializable {

	private static final long serialVersionUID = -3573968378427817694L;
	
	public static final String GET_TRACKING_KEY_SET_LIST_BY_EOR = "TrackingKeySet.getTrackingKeySetList";
	public static final String GET_TRACKING_KEY_SET_LIST_BY_CLIENT_TRACKING_KEY_SET_ID = "TrackingKeySet.getTrackingKeySetListByTrackingKeySet";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idTracking_key_set")
	private Long trackingKeySetId;

	@Column(name = "set_name")
	private String setName;

	@Column(name = "TK1_name")
	private String tk1Name;

	@Column(name = "TK2_name")
	private String tk2Name;

	@Column(name = "TK3_name")
	private String tk3Name;

	@Column(name = "TK4_name")
	private String tk4Name;

	@Column(name = "TK5_name")
	private String tk5Name;

	@Column(name = "TK6_name")
	private String tk6Name;

	@Column(name = "TK7_name")
	private String tk7Name;

	@Column(name = "TK8_name")
	private String tk8Name;

	@Column(name = "TK9_name")
	private String tk9Name;

	@Column(name = "TK10_name")
	private String tk10Name;

	@Column(name = "TK1_Allow")
	private Integer tk1Allow;

	@Column(name = "TK2_Allow")
	private Integer tk2Allow;

	@Column(name = "TK3_Allow")
	private Integer tk3Allow;

	@Column(name = "TK4_Allow")
	private Integer tk4Allow;

	@Column(name = "TK5_Allow")
	private Integer tk5Allow;

	@Column(name = "TK6_Allow")
	private Integer tk6Allow;

	@Column(name = "TK7_Allow")
	private Integer tk7Allow;

	@Column(name = "TK8_Allow")
	private Integer tk8Allow;

	@Column(name = "TK9_Allow")
	private Integer tk9Allow;

	@Column(name = "TK10_Allow")
	private Integer tk10Allow;

	@Column(name = "TK1_Req")
	private Integer tk1Req;

	@Column(name = "TK2_Req")
	private Integer tk2Req;

	@Column(name = "TK3_Req")
	private Integer tk3Req;

	@Column(name = "TK4_Req")
	private Integer tk4Req;

	@Column(name = "TK5_Req")
	private Integer tk5Req;

	@Column(name = "TK6_Req")
	private Integer tk6Req;

	@Column(name = "TK7_Req")
	private Integer tk7Req;

	@Column(name = "TK8_Req")
	private Integer tk8Req;

	@Column(name = "TK9_Req")
	private Integer tk9Req;

	@Column(name = "TK10_Req")
	private Integer tk10Req;

	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;
	
	
	public Long getTrackingKeySetId() {
		return trackingKeySetId;
	}

	public void setTrackingKeySetId(Long trackingKeySetId) {
		if(trackingKeySetId == null){
			this.trackingKeySetId = 0L;
		}else{
			this.trackingKeySetId = trackingKeySetId;
		}
	}

	public String getSetName() {
		return setName;
	}

	public void setSetName(String setName) {
		this.setName = setName;
	}

	public String getTk1Name() {
		return tk1Name;
	}

	public void setTk1Name(String tk1Name) {
		this.tk1Name = tk1Name;
	}

	public String getTk2Name() {
		return tk2Name;
	}

	public void setTk2Name(String tk2Name) {
		this.tk2Name = tk2Name;
	}

	public String getTk3Name() {
		return tk3Name;
	}

	public void setTk3Name(String tk3Name) {
		this.tk3Name = tk3Name;
	}

	public String getTk4Name() {
		return tk4Name;
	}

	public void setTk4Name(String tk4Name) {
		this.tk4Name = tk4Name;
	}

	public String getTk5Name() {
		return tk5Name;
	}

	public void setTk5Name(String tk5Name) {
		this.tk5Name = tk5Name;
	}

	public String getTk6Name() {
		return tk6Name;
	}

	public void setTk6Name(String tk6Name) {
		this.tk6Name = tk6Name;
	}

	public String getTk7Name() {
		return tk7Name;
	}

	public void setTk7Name(String tk7Name) {
		this.tk7Name = tk7Name;
	}

	public String getTk8Name() {
		return tk8Name;
	}

	public void setTk8Name(String tk8Name) {
		this.tk8Name = tk8Name;
	}

	public String getTk9Name() {
		return tk9Name;
	}

	public void setTk9Name(String tk9Name) {
		this.tk9Name = tk9Name;
	}

	public String getTk10Name() {
		return tk10Name;
	}

	public void setTk10Name(String tk10Name) {
		this.tk10Name = tk10Name;
	}

	public Integer getTk1Allow() {
		return tk1Allow;
	}

	public void setTk1Allow(Integer tk1Allow) {
		this.tk1Allow = tk1Allow;
	}

	public Integer getTk2Allow() {
		return tk2Allow;
	}

	public void setTk2Allow(Integer tk2Allow) {
		this.tk2Allow = tk2Allow;
	}

	public Integer getTk3Allow() {
		return tk3Allow;
	}

	public void setTk3Allow(Integer tk3Allow) {
		this.tk3Allow = tk3Allow;
	}

	public Integer getTk4Allow() {
		return tk4Allow;
	}

	public void setTk4Allow(Integer tk4Allow) {
		this.tk4Allow = tk4Allow;
	}

	public Integer getTk5Allow() {
		return tk5Allow;
	}

	public void setTk5Allow(Integer tk5Allow) {
		this.tk5Allow = tk5Allow;
	}

	public Integer getTk6Allow() {
		return tk6Allow;
	}

	public void setTk6Allow(Integer tk6Allow) {
		this.tk6Allow = tk6Allow;
	}

	public Integer getTk7Allow() {
		return tk7Allow;
	}

	public void setTk7Allow(Integer tk7Allow) {
		this.tk7Allow = tk7Allow;
	}

	public Integer getTk8Allow() {
		return tk8Allow;
	}

	public void setTk8Allow(Integer tk8Allow) {
		this.tk8Allow = tk8Allow;
	}

	public Integer getTk9Allow() {
		return tk9Allow;
	}

	public void setTk9Allow(Integer tk9Allow) {
		this.tk9Allow = tk9Allow;
	}

	public Integer getTk10Allow() {
		return tk10Allow;
	}

	public void setTk10Allow(Integer tk10Allow) {
		this.tk10Allow = tk10Allow;
	}

	public Integer getTk1Req() {
		return tk1Req;
	}

	public void setTk1Req(Integer tk1Req) {
		if (tk1Req == null) {
			this.tk1Req = 0;
		} else {
			this.tk1Req = tk1Req;
		}
	}

	public Integer getTk2Req() {
		return tk2Req;
	}

	public void setTk2Req(Integer tk2Req) {
		if (tk2Req == null) {
			this.tk2Req = 0;
		} else {
			this.tk2Req = tk2Req;
		}
	}

	public Integer getTk3Req() {
		return tk3Req;
	}

	public void setTk3Req(Integer tk3Req) {
		if (tk3Req == null) {
			this.tk3Req = 0;
		} else {
			this.tk3Req = tk3Req;
		}
	}

	public Integer getTk4Req() {
		return tk4Req;
	}

	public void setTk4Req(Integer tk4Req) {
		if (tk4Req == null) {
			this.tk4Req = 0;
		} else {
			this.tk4Req = tk4Req;
		}
	}

	public Integer getTk5Req() {
		return tk5Req;
	}

	public void setTk5Req(Integer tk5Req) {
		if (tk5Req == null) {
			this.tk5Req = 0;
		} else {
			this.tk5Req = tk5Req;
		}
	}

	public Integer getTk6Req() {
		return tk6Req;
	}

	public void setTk6Req(Integer tk6Req) {
		if (tk6Req == null) {
			this.tk6Req = 0;
		} else {
			this.tk6Req = tk6Req;
		}
	}

	public Integer getTk7Req() {
		return tk7Req;
	}

	public void setTk7Req(Integer tk7Req) {
		if (tk7Req == null) {
			this.tk7Req = 0;
		} else {
			this.tk7Req = tk7Req;
		}
	}

	public Integer getTk8Req() {
		return tk8Req;
	}

	public void setTk8Req(Integer tk8Req) {
		if (tk8Req == null) {
			this.tk8Req = 0;
		} else {
			this.tk8Req = tk8Req;
		}
	}

	public Integer getTk9Req() {
		return tk9Req;
	}

	public void setTk9Req(Integer tk9Req) {
		if (tk9Req == null) {
			this.tk9Req = 0;
		} else {
			this.tk9Req = tk9Req;
		}
	}

	public Integer getTk10Req() {
		return tk10Req;
	}

	public void setTk10Req(Integer tk10Req) {
		if (tk10Req == null) {
			this.tk10Req = 0;
		} else {
			this.tk10Req = tk10Req;
		}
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
