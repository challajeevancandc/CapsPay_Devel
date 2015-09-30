package com.capspay.model.client;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.JoinColumn;
import javax.persistence.ManyToOne;
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.Table;

import com.capspay.model.rules.FringeType;

@NamedQueries({
	@NamedQuery(name = "ClientFringeMapping.getAllClientFringeMappingList", 
			query="SELECT c FROM ClientFringeMapping c WHERE c.deleted = 0 AND c.clientId=:clientId AND c.fringeRuleId =:fringeRuleId") 
})

@Entity
@Table(name = "fr_fringe_mapping")
public class ClientFringeMapping implements Serializable {

	private static final long serialVersionUID = -8381608887537568694L;
	
	public static String  GET_ALL_CLIENT_FINGE_MAPPING_LIST = "ClientFringeMapping.getAllClientFringeMappingList";
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idfr_fringe_mapping")
	private Long clientFringeMappingId;
	
	@Column(name = "idClient")
	private Long clientId;
	
	@Column(name = "idfr_fringe_rule")
	private Long fringeRuleId;
	
	@Column(name = "idfr_fringe_type")
	private Long fringeTypeId;
	
	@Column(name = "day_keys")
	private String dayKeys;
	
	@Column(name = "tk1_from")
	private String tk1From;
	
	@Column(name = "tk2_from")
	private String tk2From;
	
	@Column(name = "tk3_from")
	private String tk3From;
	
	@Column(name = "tk4_from")
	private String tk4From;
	
	@Column(name = "tk5_from")
	private String tk5From;
	
	@Column(name = "tk6_from")
	private String tk6From;
	
	@Column(name = "tk7_from")
	private String tk7From;
	
	@Column(name = "tk8_from")
	private String tk8From;
	
	@Column(name = "tk9_from")
	private String tk9From;
	
	@Column(name = "tk10_from")
	private String tk10From;
	
	@Column(name = "tk1_to")
	private String tk1To;
	
	@Column(name = "tk2_to")
	private String tk2To;
	
	@Column(name = "tk3_to")
	private String tk3To;
	
	@Column(name = "tk4_to")
	private String tk4To;
	
	@Column(name = "tk5_to")
	private String tk5To;
	
	@Column(name = "tk6_to")
	private String tk6To;
	
	@Column(name = "tk7_to")
	private String tk7To;
	
	@Column(name = "tk8_to")
	private String tk8To;
	
	@Column(name = "tk9_to")
	private String tk9To;
	
	@Column(name = "tk10_to")
	private String tk10To;
	
	@Column(name = "map_type")
	private String mapType;
	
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
	private int deleted = 0;
	
	@Column(name = "update_count")
	private Integer updateCount = 0;
	
	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();
	
	@Column(name = "update_user")
	private Long updateUser;
	
	@ManyToOne
	@JoinColumn(name = "idfr_fringe_type", insertable = false, updatable = false)
	private FringeType fringeType;

	public Long getClientFringeMappingId() {
		return clientFringeMappingId;
	}

	public void setClientFringeMappingId(Long clientFringeMappingId) {
		if(clientFringeMappingId == null){
			this.clientFringeMappingId = 0L;
		}else{
			this.clientFringeMappingId = clientFringeMappingId;
		}
	}

	public Long getClientId() {
		return clientId;
	}

	public void setClientId(Long clientId) {
		this.clientId = clientId;
	}

	public Long getFringeRuleId() {
		return fringeRuleId;
	}

	public void setFringeRuleId(Long fringeRuleId) {
		this.fringeRuleId = fringeRuleId;
	}

	public Long getFringeTypeId() {
		return fringeTypeId;
	}

	public void setFringeTypeId(Long fringeTypeId) {
		this.fringeTypeId = fringeTypeId;
	}

	public String getDayKeys() {
		return dayKeys;
	}

	public void setDayKeys(String dayKeys) {
		this.dayKeys = dayKeys;
	}

	public String getTk1From() {
		return tk1From;
	}

	public void setTk1From(String tk1From) {
		this.tk1From = tk1From;
	}

	public String getTk2From() {
		return tk2From;
	}

	public void setTk2From(String tk2From) {
		this.tk2From = tk2From;
	}

	public String getTk3From() {
		return tk3From;
	}

	public void setTk3From(String tk3From) {
		this.tk3From = tk3From;
	}

	public String getTk4From() {
		return tk4From;
	}

	public void setTk4From(String tk4From) {
		this.tk4From = tk4From;
	}

	public String getTk5From() {
		return tk5From;
	}

	public void setTk5From(String tk5From) {
		this.tk5From = tk5From;
	}

	public String getTk6From() {
		return tk6From;
	}

	public void setTk6From(String tk6From) {
		this.tk6From = tk6From;
	}

	public String getTk7From() {
		return tk7From;
	}

	public void setTk7From(String tk7From) {
		this.tk7From = tk7From;
	}

	public String getTk8From() {
		return tk8From;
	}

	public void setTk8From(String tk8From) {
		this.tk8From = tk8From;
	}

	public String getTk9From() {
		return tk9From;
	}

	public void setTk9From(String tk9From) {
		this.tk9From = tk9From;
	}

	public String getTk10From() {
		return tk10From;
	}

	public void setTk10From(String tk10From) {
		this.tk10From = tk10From;
	}

	public String getTk1To() {
		return tk1To;
	}

	public void setTk1To(String tk1To) {
		this.tk1To = tk1To;
	}

	public String getTk2To() {
		return tk2To;
	}

	public void setTk2To(String tk2To) {
		this.tk2To = tk2To;
	}

	public String getTk3To() {
		return tk3To;
	}

	public void setTk3To(String tk3To) {
		this.tk3To = tk3To;
	}

	public String getTk4To() {
		return tk4To;
	}

	public void setTk4To(String tk4To) {
		this.tk4To = tk4To;
	}

	public String getTk5To() {
		return tk5To;
	}

	public void setTk5To(String tk5To) {
		this.tk5To = tk5To;
	}

	public String getTk6To() {
		return tk6To;
	}

	public void setTk6To(String tk6To) {
		this.tk6To = tk6To;
	}

	public String getTk7To() {
		return tk7To;
	}

	public void setTk7To(String tk7To) {
		this.tk7To = tk7To;
	}

	public String getTk8To() {
		return tk8To;
	}

	public void setTk8To(String tk8To) {
		this.tk8To = tk8To;
	}

	public String getTk9To() {
		return tk9To;
	}

	public void setTk9To(String tk9To) {
		this.tk9To = tk9To;
	}

	public String getTk10To() {
		return tk10To;
	}

	public void setTk10To(String tk10To) {
		this.tk10To = tk10To;
	}

	public String getMapType() {
		return mapType;
	}

	public void setMapType(String mapType) {
		this.mapType = mapType;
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

	public int getDeleted() {
		return deleted;
	}

	public void setDeleted(int deleted) {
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

	public FringeType getFringeType() {
		return fringeType;
	}

	public void setFringeType(FringeType fringeType) {
		this.fringeType = fringeType;
	}
	
	

}
