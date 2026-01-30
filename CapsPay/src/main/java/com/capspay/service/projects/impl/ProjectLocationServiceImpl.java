package com.capspay.service.projects.impl;

import java.util.*;
import java.util.stream.Collectors;

import com.capspay.dto.common.ProjectLocationResponse;
import com.capspay.dto.projects.LocationDto;
import com.capspay.dto.projects.ProjectLocationDataDto;
import org.apache.commons.lang3.StringUtils;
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

import static com.capspay.utils.ApplicationConstants.CapsPayOneSource;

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


	@Override
	public List<ProjectLocationDto> getProjectLocationList(Integer projectId, Integer isExternalUser, boolean isCopyLocations, Integer updateUser) throws Exception {
		logger.info("ProjectLocationServiceImpl -> getProjectLocationList");
		try {
			if (isCopyLocations) {
				String source = "CapsPay-Int";
				//Copying Previous year Holidays
				if(isExternalUser == 1){
					source = "CapsPay-Ext";
				}
				projectLocationDao.insertAllLocations(projectId, updateUser,source);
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
					
					if (projectLocationDto.getCity()==null || projectLocationDto.getCity().isEmpty()) {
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
							
							if (projectLocationDto.getCity()==null || projectLocationDto.getCity().isEmpty()) {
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

				if(projectLocationDto.getDeleted() == 1 && "CapsPayOne".equalsIgnoreCase(projectLocation.getSource())){
					throw new Exception("This work location is associated with a project created by FPS, it can be deleted via FPS or contact system support");
				}

				if (projectLocationDto.getDeleted() == 0 &&  projectLocationDto.getCountry().equalsIgnoreCase("US")  ) {
					
					if (projectLocationDto.getCity()==null || projectLocationDto.getCity().isEmpty()) {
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
							
							if (projectLocationDto.getCity()==null || projectLocationDto.getCity().isEmpty()) {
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
				}
				projectLocation.setUpdateDatetime(new Date());

				projectLocation = this.projectLocationDao.saveOrUpdateProjectLocation(projectLocation);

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
				ccmails = String.join(",", coordinatorsEmails);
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
		return addressVerificationService.geoCodeAddressNew(avd);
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
				|| CommonUtil.nullCheck(projectLocation.getState()).isEmpty()
				|| CommonUtil.nullCheck(projectLocation.getCountry()).isEmpty()) {
			message = message + CommonUtil.invalidParams.getMessage();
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
		if (!ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(projectLocation.getAddress1())) && CommonUtil.nullCheck(projectLocation.getAddress1()).length() > 50) {
			message = message + (message.length() > 0 ? " | " : "") + "Address1 cannot exceed 50 characters";
		}
		if (!ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(projectLocation.getZip())) && CommonUtil.nullCheck(projectLocation.getZip()).length() > 10) {
			message = message + (message.length() > 0 ? " | " : "") + "Zip cannot exceed 10 characters";
		}
		return message;
	}

	@Override
	public List<ProjectLocationResponse> saveOrUpdateProjectLocations(ProjectLocationDataDto projectLocationDtoList) {
		List<ProjectLocationResponse> responseListVo = new ArrayList<ProjectLocationResponse>();
		if (projectLocationDtoList != null && projectLocationDtoList.getLocationList().size() > 0 && (projectLocationDtoList.getLocationList().size() < 5 || CapsPayOneSource.equalsIgnoreCase(projectLocationDtoList.getSource()))) {
			List<LocationDto> locationList = projectLocationDtoList.getLocationList();
			Map<String, List<LocationDto>> groupedByAttributes = locationList.stream()
					.collect(Collectors.groupingBy(dto -> dto.getLocationId() + ":" + dto.getZip()));

			Boolean isDuplicateFound = groupedByAttributes.values().stream().anyMatch(list -> list.size() > 1);
			if (isDuplicateFound) {
				ProjectLocationResponse responseVo = new ProjectLocationResponse();
				responseVo.setIsSuccess(0);
				responseVo.setMessage("Duplicate Location found");
				responseListVo.add(responseVo);
				return responseListVo;
			}
			for (LocationDto projLocationDto : projectLocationDtoList.getLocationList()) {
				ProjectLocationResponse responseVo = new ProjectLocationResponse();
				Integer projectLocationId = 0;
				Integer updateCount = 0;
				Boolean update = false;
				try {
					ProjectLocationDto pld = new ProjectLocationDto();
					pld.setIsFMSRequest(1);

					BeanUtils.copyProperties(projLocationDto, pld);

					pld.setUpdateUser(projectLocationDtoList.getUpdateUser());
					pld.setProjectId(projectLocationDtoList.getProjectId());
					pld.setProjectLocationId(CommonUtil.nullCheck(pld.getProjectLocationId()));
					pld.setDeleted(CommonUtil.nullCheck(pld.getDeleted()));
					if (pld.getDeleted() != 1) {
						Integer isLocationAvailable = projectLocationDao.isLocationAvailable(pld.getProjectId(), pld.getLocationId(), CommonUtil.nullCheck(projectLocationDtoList.getIsExternalUser()));
						if (CommonUtil.nullCheck(isLocationAvailable) == 0) {
							throw new Exception("Invalid Location");
						}
					}
					if (CommonUtil.nullCheck(pld.getProjectLocationId()) == 0) {
						Map<String, String> result = projectLocationDao.getProjectLocationId(pld.getProjectId(), pld.getZip(), pld.getLocationId());
						if (result != null) {
							projectLocationId = Integer.parseInt(String.valueOf(result.get("projectLocationId")));
							updateCount = Integer.parseInt(String.valueOf(result.get("updateCount")));
							pld.setProjectLocationId(projectLocationId);
							pld.setUpdateCount(updateCount);
							update = true;
						}
						pld.setSource(projectLocationDtoList.getSource());
					}
					Integer projectLocationId2 = CommonUtil.nullCheck(pld.getProjectLocationId());

					if (CommonUtil.nullCheck(projectLocationId) > 0 && pld.getDeleted() != 1) {
						throw new Exception("Location already exists");
					} else if (pld.getDeleted() == 1) {
						if(!"CapsPayOne".equalsIgnoreCase(projectLocationDtoList.getSource())){
							throw new Exception("This work location is associated with a project created by FPS, it can be deleted via FPS or contact system support");
						}
						if (CommonUtil.nullCheck(pld.getProjectLocationId()) > 0) {
							Integer isProjectLocationInUse = projectLocationDao.IsProjectLocationInUse(pld.getProjectLocationId(), projectLocationDtoList.getIsExternalUser());
							if (CommonUtil.nullCheck(isProjectLocationInUse) == 1) {
								responseVo.setIsInUse(CommonUtil.nullCheck(isProjectLocationInUse));
								throw new Exception("Location is used in batch");
							} else {
								projectLocationDao.deleteProjectLocationDetails(pld.getProjectLocationId(), pld.getDeleted(), pld.getUpdateUser());
								responseVo.setIsSuccess(1);
								responseVo.setMessage("Project Location Deleted Succesfully");
								responseVo.setLocationId(pld.getLocationId());
								responseVo.setZip(pld.getZip());
								responseListVo.add(responseVo);
								continue;
							}
						} else {
							throw new Exception("Location not avaliable");
						}
					} else if (CommonUtil.nullCheck(pld.getProjectLocationId()) > 0 && pld.getDeleted() == 0) {
						Integer isProjectLocationInUse = projectLocationDao.IsProjectLocationInUse(pld.getProjectLocationId(), projectLocationDtoList.getIsExternalUser());
						ProjectLocation existingProjectLocation = commonDao.getEntityById(ProjectLocation.class, pld.getProjectLocationId());
						if (CommonUtil.nullCheck(isProjectLocationInUse) == 1 && ((!existingProjectLocation.getCountry().equalsIgnoreCase(pld.getCountry()))
								|| (!CommonUtil.nullCheck(existingProjectLocation.getState()).equalsIgnoreCase(CommonUtil.nullCheck(pld.getState())))
								|| (!CommonUtil.nullCheck(existingProjectLocation.getZip()).equalsIgnoreCase(CommonUtil.nullCheck(pld.getZip())))
								|| (!CommonUtil.nullCheck((existingProjectLocation.getLocationId() + "")).equalsIgnoreCase(CommonUtil.nullCheck(pld.getLocationId() + ""))))) {
							responseVo.setIsInUse(CommonUtil.nullCheck(isProjectLocationInUse));
							throw new Exception("Location is used in batch");
						}
					}
					pld = this.saveOrUpdateProjectLocation(pld);

					if (!ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(pld.getMessage()))) {
						throw new Exception(pld.getMessage());
					} else {
						Integer isProjectLocationInUse = projectLocationDao.IsProjectLocationInUse(pld.getProjectLocationId(), projectLocationDtoList.getIsExternalUser());
						responseVo.setMessage(projectLocationId2 > 0 ? "Project Location Updated Successfully." : "Project Location Added Successfully.");
						responseVo.setIsSuccess(1);
						responseVo.setLocationId(pld.getLocationId());
						responseVo.setProjectLocationId(pld.getProjectLocationId());
						responseVo.setIsInUse(CommonUtil.nullCheck(isProjectLocationInUse));
						responseVo.setAddress1(pld.getAddress1());
						responseVo.setCity(pld.getCity());
						responseVo.setCountry(pld.getCountry());
						responseVo.setLocationName(pld.getLocationName());
						responseVo.setLocationCode(pld.getLocationCode());
						responseVo.setState(pld.getState());
						responseVo.setZip(pld.getZip());
						responseListVo.add(responseVo);
					}
				} catch (Exception e) {
					BeanUtils.copyProperties(projLocationDto, responseVo);
					responseVo.setIsSuccess(0);
					responseVo.setMessage(e.getMessage());
					responseListVo.add(responseVo);
				}
			}
		}
		return responseListVo;
	}

	@Override
	public void addAllLocationAsProjectLocation (Integer projectId, Integer updateUser,String source) throws Exception{
		projectLocationDao.insertAllLocations(projectId,updateUser,source);
	}

	@Override
	public List<Map<String,Object>> getProjectLocationsByParams(Integer projectId, String searchString) throws Exception {
		logger.info("ProjectLocationServiceImpl -> getProjectLocationsByParams projectId: "+projectId+" searchString: "+searchString);
		return projectLocationDao.getProjectLocationsByParams(projectId, searchString);
	}

	@Override
	public ProjectLocationDto getProjectLocationByProjectLocationId(Integer projectLocationId, Integer projectId, String locationCode, String zip) throws Exception{
		return projectLocationDao.getProjectLocationByProjectLocationId(projectLocationId, projectId, locationCode, zip);
	}

	@Override
	public List<ProjectLocationDto> getProjectLocationByParams(Integer projectId, String zipCode, String city, String state) throws Exception {
		return projectLocationDao.getProjectLocationByParams( projectId, zipCode, city, state);
	}

	@Override
	public List<Map<String, Object>> getZipAndLocationByCityAndState(String city, String state) throws Exception {
		return projectLocationDao.getZipAndLocationByCityAndState(city, state);
	}

    @Override
    public ProjectLocationDto getLocationDetailsByZipAndContractId(String zip, Integer contractId) {
        return projectLocationDao.getLocationDetailsByZipAndContractId(zip, contractId);
    }
}
