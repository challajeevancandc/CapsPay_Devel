package com.capspay.service.projects.impl;

import java.util.*;

import com.amazonaws.services.guardduty.model.AwsApiCallAction;
import com.capspay.dao.projects.PayrollInputDao;
import org.apache.commons.lang.StringUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.projects.ProjectLocationDao;
import com.capspay.dto.combo.LocationComboDto;
import com.capspay.dto.combo.ProjectLocationComboDto;
import com.capspay.dto.projects.CoordinatorDataDto;
import com.capspay.dto.projects.ProjectLocationDto;
import com.capspay.model.projects.ProjectLocation;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.gtn.impl.GtnServiceHelper;
import com.capspay.service.projects.ProjectLocationService;
import com.capspay.service.symmetry.SymmetryAddressVerificationService;
import com.capspay.service.symmetry.impl.AddressVerificationData;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.EmailService;
import com.symmetry.ste.STEException;

@Service(value = "projectLocationService")
@Transactional
public class ProjectLocationServiceImpl extends ConcurrencyControllServiceUtility implements ProjectLocationService {
	private static final Logger logger = LoggerFactory.getLogger(ProjectLocationServiceImpl.class);
	@Autowired
	ProjectLocationDao projectLocationDao;

	@Autowired
	SymmetryAddressVerificationService addressVerificationService;
	
	@Autowired
	EmailService emailService;
	
	@Autowired
	CommonDao commonDao;
	
	@Autowired
	Environment environment;

	@Autowired
	PayrollInputDao payrollInputDao;


