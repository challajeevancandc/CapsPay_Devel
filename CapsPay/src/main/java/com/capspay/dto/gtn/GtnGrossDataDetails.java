package com.capspay.dto.gtn;

import java.io.Serializable;
import java.math.BigDecimal;

public class GtnGrossDataDetails implements Serializable {

	private static final long serialVersionUID = 1L;

	private String country;
	
	private String locationCode; // workGeoCode
	
	private String municipalityCode;
	
	private String schoolDistrictCode;
	
	private String transitCode;
	
	private BigDecimal wages;
	
	private BigDecimal hours;
	
	private int isSupplementalPay;
	
	private BigDecimal canadaFedWages;
	
	private int locationId;
	
	private String workCountry;
	
	private String workState;
	
	private String workCity;
	
	
	
	
	
	
	private int jeddId;
	

}
