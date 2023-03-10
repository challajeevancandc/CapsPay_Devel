package com.capspay.model.common;

import java.io.Serializable;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.Table;


@NamedQueries({
	@NamedQuery(name="Country.getCountryList" , 
	                      query="SELECT c FROM Country c")
})


@Entity
@Table(name = "Sys_Iso_Country")
public class Country implements Serializable {

	private static final long serialVersionUID = 4113771064316503662L;
	
	public static final String GET_COUNTRY_LIST = "Country.getCountryList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Iso_Country_Id")
	private Integer id;

	@Column(name = "Display_Order")
	private String displayOrder;

	@Column(name = "Iso")
	private String iso;

	@Column(name = "Country")
	private String name;
	
	@Column(name = "Country_Code")
	private String countryCode;

	public Integer getId() {
		return id;
	}

	public void setId(Integer id) {
		this.id = id;
	}

	public String getDisplayOrder() {
		return displayOrder;
	}

	public void setDisplayOrder(String displayOrder) {
		this.displayOrder = displayOrder;
	}

	public String getIso() {
		return iso;
	}

	public void setIso(String iso) {
		this.iso = iso;
	}

	public String getName() {
		return name;
	}

	public void setName(String name) {
		this.name = name;
	}

	public String getCountryCode() {
		return countryCode;
	}

	public void setCountryCode(String countryCode) {
		this.countryCode = countryCode;
	}

}
