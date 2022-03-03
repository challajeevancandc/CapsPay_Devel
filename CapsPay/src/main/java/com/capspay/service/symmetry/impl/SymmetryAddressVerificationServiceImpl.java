package com.capspay.service.symmetry.impl;

import org.apache.commons.lang.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;

import com.capspay.service.symmetry.SymmetryAddressVerificationService;
import com.capspay.utils.ApplicationConstants;
import com.symmetry.ste.OptionType;
import com.symmetry.ste.STEException;
import com.symmetry.ste.STEObjectPool;
import com.symmetry.ste.STEPayrollCalculator;
import com.symmetry.ste.WebServiceLocationCodeV2;
import com.symmetry.ste.WebServiceType;

@Service (value = "symmetryAddressVerificationService")
public class SymmetryAddressVerificationServiceImpl implements SymmetryAddressVerificationService {
	@Autowired
	STEObjectPool steObjectPool;
	
	@Autowired
	Environment environment;
	
	@Override
	public AddressVerificationData geoCodeAddress(AddressVerificationData addressVerificationData) throws STEException {
		
		// Check for Territories GEO CODE
		if ("VI".equals(addressVerificationData.getOriginalState())  // US Virgin Islands - 78-000-0000
				|| "PR".equals(addressVerificationData.getOriginalState()) // Puerto Rico - 72-000-0000
				|| "MP".equals(addressVerificationData.getOriginalState()) // Northern Mariana Islands - 69-000-0000
				|| "GU".equals(addressVerificationData.getOriginalState()) // Guam - 66-000-0000
				|| "AS".equals(addressVerificationData.getOriginalState())) // American Samoa - 60-000-0000 
		{
			addressVerificationData.setGeoCoded(true);
			
			addressVerificationData.setMunicipalityCode(ApplicationConstants.EMPTY_STRING);
			addressVerificationData.setSchoolDistrictCode(ApplicationConstants.EMPTY_STRING);
			addressVerificationData.setTransitDistrictCode(ApplicationConstants.EMPTY_STRING);
			
			if (StringUtils.isNotBlank(addressVerificationData.getOriginalAddress1())) {
				addressVerificationData.setNormalizedAddress1(addressVerificationData.getOriginalAddress1().toUpperCase());			
			} 
			
			
			if (StringUtils.isNotBlank(addressVerificationData.getOriginalCity())) {
				addressVerificationData.setNormalizedCity(addressVerificationData.getOriginalCity().toUpperCase());
			} 
			
			if (StringUtils.isNotBlank(addressVerificationData.getOriginalState())) {
				addressVerificationData.setNormalizedState(addressVerificationData.getOriginalState().toUpperCase());
			}
			
			if (StringUtils.isNotBlank(addressVerificationData.getOriginalZip())) {
				addressVerificationData.setNormalizedZip(addressVerificationData.getOriginalZip().toUpperCase());
			} 
			
			if ("VI".equals(addressVerificationData.getOriginalState())) {
				addressVerificationData.setLocationCode("78-000-0000");
			} else if ("PR".equals(addressVerificationData.getOriginalState())) {
				addressVerificationData.setLocationCode("72-000-0000");
			} else if ("MP".equals(addressVerificationData.getOriginalState())) {
				addressVerificationData.setLocationCode("69-000-0000");
			} else if ("GU".equals(addressVerificationData.getOriginalState())) {
				addressVerificationData.setLocationCode("66-000-0000");
			} else if ("AS".equals(addressVerificationData.getOriginalState())) {
				addressVerificationData.setLocationCode("60-000-0000");
			}
			
		} else {
			STEPayrollCalculator ste = steObjectPool.checkOut();
			String arch = System.getProperty("os.name", "");
			if (arch.toLowerCase().contains("win")) {
	   			ste.setOption(OptionType.LOGGING_LEVEL, "DEBUG");
	   			ste.setOption(OptionType.LOGFILE_DIRECTORY, "C:\\SymmetryLogs");    
			} else {
				ste.setOption(OptionType.LOGGING_LEVEL, "DEBUG");
	   			ste.setOption(OptionType.LOGFILE_DIRECTORY, environment.getProperty("SYMMETRY_ADDR_LOGS"));
			}
			ste.setWebService (WebServiceType.STE_LOC_CODE, environment.getProperty("STE_ADDR_URL"), null,  environment.getProperty("STE_ADDR_USER") , environment.getProperty("STE_ADDR_PWD"), null);
			/*
			 * System.out.println("Address -- " +
			 * addressVerificationData.getOriginalAddress1() + " , " +
			 * addressVerificationData.getOriginalAddress2() + " , " +
			 * addressVerificationData.getOriginalCity() + " , " +
			 * addressVerificationData.getOriginalState() + " , " +
			 * addressVerificationData.getOriginalZip() + " , " +
			 * addressVerificationData.getOriginalLatitude() + " , " +
			 * addressVerificationData.getOriginalLongitude());
			 */
			
			WebServiceLocationCodeV2 serviceLocationCodeV2 = ste.webServiceLocationCodeV2(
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
				}
				else {
					addressVerificationData.setGeoCoded(false);
				}
				
			} else {
				steObjectPool.checkIn(ste);
				throw new STEException("Symmetry service is down for address verification. Please try later.");
			}
			
			steObjectPool.checkIn(ste);
		}
		
		
		
		return addressVerificationData;
	}
	
	@Override
	public AddressVerificationData psdCode(AddressVerificationData addressVerificationData) throws STEException {
		
			STEPayrollCalculator ste = steObjectPool.checkOut();
			ste.setWebService (WebServiceType.STE_LOC_CODE, environment.getProperty("STE_ADDR_URL"), null,  environment.getProperty("STE_ADDR_USER") , environment.getProperty("STE_ADDR_PWD"), null);
			
			WebServiceLocationCodeV2 serviceLocationCodeV2 = ste.webServiceLocationCodeV2(
					addressVerificationData.getOriginalAddress1(),
					addressVerificationData.getOriginalAddress2(),
					addressVerificationData.getOriginalCity(),
					addressVerificationData.getOriginalState(),
					addressVerificationData.getOriginalZip(),
					addressVerificationData.getOriginalLatitude(),
					addressVerificationData.getOriginalLongitude());

			if (serviceLocationCodeV2.getHttpStatus() == 200) {
				addressVerificationData.setpSDCode(serviceLocationCodeV2.getPSDcode());
				addressVerificationData.setpSDRate(serviceLocationCodeV2.getPSDrate());				
				
			} else {
				steObjectPool.checkIn(ste);
				throw new STEException("Symmetry service is down. Please try later.");
			}
			
			steObjectPool.checkIn(ste);
		
		
		return addressVerificationData;
	}

}
