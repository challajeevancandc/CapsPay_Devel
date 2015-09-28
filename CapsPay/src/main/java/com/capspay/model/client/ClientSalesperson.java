package com.capspay.model.client;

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

import com.capspay.model.setup.Salesperson;


/**
 * model for client - Client Sales Person
 * 
 * @author pdevi
 * 
 */

@NamedQueries({
	@NamedQuery(name = "ClientSalesperson.getClientSalespersonList", 
			query="SELECT c FROM ClientSalesperson c WHERE c.deleted = 0 AND c.clientId=:clientId") 
	                      
})
@Entity
@Table(name = "cl_client_salesperson")
public class ClientSalesperson implements Serializable {
	
	private static final long serialVersionUID = -7828404938747098098L;
	
	public static String GET_CLIENT_SALES_PERSON_LIST = "ClientSalesperson.getClientSalespersonList";
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idClient_salesperson")
	private Long clientSalespersonId;

	@Column(name = "idClient")
	private Long clientId;
	
	@Column(name = "idSalesperson")
	private Long salespersonId;
	
	@Column(name = "salesperson_code")
	private String salespersonCode;
	
	@Column(name = "am_customer_num")
	private String customerNumber;
	
	@Column(name = "rate_year_1",precision = 9, scale = 2)
	private BigDecimal rateYear1;
	
	@Column(name = "rate_year_2",precision = 9, scale = 2)
	private BigDecimal rateYear2;
	
	@Column(name = "rate_year_3",precision = 9, scale = 2)
	private BigDecimal rateYear3;
	
	@Column(name = "effectiveDate")
	private String effectiveDate;
	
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
	
	@OneToOne(orphanRemoval = true, fetch = FetchType.EAGER)
	@JoinColumn(name = "idSalesperson", updatable = false, insertable = false)
	Salesperson salesperson;

	public Long getClientSalespersonId() {
		return clientSalespersonId;
	}

	public void setClientSalespersonId(Long clientSalespersonId) {
		this.clientSalespersonId = clientSalespersonId;
	}

	public Long getClientId() {
		return clientId;
	}

	public void setClientId(Long clientId) {
		this.clientId = clientId;
	}

	public Long getSalespersonId() {
		return salespersonId;
	}

	public void setSalespersonId(Long salespersonId) {
		this.salespersonId = salespersonId;
	}

	public String getSalespersonCode() {
		return salespersonCode;
	}

	public void setSalespersonCode(String salespersonCode) {
		this.salespersonCode = salespersonCode;
	}

	public String getCustomerNumber() {
		return customerNumber;
	}

	public void setCustomerNumber(String customerNumber) {
		this.customerNumber = customerNumber;
	}

	public BigDecimal getRateYear1() {
		return rateYear1;
	}

	public void setRateYear1(BigDecimal rateYear1) {
		this.rateYear1 = rateYear1;
	}

	public BigDecimal getRateYear2() {
		return rateYear2;
	}

	public void setRateYear2(BigDecimal rateYear2) {
		this.rateYear2 = rateYear2;
	}

	public BigDecimal getRateYear3() {
		return rateYear3;
	}

	public void setRateYear3(BigDecimal rateYear3) {
		this.rateYear3 = rateYear3;
	}

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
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

	public Salesperson getSalesperson() {
		return salesperson;
	}

	public void setSalesperson(Salesperson salesperson) {
		this.salesperson = salesperson;
	}
	
}
