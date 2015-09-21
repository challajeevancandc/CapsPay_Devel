package com.capspay.model.client;

import java.io.Serializable;
import java.util.Date;
import java.util.List;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.FetchType;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.JoinColumn;
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.OneToMany;
import javax.persistence.Table;
import com.capspay.model.setup.BenefitGroup;


/**
 * model for client - Client Benefit Group
 * 
 * @author pdevi
 * 
 */

@NamedQueries({
	@NamedQuery(name = "ClientBenefitGroup.getClientBenefitGroupList", 
			query="SELECT c FROM ClientBenefitGroup c WHERE c.deleted = 0 AND c.clientId=:clientId") 
	                      
})

@Entity
@Table(name = "cl_client_benefit_grp")
public class ClientBenefitGroup implements Serializable{

	/**
	 * 
	 */
	private static final long serialVersionUID = -7473025154729741409L;
	public static String GET_CLIENT_PROD_JOB_NUM_LIST = "ClientBenefitGroup.getClientBenefitGroupList";
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idclient_benefit_grp")
	private Long clientBenefitGroupId;
	
	@Column(name = "idClient")
	private Long clientId;
	
	@Column(name = "idbenefit_group")
	private Long benefitGroupId;
	
	@Column(name = "zz_benefit_grp")
	private String benefitGroup;
	
	@Column(name = "benefit_grp_id")
	private String benefitGrpId;
	
	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "create_datetime", updatable = false)
	private Date createDatetime;
	
	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;
	
	@OneToMany(orphanRemoval = true, fetch = FetchType.EAGER)
	@JoinColumn(name="idbenefit_group")
	List<BenefitGroup> benefitGroupList;

	public List<BenefitGroup> getBenefitGroupList() {
		return benefitGroupList;
	}

	public void setBenefitGroupList(List<BenefitGroup> benefitGroupList) {
		this.benefitGroupList = benefitGroupList;
	}

	public Long getClientBenefitGroupId() {
		return clientBenefitGroupId;
	}

	public void setClientBenefitGroupId(Long clientBenefitGroupId) {
		this.clientBenefitGroupId = clientBenefitGroupId;
	}

	public Long getClientId() {
		return clientId;
	}

	public void setClientId(Long clientId) {
		this.clientId = clientId;
	}

	public String getBenefitGroup() {
		return benefitGroup;
	}

	public void setBenefitGroup(String benefitGroup) {
		this.benefitGroup = benefitGroup;
	}

	public Long getBenefitGroupId() {
		return benefitGroupId;
	}

	public void setBenefitGroupId(Long benefitGroupId) {
		this.benefitGroupId = benefitGroupId;
	}

	public String getBenefitGrpId() {
		return benefitGrpId;
	}

	public void setBenefitGrpId(String benefitGrpId) {
		this.benefitGrpId = benefitGrpId;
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}
	


	
}