	@Override
	public List<ProjectLocationDto> getProjectLocationList(Integer projectId, Integer isExternalUser, boolean isCopyLocations, Integer updateUser) throws Exception {
		logger.info("ProjectLocationServiceImpl -> getProjectLocationList");
		try {
			if (isCopyLocations) {
				//Copying Previous year Holidays
				projectLocationDao.insertAllLocations(projectId, updateUser);
			}
			
			if (isExternalUser == null || isExternalUser == 0) {
				isExternalUser = 0;
			}
			List<ProjectLocationDto> projectLocationList = projectLocationDao.getProjectLocationList(projectId, isExternalUser);
			return projectLocationList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	public List<ProjectLocationDto> getProjectLocationData(String state) throws Exception {
		logger.info("ProjectLocationServiceImpl -> getProjectLocationData");
		
		List<ProjectLocationDto> projectLocationList = new ArrayList<ProjectLocationDto>();
		
		projectLocationList = projectLocationDao.getProjectLocationData(state);
		
		return projectLocationList;
	}
	
	public ProjectLocationDto saveOrUpdateProjectLocationApi(ProjectLocationDto projectLocationDto) throws STEException  {
		logger.info("ProjectLocationServiceImpl -> saveOrUpdateProjectLocationApi");


			ProjectLocation projectLocation = new ProjectLocation();			

				if (projectLocationDto.getCountry().equalsIgnoreCase("US") && projectLocationDto.getDeleted() == 0) {
					
					if (StringUtils.isBlank(projectLocationDto.getCity())) {
						String zipCode = projectLocationDto.getZip();
						
						if (zipCode.length() > 5) {
							zipCode = zipCode.substring(0, 5);
						}
						String geocode = getGeocodeByZip(zipCode);
						
						if (StringUtils.isNotBlank(geocode)) {
							projectLocationDto.setGeocode(geocode);
							
							String state = GtnServiceHelper.getStateByCode(geocode.substring(0,  2));							
							
							projectLocationDto.setState(state);
							
						}
					}
					
						AddressVerificationData avd = new AddressVerificationData();
						avd.setOriginalAddress1(projectLocationDto.getAddress1());
						avd.setOriginalAddress2(ApplicationConstants.EMPTY_STRING);
						avd.setOriginalCity(projectLocationDto.getCity());
						avd.setOriginalState(projectLocationDto.getState());
						avd.setOriginalZip(projectLocationDto.getZip());
			
						avd.setOriginalAddress(projectLocationDto.getAddress1()
								+ ApplicationConstants.STR_COMMA_SPACE
								+ ApplicationConstants.EMPTY_STRING
								+ ApplicationConstants.STR_COMMA_SPACE
								+ projectLocationDto.getCity()
								+ ApplicationConstants.STR_COMMA_SPACE
								+ projectLocationDto.getState()
								+ ApplicationConstants.STR_COMMA_SPACE
								+ projectLocationDto.getZip());
			
						avd = getSymmetryAddress(avd);
			           // getting data from SymmetryAddressVerificationService
						if (avd.isGeoCoded()) {
							
							projectLocationDto.setAddress1(avd.getNormalizedAddress1());
							
							if (StringUtils.isBlank(projectLocationDto.getCity())) {
								projectLocationDto.setCity(avd.getNormalizedCity());
							}
							projectLocationDto.setState(avd.getNormalizedState());
							projectLocationDto.setZip(avd.getNormalizedZip());
							projectLocationDto.setGeocode(avd.getLocationCode());
							projectLocationDto.setMunicipalityCode(avd.getMunicipalityCode());
							projectLocationDto.setSchoolDistrictCode(avd.getSchoolDistrictCode());
							projectLocationDto.setTransitDistrictCode(avd.getTransitDistrictCode());
						}
				}
				BeanUtils.copyProperties(projectLocationDto, projectLocation);
				
				// save/update/delete project location 
				if (projectLocation.getProjectLocationId() == null || projectLocation.getProjectLocationId() <= 0) {
					projectLocation.setProjectLocationId(null);
					projectLocation.setUpdateCount(0);
				} else {
					projectLocation.setUpdateCount(projectLocationDto.getUpdateCount() + 1);
				}
				projectLocation.setUpdateDatetime(new Date());
				System.out.println(projectLocation.getProjectLocationId());
				System.out.println(projectLocation.getMunicipalityCode());
				System.out.println(projectLocation.getSchoolDistrictCode());
				System.out.println(projectLocation.getTransitDistrictCode());
				projectLocation = this.projectLocationDao.saveOrUpdateProjectLocation(projectLocation);
				BeanUtils.copyProperties(projectLocation, projectLocationDto);			
			
			return projectLocationDto;
		}	
	
	public ProjectLocationDto saveOrUpdateProjectLocation(ProjectLocationDto projectLocationDto) throws Exception {
		logger.info("ProjectLocationServiceImpl -> saveOrUpdateProjectLocation");
		Integer duplicate = 0;
		int save =0;
		try {
			ProjectLocation projectLocation = new ProjectLocation();

			if (projectLocationDto.getDeleted()!=null && projectLocationDto.getDeleted() != 1) {
				duplicate = this.projectLocationDao.checkIsExistingZip(projectLocationDto.getProjectId(), projectLocationDto.getZip(), projectLocationDto.getProjectLocationId());
			}
			if (duplicate > 0) {
				projectLocationDto.setMessage("Zip code cannot be duplicated. Please select another zip code");
				projectLocationDto.setUpdateCount(-1);
			} else {
				// Concurrency Control
				if (projectLocationDto.getProjectLocationId() != null && projectLocationDto.getProjectLocationId() > 0 && projectLocationDto.getIsFMSRequest()!=1 ) {
					projectLocation = getEntityById(ProjectLocation.class, projectLocationDto.getProjectLocationId());
					checkConcurrencyControl(projectLocation.getUpdateCount(), projectLocationDto.getUpdateCount());
				}

				if (projectLocationDto.getDeleted() == 0 &&  projectLocationDto.getCountry().equalsIgnoreCase("US")  ) {
					
					if (StringUtils.isBlank(projectLocationDto.getCity())) {
						String zipCode = projectLocationDto.getZip();
						
						if (zipCode.length() > 5) {
							zipCode = zipCode.substring(0, 5);
						}
						String geocode = getGeocodeByZip(zipCode);
						
						if (StringUtils.isNotBlank(geocode)) {
							projectLocationDto.setGeocode(geocode);
							
							String state = GtnServiceHelper.getStateByCode(geocode.substring(0,  2));
							
							if (StringUtils.isNotBlank(projectLocationDto.getState()) && !projectLocationDto.getState().equalsIgnoreCase(state)) {
								throw new Exception("Address Validation error: the Location is for the state of " + projectLocationDto.getState() + " , but the address or zip is in " + state);
							}
							
							projectLocationDto.setState(state);
						}
					}
					
//					if (!isGecoded) {
						AddressVerificationData avd = new AddressVerificationData();
						avd.setOriginalAddress1(projectLocationDto.getAddress1());
						avd.setOriginalAddress2(ApplicationConstants.EMPTY_STRING);
						avd.setOriginalCity(projectLocationDto.getCity());
						avd.setOriginalState(projectLocationDto.getState());
						avd.setOriginalZip(projectLocationDto.getZip());
			
						avd.setOriginalAddress(projectLocationDto.getAddress1()
								+ ApplicationConstants.STR_COMMA_SPACE
								+ ApplicationConstants.EMPTY_STRING
								+ ApplicationConstants.STR_COMMA_SPACE
								+ projectLocationDto.getCity()
								+ ApplicationConstants.STR_COMMA_SPACE
								+ projectLocationDto.getState()
								+ ApplicationConstants.STR_COMMA_SPACE
								+ projectLocationDto.getZip());
			
						avd = getSymmetryAddress(avd);
			           // getting data from SymmetryAddressVerificationService
						if (avd.isGeoCoded()) {
							
							if (!projectLocationDto.getState().equalsIgnoreCase(avd.getNormalizedState())) {
								throw new Exception("Address Validation error: the Location is for the state of " + projectLocationDto.getState() + " , but the address or zip is in " + avd.getNormalizedState());
							}
							projectLocationDto.setAddress1(avd.getNormalizedAddress1());
							
							if (StringUtils.isBlank(projectLocationDto.getCity())) {
								projectLocationDto.setCity(avd.getNormalizedCity());
							}
							projectLocationDto.setState(avd.getNormalizedState());
							projectLocationDto.setZip(avd.getNormalizedZip());
							projectLocationDto.setGeocode(avd.getLocationCode());
							projectLocationDto.setMunicipalityCode(avd.getMunicipalityCode());
							projectLocationDto.setSchoolDistrictCode(avd.getSchoolDistrictCode());
							projectLocationDto.setTransitDistrictCode(avd.getTransitDistrictCode());
						} else {
							throw new Exception("Not able to geocode address. Please verify");
						}
//					}
				}
				BeanUtils.copyProperties(projectLocationDto, projectLocation);
				
				// save/update/delete project location 
				if (projectLocation.getProjectLocationId() == null || projectLocation.getProjectLocationId() <= 0) {
					projectLocation.setProjectLocationId(null);
					projectLocation.setUpdateCount(0);
				} else {
					projectLocation.setUpdateCount(CommonUtil.nullCheck(projectLocationDto.getUpdateCount()) + 1);
					save =1;
				}
				projectLocation.setUpdateDatetime(new Date());

				projectLocation = this.projectLocationDao.saveOrUpdateProjectLocation(projectLocation);

				if (projectLocation.getProjectLocationId() != null && projectLocation.getProjectLocationId() > 0) {
					try {
						Map<String, Object> input = new HashMap<String, Object>();
						input.put("Project_location_id", projectLocation.getProjectLocationId());
						input.put("action", save==1? projectLocation.getDeleted()==1 ? "Delete":"Update":"Add");
						input.put("userId", projectLocation.getUpdateUser());
                        payrollInputDao.payrollModificationsNotifier(input);

					} catch (Exception e) {

					}
				}
				BeanUtils.copyProperties(projectLocation, projectLocationDto);
				//location name Mapping
				if(CommonUtil.nullCheck(projectLocationDto.getProjectId())!=0) {
					Integer isExternal="CapsPayOne".equalsIgnoreCase(projectLocationDto.getSource())?1:0;
				ProjectLocationDto locationMapping = new ProjectLocationDto();
				locationMapping = this.projectLocationDao.getProjectLocationMapping(projectLocationDto.getProjectId(),projectLocationDto.getLocationId(),isExternal);
				if(locationMapping!=null) {
				projectLocationDto.setLocationName(locationMapping.getLocationName());
				projectLocationDto.setLocationCode(locationMapping.getLocationCode());
				}
				
				}
				
				//mail code for Louisiana, Georgia locations
				if (projectLocationDto.getState() != null && (projectLocationDto.getState().equals("GA") || projectLocationDto.getState().equals("LA")|| projectLocationDto.getState().equals("NJ")|| projectLocationDto.getState().equals("MA")) && projectLocationDto.getDeleted() == 0) {
					sendMails(projectLocationDto);
				}
				
			}
			
			//Checking Duplicates
			/*if (projectLocationDto.getDeleted() != 1) {
				duplicate = this.projectLocationDao.checkIsExistingZip(projectLocationDto.getProjectId(), projectLocationDto.getZip(), projectLocationDto.getProjectLocationId());
			}
			if (duplicate > 0) {
				projectLocationDto.setMessage("Zip code cannot be duplicated. Please select another zip code");
				projectLocationDto.setUpdateCount(-1);
			} else {
				projectLocation = this.projectLocationDao.saveOrUpdateProjectLocation(projectLocation);
				BeanUtils.copyProperties(projectLocation, projectLocationDto);
			}*/
			
			return projectLocationDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}		
	}
	
	private void sendMails(ProjectLocationDto projectLocationDto) {

		List<String> coordinatorsEmails = new ArrayList<String>();
		String ccmails = null;
		List<CoordinatorDataDto> coordinatorDataDto = new ArrayList<CoordinatorDataDto>();
		ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
		String serverEnvironment = resource.getString("serverEnvironment");
		logger.info("ProjectLocationServiceImpl -> Server Environment " + serverEnvironment);
		coordinatorDataDto = projectLocationDao.getClientCoOrdinatorEmailsByProjectId(projectLocationDto.getProjectId());
		
		if (coordinatorDataDto != null && !coordinatorDataDto.isEmpty()) {
			String subject = "Client:" + coordinatorDataDto.get(0).getCustomerNumber() + " & Project: " + coordinatorDataDto.get(0).getProjectName() + "";
			String message = "The project noted above has been set up with a work location of Georgia, Louisiana, Massachusetts, or New Jersey. Following tax incentive protocols, contact client to determine if they are filing for the incentive.";
			for (CoordinatorDataDto coordinatorData : coordinatorDataDto) {
				coordinatorsEmails.add(coordinatorData.getClientCoOrdinaterEmail());
			}
			
			if (coordinatorsEmails.size() > 0) {
				coordinatorsEmails.add(environment.getProperty("TAX_INCENTIVE_EMAIL"));
				ccmails = StringUtils.join(coordinatorsEmails, ',');
				emailService.sendEmail(ccmails, ApplicationConstants.EMPTY_STRING, subject, message);
			}
		}
	}
	
	@Override
	public List<LocationComboDto> getClientWorkLocationList(Integer clientId,Integer contractTypeId, Integer isExternalUser) throws Exception {
		logger.info("ProjectLocationServiceImpl -> getClientWorkLocationList");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			if (isExternalUser == null || isExternalUser == 0) {
				isExternalUser = 0;
			}
			List<LocationComboDto> locationComboDto = projectLocationDao.getClientWorkLocationList(clientId,contractTypeId, isExternalUser);
			return locationComboDto;
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "ProjectLocations", "Exception Message : "+e.getStackTrace()[1].getClassName()+" and Method :"+e.getStackTrace()[1].getMethodName()+":"+e.getMessage(), null);
			//logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<ProjectLocationDto> getProjectWorkLocationComboList(Integer projectId, Integer isExternalUser) throws Exception {
		logger.info("ProjectLocationServiceImpl -> getProjectWorkLocationComboList");
		try {
			List<ProjectLocationDto> projectLocationDtos = projectLocationDao.getProjectWorkLocationComboList(projectId, isExternalUser);
			return projectLocationDtos;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<ProjectLocationComboDto> getProjectLocationComboList(Integer projectId, Integer isExternalUser) throws Exception {
		logger.info("ProjectLocationServiceImpl -> getProjectLocationComboList");
		try {
			List<ProjectLocationComboDto> projectLocationComboList = projectLocationDao.getProjectLocationComboList(projectId, isExternalUser);
			return projectLocationComboList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public String getGeocodeByZip(final String zipCode) {
		return projectLocationDao.getSymmetryGeoCode(zipCode);
	}
	
	@Override
	public AddressVerificationData getSymmetryAddress(AddressVerificationData avd) throws STEException {
		return addressVerificationService.geoCodeAddress(avd);
	}
	
	
	public void setProjectLocationDao(ProjectLocationDao projectLocationDao) {
		this.projectLocationDao = projectLocationDao;
	}

	@Override
	public String projectLocationValidations(ProjectLocationDto projectLocation, Integer isExternalUser) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, projectLocation.getSource(), "project Coordinator Validations ", projectLocation.getUpdateUser().toString());

		String message = ApplicationConstants.EMPTY_STRING;

		if (CommonUtil.nullCheck(projectLocation.getLocationId()) == 0
				|| ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(projectLocation.getZip()))
				|| StringUtils.isBlank(CommonUtil.nullCheck(projectLocation.getState()))
				|| StringUtils.isBlank(CommonUtil.nullCheck(projectLocation.getCountry()))) {
			message = message + CommonUtil.invalidParams.getMessage();
			return message;
		}
		Integer isLocationAvailable = projectLocationDao.isLocationAvailable(projectLocation.getProjectId(), projectLocation.getLocationId(), isExternalUser);
		if (CommonUtil.nullCheck(isLocationAvailable) == 0) {
			message = message + "Invalid Location";
			return message;
		}
		if (CommonUtil.nullCheck(projectLocation.getState()).length() > 2) {
			message = message + (message.length() > 0 ? " | " : "") + "State can not exceed 2 characters";
		}
		if (CommonUtil.nullCheck(projectLocation.getCountry()).length() > 2) {
			message = message + (message.length() > 0 ? " | " : "") + "Country can not exceed 2 characters";
		}
		if (!ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(projectLocation.getCity())) && CommonUtil.nullCheck(projectLocation.getCity()).length() > 20) {
			message = message + (message.length() > 0 ? " | " : "") + "City can not exceed 20 characters";
		}
		if (!ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(projectLocation.getAddress1())) && CommonUtil.nullCheck(projectLocation.getAddress1()).length() > 40) {
			message = message + (message.length() > 0 ? " | " : "") + "Address1 cannot exceed 40 characters";
		}
		if (!ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(projectLocation.getZip())) && CommonUtil.nullCheck(projectLocation.getZip()).length() > 5) {
			message = message + (message.length() > 0 ? " | " : "") + "Zip cannot exceed 5 characters";
		}
		return message;
	}
}
