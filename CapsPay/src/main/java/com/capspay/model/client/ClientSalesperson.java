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
 * 
 * @author pdevi
 * 
 */

@NamedQueries({
	@NamedQuery(name = "ClientSalesperson.getClientSalespersonList", 
			query="SELECT c FROM ClientSalesperson c WHERE c.deleted = 0 AND c.clientId=:clientId") 
})

@Entity
@Table(name = "Cl_Client_Salesperson")
public class ClientSalesperson implements Serializable {

	private static final long serialVersionUID = -7828404938747098098L;

	public static String GET_CLIENT_SALES_PERSON_LIST = "ClientSalesperson.getClientSalespersonList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Client_Sales_Person_Id")
	private Integer clientSalespersonId;

	@Column(name = "Client_Id")
	private Integer clientId;

	@Column(name = "Sales_Person_Id")
	private Integer salespersonId;

	@Column(name = "Salesperson_Code")
	private String salespersonCode;

	@Column(name = "Am_Customer_Num")
	private String customerNumber;

	@Column(name = "Rate_Year_1", precision = 9, scale = 2)
	private BigDecimal rateYear1;

	@Column(name = "Rate_Year_2", precision = 9, scale = 2)
	private BigDecimal rateYear2;

	@Column(name = "Rate_Year_3", precision = 9, scale = 2)
	private BigDecimal rateYear3;

	@Column(name = "Effective_Date")
	private String effectiveDate;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Created_On", updatable = false)
	private Date createDatetime;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	@OneToOne(orphanRemoval = true, fetch = FetchType.EAGER)
	@JoinColumn(name = "Sales_Person_Id", updatable = false, insertable = false)
	Salesperson salesperson;

	public Integer getClientSalespersonId() {
		return clientSalespersonId;
	}

	public void setClientSalespersonId(Integer clientSalespersonId) {
		this.clientSalespersonId = clientSalespersonId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public Integer getSalespersonId() {
		return salespersonId;
	}

	public void setSalespersonId(Integer salespersonId) {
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

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public Salesperson getSalesperson() {
		return salesperson;
	}

	public void setSalesperson(Salesperson salesperson) {
		this.salesperson = salesperson;
	}

}
