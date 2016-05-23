package com.capspay.service.symmetry.impl;

import org.apache.commons.lang.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.service.symmetry.SymmetryAddressVerificationService;
import com.symmetry.ste.STEException;
import com.symmetry.ste.STEObjectPool;
import com.symmetry.ste.STEPayrollCalculator;
import com.symmetry.ste.WebServiceLocationCodeV2;
import com.symmetry.ste.WebServiceType;

@Service (value = "symmetryAddressVerificationService")
public class SymmetryAddressVerificationServiceImpl implements SymmetryAddressVerificationService {
	@Autowired
	STEObjectPool steObjectPool;
	
	@Override
	public AddressVerificationData geoCodeAddress(AddressVerificationData addressVerificationData) throws STEException {
		
		STEPayrollCalculator STE = steObjectPool.checkOut();
		STE.setWebService (WebServiceType.STE_LOC_CODE, "http://lcs2.symmetry.com",                   null,  "capspr" , "582QTZ", null);
		
		WebServiceLocationCodeV2 serviceLocationCodeV2 = STE.webServiceLocationCodeV2(
				addressVerificationData.getOriginalAddress1(),
				addressVerificationData.getOriginalAddress2(),
				addressVerificationData.getOriginalCity(),
				addressVerificationData.getOriginalState(),
				addressVerificationData.getOriginalZip(),
				addressVerificationData.getOriginalLatitude(),
				addressVerificationData.getOriginalLongitude());

		if (serviceLocationCodeV2.getHttpStatus() == 200) {


			addressVerificationData.setLocationCode(serviceLocationCodeV2.getLocationCode());
			addressVerificationData.setGeoCoded(serviceLocationCodeV2.getIsGeocoded() || ((serviceLocationCodeV2.getLocationCode() != null) && (serviceLocationCodeV2.getLocationCode().length() > 10)));
			addressVerificationData.setMunicipalityCode(serviceLocationCodeV2.getMunicipalityCode());
			addressVerificationData.setSchoolDistrictCode(serviceLocationCodeV2.getSchoolCode());
			addressVerificationData.setTransitDistrictCode(serviceLocationCodeV2.getTransitDistrictCode());

			if (addressVerificationData.getOriginalLatitude() == null) {

				if (StringUtils.isNotBlank(serviceLocationCodeV2.getAddressNormalized())) {
					addressVerificationData.setNormalizedAddress(serviceLocationCodeV2.getAddressNormalized().toUpperCase());
				} else {
					addressVerificationData.setNormalizedAddress(serviceLocationCodeV2.getAddressNormalized());
				}
				//splitAddress(addressVerificationData, getInt(serviceLocationCodeV2.getAddressPrecision()));
				if (StringUtils.isNotBlank(serviceLocationCodeV2.getAddressNormalized())) {
					
				} else {
					
				}
				
				if (StringUtils.isNotBlank(serviceLocationCodeV2.getAddressNormalized())) {
					addressVerificationData.setNormalizedAddress1(serviceLocationCodeV2.getAddressNormalized().toUpperCase());			
				} else {
					addressVerificationData.setNormalizedAddress1(serviceLocationCodeV2.getAddressNormalized());
				}
				
				
				if (StringUtils.isNotBlank(serviceLocationCodeV2.getCityName())) {
					addressVerificationData.setNormalizedCity(serviceLocationCodeV2.getCityName().toUpperCase());
				} else {
					addressVerificationData.setNormalizedCity(serviceLocationCodeV2.getCityName());
				}
				
				if (StringUtils.isNotBlank(serviceLocationCodeV2.getStateAbbreviation())) {
					addressVerificationData.setNormalizedState(serviceLocationCodeV2.getStateAbbreviation().toUpperCase());
				} else {
					addressVerificationData.setNormalizedState(serviceLocationCodeV2.getStateAbbreviation());
				}
				
				if (StringUtils.isNotBlank(serviceLocationCodeV2.getZipCode())) {
					addressVerificationData.setNormalizedZip(serviceLocationCodeV2.getZipCode().toUpperCase());
				} else {
					addressVerificationData.setNormalizedZip(serviceLocationCodeV2.getZipCode());
				}
				
				addressVerificationData.setNormalizedLatitude(serviceLocationCodeV2.getLatitude());
				addressVerificationData.setNormalizedLongitude(serviceLocationCodeV2.getLongitude());
				
/*				if (addressVerificationData.isPrintDebugLines()) {

					System.out.println("Location Code: " + serviceLocationCodeV2.getLocationCode()
							+ " State Code: " + serviceLocationCodeV2.getStateCode()
							+ " County Code: " + serviceLocationCodeV2.getCountyCode()
							+ " City Code: " + serviceLocationCodeV2.getCityCode()
							+ " Municipality Code: " + serviceLocationCodeV2.getMunicipalityCode()
							+ " School District Code: " + serviceLocationCodeV2.getSchoolCode()
					        + " Transit District Code: " + serviceLocationCodeV2.getTransitDistrictCode());
					System.out.println("Geo Coded: " + serviceLocationCodeV2.getIsGeocoded()); 

	               	if ((addressVerificationData.getFaultstring() != null)
	               	  && (addressVerificationData.getFaultstring().compareTo(" ") > 0)) {

	               		System.out.println(">>> Fault String " + addressVerificationData.getFaultstring() + " <<<");
	               		
	               	}
	               	
					System.out.println("Normalized Address: " + serviceLocationCodeV2.getAddressNormalized() 
					        + " City: " + serviceLocationCodeV2.getCityName() 
			                + " State: " + serviceLocationCodeV2.getStateAbbreviation() 
			                + " Zip: " + serviceLocationCodeV2.getZipCode()); 
					System.out.println("Normalized Longitude / Lat: " + addressVerificationData.getOriginalLongitude() + " / " + addressVerificationData.getOriginalLatitude()); 
					//System.out.println("Precision: " + serviceLocationCodeV2.getAddressPrecision() + " " + serviceLocationCodeV2.getAddressPrecisionMessage());

				}*/
				
			}
			else {

				addressVerificationData.setGeoCoded(false);

				/*if (addressVerificationData.isPrintDebugLines()) {

					System.out.println("Lat/Integer look-up");
					System.out.println("Geo Coded: " + serviceLocationCodeV2.getIsGeocoded()); 
					System.out.println("Normalized Address: " + serviceLocationCodeV2.getAddressNormalized() 
					        + " City: " + serviceLocationCodeV2.getCityName() 
			                + " State: " + serviceLocationCodeV2.getStateAbbreviation() 
			                + " Zip: " + serviceLocationCodeV2.getZipCode()); 
					System.out.println("Location Code: " + serviceLocationCodeV2.getLocationCode()
							+ " State Code: " + serviceLocationCodeV2.getStateCode()
							+ " County Code: " + serviceLocationCodeV2.getCountyCode()
							+ " City Code: " + serviceLocationCodeV2.getCityCode()
							+ " Municipality Code: " + serviceLocationCodeV2.getMunicipalityCode()
							+ " School District Code: " + serviceLocationCodeV2.getSchoolCode()
					        + " Transit District Code: " + serviceLocationCodeV2.getTransitDistrictCode());
					System.out.println("Normalized Longitude / Lat: " + addressVerificationData.getOriginalLongitude() + " / " + addressVerificationData.getOriginalLatitude()); 

				}*/
				
			}
			
		
		} else {
			steObjectPool.checkIn(STE);
			throw new STEException("Symmetry service is down for address verification. Please try later.");
		}
		
		steObjectPool.checkIn(STE);
		return addressVerificationData;
	}

}
