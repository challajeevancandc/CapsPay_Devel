package com.capspay.service.venueInterface.impl;

import com.capspay.dao.projects.BatchDao;
import com.capspay.dao.projects.ProjectLocationDao;
import com.capspay.dao.timecard.CrewTimecardDao;
import com.capspay.dao.timecard.HourTimecardDao;
import com.capspay.dao.venueInterface.VenueInterfaceBatchDao;
import com.capspay.dao.venueInterface.VenueInterfaceEmployeeDao;
import com.capspay.dao.venueInterface.VenueInterfaceTimecardDao;
import com.capspay.dto.client.ClientEmployeeDto;
import com.capspay.dto.combo.ProjectLocationComboDto;
import com.capspay.dto.eor.TimeCardMessageDto;
import com.capspay.dto.projects.BatchDto;
import com.capspay.dto.setup.ContractUnionScheduleDto;
import com.capspay.dto.setup.OfficeDto;
import com.capspay.dto.system.LocationDto;
import com.capspay.dto.system.TrackingKeySetDto;
import com.capspay.dto.timecard.*;
import com.capspay.dto.venueInterface.VenueInterfaceBatchDto;
import com.capspay.dto.venueInterface.VenueInterfaceEmployeeDto;
import com.capspay.dto.venueInterface.VenueInterfaceJobDto;
import com.capspay.dto.venueInterface.VenueInterfaceTimecardDto;
import com.capspay.model.batch.TaxOverride;
import com.capspay.service.projects.BatchService;
import com.capspay.service.setup.ContractUnionScheduleService;
import com.capspay.service.timecard.*;
import com.capspay.service.venueInterface.VenueInterfaceEmployeeUtilService;
import com.capspay.service.venueInterface.VenueInterfaceUtilService;
import com.capspay.utils.DateUtil;
import static com.capspay.utils.HtgConstants.HOMESTATE;

import com.capspay.utils.SourceUtil;
import com.capspay.utils.VenueInterfaceStatusEnum;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.regex.Pattern;
import org.apache.commons.beanutils.BeanUtils;
import org.apache.commons.beanutils.BeanUtilsBean;
import org.apache.commons.lang.StringUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

@Service(value = "VenueInterfaceUtilService")
@Transactional
public class VenueInterfaceUtilServiceImpl implements VenueInterfaceUtilService {

	private static final Logger logger = LoggerFactory.getLogger(VenueInterfaceUtilServiceImpl.class);
	
	@Autowired
	VenueInterfaceEmployeeDao venueInterfaceEmployeeDao;
	
	@Autowired
	VenueInterfaceBatchDao venueInterfaceBatchDao;
	
	@Autowired
	VenueInterfaceTimecardDao venueInterfaceTimecardDao;
	
	@Autowired
	BatchService batchService;
	
	@Autowired
	private VenueInterfaceEmployeeUtilService venueInterfaceEmployeeUtilService;
	
	@Autowired
	private HourTimecardService hourTimecardService;
	
	@Autowired
	private FringeService fringeService;
	
	@Autowired
	HtgDeductionService htgDeductionService;
	
	@Autowired
	ProjectLocationDao projectLocationDao;
	
	@Autowired
	private TimecardIoService timecardIoService;
	
	@Autowired
	private HourTimecardDao hourTimecardDao;

	@Autowired
	private BatchDao batchDao;

	@Autowired
	private CrewTimecardDao	crewTimecardDao;

	@Autowired
	private CrewTimecardService crewTimecardService;

	@Autowired
	private OneDaySagTimecardService oneDaySagTimecardService;

	@Autowired
	private ContractUnionScheduleService contractUnionScheduleService;

	@Override
	public void updateBatchStatus(VenueInterfaceBatchDto batch) throws Exception {
		batch.setStatus(VenueInterfaceStatusEnum.PROCESSED.name());
		venueInterfaceBatchDao.updateBatchStatus(batch);
	}
	
	
	public void processVenueEmployees(VenueInterfaceJobDto job) throws Exception {
		logger.info("VenueInterfaceUtilServiceImpl ->  processVenueEmployees");
		if (job.getVenueEmployeeList() == null || job.getVenueEmployeeList().isEmpty()) {
			return;
		}

		// Get a list of SSNs and a list of existing EmEmployees for clientId existingEmEmployees
		List<String> ssscn = new ArrayList<String>();
		
		for (VenueInterfaceEmployeeDto employee : job.getVenueEmployeeList()) {
			ssscn.add(employee.getSsn());
		}
		
		if (ssscn.size() > 0) {
			logger.info("processVenueEmployees -> getClientEmployeeBySsn : "+job.getClientRow().getClientId()+" Batch Id : "+job.getVenueBatch().getBatchId());
			List<ClientEmployeeDto> emEmployees = venueInterfaceEmployeeDao.getClientEmployeeBySsn(job.getClientRow().getClientId(), ssscn);
			// Create a SSN,EmEmployee map
			Map<String, ClientEmployeeDto> emEmployeeMap = new HashMap<String, ClientEmployeeDto>();
			for (ClientEmployeeDto employee : emEmployees) {
				emEmployeeMap.put(employee.getSsn(), employee);
			}
			// Get a list of VenueInterfaceEmployees that need to be created.
			// newEmployeeList
			List<VenueInterfaceEmployeeDto> newEmployeeList = new ArrayList<VenueInterfaceEmployeeDto>();
			for (VenueInterfaceEmployeeDto employee : job.getVenueEmployeeList()) {
				if (emEmployeeMap.containsKey(employee.getSsn())) {
					continue;
				}
				// If the SSN cannot be found
				newEmployeeList.add(employee);
			}

			if (newEmployeeList != null && !newEmployeeList.isEmpty()) {
				venueInterfaceEmployeeUtilService.processNewEmployees(newEmployeeList, job);
			}
		}

	}
	
	@Transactional (propagation = Propagation.SUPPORTS)
	public List<TimeCardMessageDto> processVenueTimecards(VenueInterfaceJobDto job) throws Exception {
		logger.info("VenueInterfaceUtilServiceImpl ->  processVenueTimecards");		
		List<Map<String, String>> results = new ArrayList<>();
		List<TimeCardMessageDto> timecardMessageList = new ArrayList<TimeCardMessageDto>();

		List<Long> timecardIds = new ArrayList<Long>();
		List<VenueInterfaceTimecardDto> invalidTimecards = new ArrayList<VenueInterfaceTimecardDto>();
		if (job.getVenueTimecardList() == null || job.getVenueTimecardList().isEmpty())
			return timecardMessageList;

		List<String> sscns = new ArrayList<String>();
		for (VenueInterfaceTimecardDto employee : job.getVenueTimecardList()) {
			sscns.add(employee.getSsn());
		}
		
		//Get a list of existing EmEmployees
		logger.info("processVenueTimecards -> getClientEmployeeBySsn : "+job.getClientRow().getClientId()+" Batch Id : "+job.getVenueBatch().getBatchId());
		List<ClientEmployeeDto>  clientEmployees = venueInterfaceEmployeeDao.getClientEmployeeBySsn(job.getClientRow().getClientId(), sscns);
		
		// Client Employee Validation
		for (ClientEmployeeDto clientEmployee : clientEmployees) {
			for (VenueInterfaceTimecardDto timecards : job.getVenueTimecardList()) {
				if (timecards.getSsn().equals(clientEmployee.getSsn())) {
					timecards.setEorEmployeeId(clientEmployee.getEorEmployeeId());
					timecards.setIsCorpInd(clientEmployee.getIsCorpInd());
					timecards.setFirstName(clientEmployee.getFirstName());
					timecards.setLastName(clientEmployee.getLastName());
					timecards.setEmployeeId(clientEmployee.getClientEmployeeId());
				}
			}
		}
		int isExternalUser = 0;
		//Project Location	
		List<ProjectLocationComboDto> projectLocations = projectLocationDao.getProjectLocationComboList(job.getProjectRow().getProjectId(),isExternalUser);
		// Create a map for duplicate states using state+zip as the key
		Map<String, Map<String, ProjectLocationComboDto>> workLocations = new HashMap<String, Map<String, ProjectLocationComboDto>>();
		for (ProjectLocationComboDto row : projectLocations) {
			Map<String, ProjectLocationComboDto> stateZipMap = new HashMap<String, ProjectLocationComboDto>();
			if (!row.getLocationState().trim().isEmpty() && !row.getZip().isEmpty()) {
				if (workLocations.containsKey(row.getLocationState())) {
					workLocations.get(row.getLocationState()).put(row.getLocationState() + row.getZip(), row);
				} else {
					stateZipMap.put(row.getLocationState() + row.getZip(), row);
					workLocations.put(row.getLocationState(), stateZipMap);
				}
			}
		}

		ProjectLocationComboDto[] projectLocationComboDto = new ProjectLocationComboDto[1];
		for (VenueInterfaceTimecardDto timecard : job.getVenueTimecardList()) {
			Map<String, ProjectLocationComboDto> stateZipMap = workLocations.get(timecard.getWorkState());
			if (stateZipMap != null) {
				if (stateZipMap.size() == 1) {
					ProjectLocationComboDto  location = stateZipMap.values().toArray(projectLocationComboDto)[0];
					timecard.setLocationId(location.getLocationId());
					timecard.setProjectLocationId(location.getProjectLocationId());
				} else {
					// Check if there is state+zip specific location - otherwise use the first row
					ProjectLocationComboDto location = stateZipMap.get(timecard.getWorkState() + timecard.getWorkZip().trim());
					if (location == null) {
						location = stateZipMap.values().toArray(projectLocationComboDto)[0];
					} else {
						timecard.setLocationId(location.getLocationId());
						timecard.setProjectLocationId(location.getProjectLocationId());
					}
				}
			}
		}
		
		// Pay Type Validation
		List<String> payTypes = new ArrayList<String>();
		for (VenueInterfaceTimecardDto timecard : job.getVenueTimecardList()) { 
			payTypes.add(timecard.getEarningsCode());
		}

		List<PayTypeDto> payTypesList = venueInterfaceTimecardDao.getPayTypeListForPayTypes(payTypes);
		for (PayTypeDto payTypeDto : payTypesList) {
			for (VenueInterfaceTimecardDto timecards : job.getVenueTimecardList()) {
				if (timecards.getEarningsCode().equals(payTypeDto.getPayType())) {
					timecards.setPayType(payTypeDto);
				}
			}
		}
		
		invalidTimecards.clear();
		for (VenueInterfaceTimecardDto timecards : job.getVenueTimecardList()) {
			if (timecards.getPayType() == null) {
				invalidTimecards.add(timecards);
			}
		}
		if (invalidTimecards.size() > 0) {
			job.getVenueTimecardList().removeAll(invalidTimecards);
			for (VenueInterfaceTimecardDto timecards : invalidTimecards) {
				timecardIds.add(timecards.getInterfaceTimecardId());
			}
			this.updateTimecardStatus(timecardIds, VenueInterfaceStatusEnum.ERRORED, "VENUE TIMECARDS W/ INVALID EARNINGS_CODE / PAY_TYPE", job.getVenueBatch().getUpdateUser());
		}
		if (job.getVenueTimecardList().isEmpty()) {
			return timecardMessageList;
		}
		//fetch report group id
		Integer reportGroupId = null;
		try{
			reportGroupId=venueInterfaceTimecardDao.fetchReportGroupId(job.getProjectRow().getProjectId());
		}catch (Exception e) {
			logger.error("Error in fetchReportGroupId : "+e.getMessage());
		}
		boolean isOneDaySag=false;
		List<ContractUnionScheduleDto> contractUnionScheduleDtoList=contractUnionScheduleService.getContractUnionScheduleList(job.getVenueTimecardList().get(0).getContractUnionId());
		if(contractUnionScheduleDtoList!=null && !contractUnionScheduleDtoList.isEmpty()){
			Integer contractUionScheduleId=job.getVenueTimecardList().get(0).getContractUnionScheduleId();
			ContractUnionScheduleDto contractUnionScheduleDto=contractUnionScheduleDtoList.stream().filter(data -> data.getContractUnionScheduleId().compareTo(contractUionScheduleId)==0).findFirst().orElse(null);
			if(contractUnionScheduleDto!=null && contractUnionScheduleDto.getTimeCardType()!=null && contractUnionScheduleDto.getTimeCardType().equals("1DSAG")) {
				isOneDaySag=true;
			}
		}
				// Construct location from State
		String batchState = job.getVenueTimecardList().get(0).getWorkState();
		LocationDto batchLocation = venueInterfaceTimecardDao.getLocationByState(batchState);
		// Default Office is LA
		OfficeDto office = venueInterfaceTimecardDao.getOffceByAbrev("LA");
		BatchDto batchDto = new BatchDto();
		batchDto.setLocationId(batchLocation.getLocationId());
		batchDto.setOfficeId(office.getOfficeId());
		batchDto.setOfficeInvoiceId(office.getOfficeId());
		batchDto.setProjectId(job.getProjectRow().getProjectId());
		batchDto.setWorkStartDate(returnEarliestDate(job.getVenueTimecardList()));
		// Set some defaults
		if (isOneDaySag){
			batchDto.setBatchType("Extras");
		}else{
			batchDto.setBatchType("Crew");
		}
		batchDto.setBatchDescription("Venue Interface import # " + job.getVenueBatch().getInterfaceBatchId());
		batchDto.setBatchStatus("Open");
		batchDto.setIsAllowWalkingMeals(0);
		batchDto.setIsWaiveMp(0);
		batchDto.setIsIgnorePremiumOT(0);
		batchDto.setLiveChecksOnly(0);
		batchDto.setInvoiceId(null);
		batchDto.setUpdateUser(job.getVenueBatch().getUpdateUser());
		batchDto.setInvoiceId(null);
		batchDto.setUpdateUser(job.getVenueBatch().getUpdateUser());
		batchDto.setCreateDatetime(DateUtil.getFullDate());
		batchDto.setUpdateDatetime(DateUtil.getFullDate());
		batchDto.setSource("VENUE");
		batchDto.setReportGroupId(reportGroupId);
		batchDto = batchService.saveOrUpdateBatch(batchDto);
		job.getVenueBatch().setBatchId(batchDto.getBatchId());
		TrackingKeySetDto trakingKeysDto = venueInterfaceTimecardDao.getTrackingKeySetByProject(job.getProjectRow().getProjectId());
				
		Map<String, HourTimecardDto> map = new HashMap<String, HourTimecardDto>();
		List<HourTimecardGrossDto> hourTimecardGrossDto = null;
		HourTimecardGrossDto timecardGrossDto = null;
		String geoCode = null;
		
		
		for (VenueInterfaceTimecardDto venueInterfaceTimecardDto : job.getVenueTimecardList()) {
			geoCode = projectLocationDao.getSymmetryGeoCode(venueInterfaceTimecardDto.getWorkZip());
			timecardGrossDto = new HourTimecardGrossDto();
			String Ssn = venueInterfaceTimecardDto.getSsn();
			venueInterfaceTimecardDto.setGeoCode(geoCode);
			if (map.containsKey(Ssn)) {
				timecardGrossDto = getHourcardGrossLines(venueInterfaceTimecardDto, trakingKeysDto);
				if (timecardGrossDto.getLocationCode() != null && timecardGrossDto.getLocationCode().equals(HOMESTATE)) {
					map.get(Ssn).setIsHomeState(1);
				}
				map.get(Ssn).getHourTimecardGrossList().add(timecardGrossDto);
			} else {
				hourTimecardGrossDto = new ArrayList<HourTimecardGrossDto>();
				timecardGrossDto = getHourcardGrossLines(venueInterfaceTimecardDto, trakingKeysDto);
				
				hourTimecardGrossDto.add(timecardGrossDto);
				
				// Create hour card header
				HourTimecardDto hourTimecardDto = new HourTimecardDto();
				BeanUtilsBean.getInstance().getConvertUtils().register(false, false, 0);
				BeanUtils.copyProperties(hourTimecardDto, timecardGrossDto);
				
				hourTimecardDto.setHourTimecardGrossList(hourTimecardGrossDto);
				
				hourTimecardDto.setProjectId(job.getProjectRow().getProjectId());
				hourTimecardDto.setClientId(job.getClientRow().getClientId());
				hourTimecardDto.setBatchId(batchDto.getBatchId());
				hourTimecardDto.setBatchType(batchDto.getBatchType());
				hourTimecardDto.setUpdateUser(timecardGrossDto.getUserId());
				hourTimecardDto.setClientEmployeeId(venueInterfaceTimecardDto.getEmployeeId());
				hourTimecardDto.setStartOfWeek(timecardGrossDto.getWorkStartDate());
				hourTimecardDto.setWorkStartWeek(timecardGrossDto.getWorkStartDate());
				hourTimecardDto.setGuaranteeDays(0);
				hourTimecardDto.setGuaranteeHours(BigDecimal.ZERO);
				hourTimecardDto.setOccupationCode(venueInterfaceTimecardDto.getOccupationCode());
				
				if (timecardGrossDto.getLocationCode().equals(HOMESTATE)) {
					hourTimecardDto.setIsHomeState(1);
				}
				map.put(Ssn, hourTimecardDto);
			}
		}
		
		for (String existingssn : map.keySet()) {
			
			HourTimecardDto hourTimecardDto = map.get(existingssn);
			HomeStateDto homeStateDto = new HomeStateDto();
			
			if (hourTimecardDto.getIsHomeState()!=null && hourTimecardDto.getIsHomeState() == 1) {
				HomeStateDto homeState = new HomeStateDto();
				homeState.setBatchId(hourTimecardDto.getBatchId());
				homeState.setProjectId(hourTimecardDto.getProjectId());
				homeState.setEorEmployeeId(hourTimecardDto.getEorEmployeeId());
				homeState.setTimecardHeaderId(hourTimecardDto.getTimecardHeaderId());
				homeState.setUpdateUser(hourTimecardDto.getUpdateUser());
				homeState.setProcessType("HRC");
				
				homeStateDto = hourTimecardService.validateHomeState(homeState);
				
				if (homeStateDto != null && homeStateDto.getIsError() == 0) {
					hourTimecardDto.setHomeStateLocationId(homeStateDto.getLocationId());
					hourTimecardDto.setHomeStateProjectLocationId(homeStateDto.getProjectLocationId());
					hourTimecardDto.setHomeStateWorkLocation(homeStateDto.getState());
				} else if (homeStateDto != null && homeStateDto.getIsError() == 1) {
					hourTimecardDto.setIsHomeState(1);
				}
			}
			CrewTimeCardHtgDetails crewTimeCardHtgDetails = new CrewTimeCardHtgDetails();
			if(isOneDaySag){
					OneDaySagHeaderDto oneDaySagHeaderDto = new OneDaySagHeaderDto();
					oneDaySagHeaderDto.setTimecardTypeId(hourTimecardDto.getTimecardTypeId());
					oneDaySagHeaderDto.setUpdateCount(hourTimecardDto.getUpdateCount() == null ? 0 : hourTimecardDto.getUpdateCount() + 1);
					oneDaySagHeaderDto.setTimecardDayId((long) crewTimeCardHtgDetails.getTimecardTypeId());
					oneDaySagHeaderDto.setUnionLocalId(hourTimecardDto.getUnionLocalId());
					oneDaySagHeaderDto.setTimecardType(crewTimeCardHtgDetails.getTimecardType());
					oneDaySagHeaderDto.setEorEmployeeId(hourTimecardDto.getEorEmployeeId());
					oneDaySagHeaderDto.setVoucherNumber(hourTimecardDto.getVoucherNumber());
					oneDaySagHeaderDto.setUnionId(hourTimecardDto.getUnionId());
					oneDaySagHeaderDto.setOccupationCode(hourTimecardDto.getOccupationCode());
					oneDaySagHeaderDto.setNegotiationRate(hourTimecardDto.getPayRate());
					oneDaySagHeaderDto.setGuaranteeHours(hourTimecardDto.getGuaranteeHours());
					oneDaySagHeaderDto.setTaxFrequency(hourTimecardDto.getPayFrequency());
					oneDaySagHeaderDto.setMeal1Start(null);
					oneDaySagHeaderDto.setMeal1Finish(null);
					oneDaySagHeaderDto.setMeal1Grace(hourTimecardDto.getMp1Units());
					oneDaySagHeaderDto.setMeal2Start(null);
					oneDaySagHeaderDto.setMeal2Finish(null);
					oneDaySagHeaderDto.setMeal2Wrap(hourTimecardDto.getMp2Units());
					oneDaySagHeaderDto.setTravelFinishBeforeWork(null);
					oneDaySagHeaderDto.setTravelStartBeforeWork(null);
					oneDaySagHeaderDto.setTravelStartAfterWork(null);
					oneDaySagHeaderDto.setTravelFinishAfterWork(null);
					oneDaySagHeaderDto.setStartOfWeek(hourTimecardDto.getStartOfWeek());
					oneDaySagHeaderDto.setIsHoliday(0);
					oneDaySagHeaderDto.setIsNdb(0);
					oneDaySagHeaderDto.setIsWaiveMp(0);
					oneDaySagHeaderDto.setNdbStart(null);
					oneDaySagHeaderDto.setNdbEnd(null);
					oneDaySagHeaderDto.setWorkStartingTime(null);
					oneDaySagHeaderDto.setWorkEndTime(null);
					oneDaySagHeaderDto.setWardrobe(null);
					oneDaySagHeaderDto.setMiles(null);
					oneDaySagHeaderDto.setIsAuto(0);
					oneDaySagHeaderDto.setIsWaiveMp(0);
					oneDaySagHeaderDto.setAuto(null);
					oneDaySagHeaderDto.setIsWet(0);
					oneDaySagHeaderDto.setIsDust(0);
					oneDaySagHeaderDto.setIsSmoke(0);
					oneDaySagHeaderDto.setIsSnow(0);
					oneDaySagHeaderDto.setIsWig(0);
					oneDaySagHeaderDto.setIsMakeUp(0);
					oneDaySagHeaderDto.setBump(null);
					oneDaySagHeaderDto.setAllowance(null);
					oneDaySagHeaderDto.setProps(null);
					oneDaySagHeaderDto.setWorkStatusDescription(null);
					oneDaySagHeaderDto.setIsPhotoDouble(0);
					oneDaySagHeaderDto.setAdjustment(null);
					oneDaySagHeaderDto.setForeignUse(null);
					oneDaySagHeaderDto.setAdditionalSpot(null);
					oneDaySagHeaderDto.setIntegrationFee(null);
					oneDaySagHeaderDto.setNotes(null);
					oneDaySagHeaderDto.setIsFlagged(0);
					oneDaySagHeaderDto.setEstimatedGross(null);
					oneDaySagHeaderDto.setSsn(hourTimecardDto.getSsn());
					oneDaySagHeaderDto.setFirstName(hourTimecardDto.getFirstName());
					oneDaySagHeaderDto.setLastName(hourTimecardDto.getLastName());
					oneDaySagHeaderDto.setProjectName(job.getProjectRow().getProjectName());
					oneDaySagHeaderDto.setBasicWageRate(hourTimecardDto.getPayRate());
					oneDaySagHeaderDto.setRoundedGross(hourTimecardDto.getRoundedGross());
					oneDaySagHeaderDto.setClientId(hourTimecardDto.getClientId());
					oneDaySagHeaderDto.setClientType(null);
					oneDaySagHeaderDto.setProjectId(hourTimecardDto.getProjectId());
					oneDaySagHeaderDto.setBatchId(hourTimecardDto.getBatchId());
					oneDaySagHeaderDto.setBatchStatus("Open");
					oneDaySagHeaderDto.setBatchType("Extras");
					oneDaySagHeaderDto.setProjectLocationId(hourTimecardDto.getProjectLocationId());
					oneDaySagHeaderDto.setLocationId(hourTimecardDto.getLocationId());
					oneDaySagHeaderDto.setWorkLocation(hourTimecardDto.getHomeStateWorkLocation());
					oneDaySagHeaderDto.setWorkState(hourTimecardDto.getHomeStateWorkLocation());
					oneDaySagHeaderDto.setPrevTimecardType(null);
					oneDaySagHeaderDto.setPrevTimecardTypeId(null);
					oneDaySagHeaderDto.setWorkStatus(null);
					oneDaySagHeaderDto.setRateUnit(null);
					oneDaySagHeaderDto.setIsSickTimeAccrual(0);
					oneDaySagHeaderDto.setIsClientUser(0);
					oneDaySagHeaderDto.setProjectEmployeeId(hourTimecardDto.getProjectEmployeeId());
					oneDaySagHeaderDto.setContractType(job.getProjectRow().getContractType());
					oneDaySagHeaderDto.setOccupationCode(hourTimecardDto.getOccupationCode());
					oneDaySagHeaderDto.setNegotiationRate(hourTimecardDto.getPayRate());
					oneDaySagHeaderDto.setRateUnit("D");
					oneDaySagHeaderDto.setGuaranteeHours(hourTimecardDto.getGuaranteeHours());
				    oneDaySagHeaderDto.setTimecardDayId(1l);
					oneDaySagHeaderDto.setSource(SourceUtil.getSourceByValue(8));
					oneDaySagHeaderDto=oneDaySagTimecardService.saveOrUpdateOneDaySagTimecard(oneDaySagHeaderDto, new HashMap<>());
				// Updating Employee Gross Value Rounding Gross
				boolean isFringeError = false;
				if(oneDaySagHeaderDto.getTimecardHeaderId() != null) {
					crewTimecardDao.updateEmployeeGrossWithRoundingValue(oneDaySagHeaderDto.getTimecardHeaderId());
				}
				timecardIoService.updatePayCodes(oneDaySagHeaderDto.getTimecardHeaderId(), oneDaySagHeaderDto.getBatchId());

				//Calculating Non-Discretionary Gross
			//	crewTimecardService.calculateNonDiscretionaryGross(oneDaySagHeaderDto.getTimecardHeaderId(),oneDaySagHeaderDto.getUpdateUser());
				// update sick time hours for previous tc, if 1 pay unit on same date
				/*timecardIoService.updateSickTimeHours(oneDaySagHeaderDto.getTimecardHeaderId());*/
				Integer result = -1;
				if (oneDaySagHeaderDto.getTimecardHeaderId() != null && oneDaySagHeaderDto.getTimecardHeaderId() > 0) {
					// Calculate Fringes
					if (oneDaySagHeaderDto.getBatchType() == "ACCR-PAYOUT") {
						result = fringeService.calculateTimeCardFringes(oneDaySagHeaderDto.getTimecardHeaderId(), oneDaySagHeaderDto.getUpdateUser(), true, false, new HashMap<>(), BigDecimal.ZERO, BigDecimal.ZERO);
						if (result < 0) {
							isFringeError = true;
						}
					} else {
						// Total 401K deduction amount
						BigDecimal totalDeductionAmount = BigDecimal.ZERO;
						BigDecimal calcRate = BigDecimal.ZERO;
						List<BigDecimal> total401KValues = new ArrayList<BigDecimal>();
						total401KValues = crewTimecardService.getTotal401kDeductionAmount(oneDaySagHeaderDto.getTimecardHeaderId(), oneDaySagHeaderDto.getEorEmployeeId());
						if (total401KValues != null && total401KValues.size() == 2) {
							totalDeductionAmount = total401KValues.get(0);
							calcRate = total401KValues.get(1);
						}
						result = fringeService.calculateTimeCardFringes(oneDaySagHeaderDto.getTimecardHeaderId(), oneDaySagHeaderDto.getUpdateUser()==null?0:oneDaySagHeaderDto.getUpdateUser(), true, true, new HashMap<>(), totalDeductionAmount, calcRate);
						if (result < 0) {
							isFringeError = true;
						}
					}

					if (result >= 0) {
						timecardIoService.updatePayCodes(oneDaySagHeaderDto.getTimecardHeaderId(), oneDaySagHeaderDto.getBatchId());
					}

					// Calculate Deductions
					BeanUtils.copyProperties(hourTimecardDto, oneDaySagHeaderDto);
					hourTimecardDto.setTotalGross(oneDaySagHeaderDto.getTotalEmployeeGross());
					htgDeductionService.calculateHtgDeductions(hourTimecardDto,new HashMap<>());
					if (isFringeError) {
						oneDaySagHeaderDto.setFringeStatus("fringeError");
					}
				}
			}else{
				logger.info("Entering into saveOrUpdateHourTimecard : "+hourTimecardDto.getClientId()+" Batch Id : "+hourTimecardDto.getBatchId());
				hourTimecardDto.setSource(SourceUtil.getSourceByValue(8));
				hourTimecardDto = hourTimecardService.saveOrUpdateHourTimecard(hourTimecardDto,null);
				if (homeStateDto != null && homeStateDto.getIsError() == 1) {
					TimeCardMessageDto timecardMessage = new TimeCardMessageDto();
					timecardMessage.setBatchId(hourTimecardDto.getBatchId());
					timecardMessage.setComputeMessage(homeStateDto.getErrorMessage());
					timecardMessage.setTimecardHeaderId(hourTimecardDto.getTimecardHeaderId());
					timecardMessage.setSeverity("E");
					timecardMessage.setUpdateUser(hourTimecardDto.getUpdateUser());
					timecardMessage.setDeleted(0);
					timecardMessage.setCreatedOn(DateUtil.getFullDate());
					timecardMessageList.add(timecardMessage);
				}
				// Caclulate fringes
				Integer result = -1;
				if (hourTimecardDto.getBatchType() == "ACCR-PAYOUT") {
					result = fringeService.calculateTimeCardFringes(hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getUpdateUser(), true, false,null, BigDecimal.ZERO, BigDecimal.ZERO);
					if (result < 0) {
						hourTimecardDto.setFringeStatus("fringeError");
					}
				} else {
					result = fringeService.calculateTimeCardFringes(hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getUpdateUser(), true, true,null, BigDecimal.ZERO, BigDecimal.ZERO);
					if (result < 0) {
						hourTimecardDto.setFringeStatus("fringeError");
					}
				}

				if (result >= 0) {
					timecardIoService.updatePayCodes(hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getBatchId());
				}

				// Calculating Deductions
				//this.htgDeductionService.calculateHtgDeductions(hourTimecardDto);

				results = venueInterfaceTimecardDao.getVenueInterfaceTimecardTaxOverrideDataByBatch(job.getVenueBatch().getInterfaceBatchId());

				if(results!=null && !results.isEmpty()) {
					this.saveOrUpdateTaxOverrideAmount(results, hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getSsn());
				}
			}


		}
		return timecardMessageList;
	}
		
	private HourTimecardGrossDto getHourcardGrossLines(VenueInterfaceTimecardDto venueInterfaceTimecardDto, TrackingKeySetDto trakingKeysDto) {
		Pattern pattern = Pattern.compile("WORK-DIV|WORK-DEPT|JOB-GL|PROJ-GL|COSTCODE|AICP#"); // Requires all uppercase values!
		HourTimecardGrossDto timecardGrossDto = new HourTimecardGrossDto();
		PayTypeDto payType = venueInterfaceTimecardDto.getPayType();

		timecardGrossDto.setActualWorkHours(BigDecimal.ZERO);
		timecardGrossDto.setScale(venueInterfaceTimecardDto.getScaleRate());
		timecardGrossDto.setPayRate(venueInterfaceTimecardDto.getPaidRate());
		timecardGrossDto.setContractId(venueInterfaceTimecardDto.getContractId());
		timecardGrossDto.setUnionId(venueInterfaceTimecardDto.getContractUnionId().toString());
		timecardGrossDto.setContractId(venueInterfaceTimecardDto.getContractId());
		timecardGrossDto.setUnionLocalId(venueInterfaceTimecardDto.getUnionLocalId());
		timecardGrossDto.setUnionId(venueInterfaceTimecardDto.getContractUnionId().toString());
		timecardGrossDto.setContractUnionId(venueInterfaceTimecardDto.getContractUnionId());
		timecardGrossDto.setContractUnionScheduleOccupationId(venueInterfaceTimecardDto.getContractUnionScheduleOccupationId());
		timecardGrossDto.setContractUnionScheduleId(venueInterfaceTimecardDto.getContractUnionScheduleId());
		timecardGrossDto.setClientProductionJobNumberId(venueInterfaceTimecardDto.getClientProdJobNumberId());
		timecardGrossDto.setPayType(venueInterfaceTimecardDto.getEarningsCode());
		timecardGrossDto.setWorkState(venueInterfaceTimecardDto.getWorkState());
		timecardGrossDto.setWorkStartDate(venueInterfaceTimecardDto.getWorkStartDate());
		timecardGrossDto.setWorkEndDate(venueInterfaceTimecardDto.getWorkEndDate());
		timecardGrossDto.setDeleted(0);
		timecardGrossDto.setEorEmployeeId(venueInterfaceTimecardDto.getEorEmployeeId());
		timecardGrossDto.setSsn(venueInterfaceTimecardDto.getSsn());
		timecardGrossDto.setFirstName(venueInterfaceTimecardDto.getFirstName());
		timecardGrossDto.setLastName(venueInterfaceTimecardDto.getLastName());
		timecardGrossDto.setIsHideRate(0);
		timecardGrossDto.setIsMultiple(0);
		timecardGrossDto.setSickTimeHours(BigDecimal.ZERO);
		timecardGrossDto.setIsOverrideSickTimeHours(0);
		timecardGrossDto.setSortOrder(0);
		timecardGrossDto.setPayTypeId(payType.getPayTypeId());
		timecardGrossDto.setPayTypeCode(payType.getPayType());
		timecardGrossDto.setPayTypeDescription(payType.getDescription());
		timecardGrossDto.setIsUsage(payType.getIsUsage());
		timecardGrossDto.setIsVacation(payType.getIsVacation());
		timecardGrossDto.setIsHoliday(payType.getIsHoliday());
		timecardGrossDto.setIsTaxable(payType.getIsTaxable());
		timecardGrossDto.setIsMisc(payType.getIsMisc());
		timecardGrossDto.setIsFringeable(payType.getIsFringeable());
		timecardGrossDto.setIsCommissionable(payType.getIsCommissionable());
		timecardGrossDto.setIsFeesable(payType.getIsFeesable());
		timecardGrossDto.setIsDeductionCalculated(venueInterfaceTimecardDto.getIsDeduction());
		timecardGrossDto.setIsExpense(payType.getIsExpense());
		timecardGrossDto.setLocationId(venueInterfaceTimecardDto.getLocationId());
		timecardGrossDto.setStartOfWeek(venueInterfaceTimecardDto.getWeekStartDate());
		timecardGrossDto.setGeoCode(venueInterfaceTimecardDto.getGeoCode());
		timecardGrossDto.setProjectLocationId(venueInterfaceTimecardDto.getProjectLocationId());
		timecardGrossDto.setUserId(venueInterfaceTimecardDto.getUpdateUser());
		timecardGrossDto.setLocationCode(venueInterfaceTimecardDto.getLocationCode());
		BigDecimal payAmount = venueInterfaceTimecardDto.getScaleRate().multiply(venueInterfaceTimecardDto.getPaidRate().multiply(venueInterfaceTimecardDto.getWorkUnits()));
		timecardGrossDto.setPayAmount(payAmount.setScale(2, RoundingMode.HALF_UP));
			
		if (venueInterfaceTimecardDto.getIsCorpInd() != null && venueInterfaceTimecardDto.getIsCorpInd() == 1) {
			timecardGrossDto.setRevMask(payType.getRevMaskCorp());
			timecardGrossDto.setExpMask(payType.getExpMaskCorp());
		} else {
			timecardGrossDto.setRevMask(payType.getRevMask());
			timecardGrossDto.setExpMask(payType.getExpMask());
		}
		
		if (payType.getIsFringeable() != null && payType.getIsFringeable() == 1) {
			timecardGrossDto.setPensionHours(venueInterfaceTimecardDto.getWorkUnits());
		}
		else {
			timecardGrossDto.setPensionHours(BigDecimal.ZERO);
		}
		
			
		timecardGrossDto.setPayUnits(venueInterfaceTimecardDto.getWorkUnits());
		
		String tkName = trakingKeysDto.getTk1Name();
		if (StringUtils.isNotBlank(tkName) && pattern.matcher(tkName).matches()) {
			if (tkName.matches("WORK-DIV")) {
				timecardGrossDto.setTk1Value(venueInterfaceTimecardDto.getWorkDivision());
			} else if (tkName.matches("WORK-DEPT")) {
				timecardGrossDto.setTk1Value(venueInterfaceTimecardDto.getWorkDepartment());
			} else if (tkName.matches("JOB-GL")) {
				timecardGrossDto.setTk1Value(venueInterfaceTimecardDto.getJobGl());
			} else if (tkName.matches("PROJ-GL")) {
				timecardGrossDto.setTk1Value(venueInterfaceTimecardDto.getProjectGl());
			} else if (tkName.matches("COSTCODE")) {
				timecardGrossDto.setTk1Value(venueInterfaceTimecardDto.getCostCode());
			} else if (tkName.matches("AICP#")) {
				timecardGrossDto.setTk1Value(venueInterfaceTimecardDto.getCostCode());
			}
		} else if (StringUtils.isNotBlank(tkName) && venueInterfaceTimecardDto.getCostCode() != null) {
			timecardGrossDto.setTk1Value(venueInterfaceTimecardDto.getCostCode());
		}
			
		tkName = trakingKeysDto.getTk2Name();
		if (StringUtils.isNotBlank(tkName) && pattern.matcher(tkName).matches()) {
			if (tkName.matches("WORK-DIV")) {
				timecardGrossDto.setTk2Value(venueInterfaceTimecardDto.getWorkDivision());
			} else if (tkName.matches("WORK-DEPT")) {
				timecardGrossDto.setTk2Value(venueInterfaceTimecardDto.getWorkDepartment());
			} else if (tkName.matches("JOB-GL")) {
				timecardGrossDto.setTk2Value(venueInterfaceTimecardDto.getJobGl());
			} else if (tkName.matches("PROJ-GL")) {
				timecardGrossDto.setTk2Value(venueInterfaceTimecardDto.getProjectGl());
			} else if (tkName.matches("COSTCODE")) {
				timecardGrossDto.setTk2Value(venueInterfaceTimecardDto.getCostCode());
			} else if (tkName.matches("AICP#")) {
				timecardGrossDto.setTk2Value(venueInterfaceTimecardDto.getCostCode());
			}
		} else if (StringUtils.isNotBlank(tkName) && venueInterfaceTimecardDto.getCostCode() != null) {
			timecardGrossDto.setTk2Value(venueInterfaceTimecardDto.getCostCode());
		}
		
		tkName = trakingKeysDto.getTk3Name();
		if (StringUtils.isNotBlank(tkName) && pattern.matcher(tkName).matches()) {
			if (tkName.matches("WORK-DIV")) {
				timecardGrossDto.setTk3Value(venueInterfaceTimecardDto.getWorkDivision());
			} else if (tkName.matches("WORK-DEPT")) {
				timecardGrossDto.setTk3Value(venueInterfaceTimecardDto.getWorkDepartment());
			} else if (tkName.matches("JOB-GL")) {
				timecardGrossDto.setTk3Value(venueInterfaceTimecardDto.getJobGl());
			} else if (tkName.matches("PROJ-GL")) {
				timecardGrossDto.setTk3Value(venueInterfaceTimecardDto.getProjectGl());
			} else if (tkName.matches("COSTCODE")) {
				timecardGrossDto.setTk3Value(venueInterfaceTimecardDto.getCostCode());
			} else if (tkName.matches("AICP#")) {
				timecardGrossDto.setTk3Value(venueInterfaceTimecardDto.getCostCode());
			}
		} else if (StringUtils.isNotBlank(tkName) && venueInterfaceTimecardDto.getCostCode() != null) {
			timecardGrossDto.setTk3Value(venueInterfaceTimecardDto.getCostCode());
		}
		
		tkName = trakingKeysDto.getTk4Name();
		if (StringUtils.isNotBlank(tkName) && pattern.matcher(tkName).matches()) {
			if (tkName.matches("WORK-DIV")) {
				timecardGrossDto.setTk4Value(venueInterfaceTimecardDto.getWorkDivision());
			} else if (tkName.matches("WORK-DEPT")) {
				timecardGrossDto.setTk4Value(venueInterfaceTimecardDto.getWorkDepartment());
			} else if (tkName.matches("JOB-GL")) {
				timecardGrossDto.setTk4Value(venueInterfaceTimecardDto.getJobGl());
			} else if (tkName.matches("PROJ-GL")) {
				timecardGrossDto.setTk4Value(venueInterfaceTimecardDto.getProjectGl());
			} else if (tkName.matches("COSTCODE")) {
				timecardGrossDto.setTk4Value(venueInterfaceTimecardDto.getCostCode());
			} else if (tkName.matches("AICP#")) {
				timecardGrossDto.setTk4Value(venueInterfaceTimecardDto.getCostCode());
			}
		} else if (StringUtils.isNotBlank(tkName) && venueInterfaceTimecardDto.getCostCode() != null) {
			timecardGrossDto.setTk4Value(venueInterfaceTimecardDto.getCostCode());
		}
		
		tkName = trakingKeysDto.getTk5Name();
		if (StringUtils.isNotBlank(tkName) && pattern.matcher(tkName).matches()) {
			if (tkName.matches("WORK-DIV")) {
				timecardGrossDto.setTk5Value(venueInterfaceTimecardDto.getWorkDivision());
			} else if (tkName.matches("WORK-DEPT")) {
				timecardGrossDto.setTk5Value(venueInterfaceTimecardDto.getWorkDepartment());
			} else if (tkName.matches("JOB-GL")) {
				timecardGrossDto.setTk5Value(venueInterfaceTimecardDto.getJobGl());
			} else if (tkName.matches("PROJ-GL")) {
				timecardGrossDto.setTk5Value(venueInterfaceTimecardDto.getProjectGl());
			} else if (tkName.matches("COSTCODE")) {
				timecardGrossDto.setTk5Value(venueInterfaceTimecardDto.getCostCode());
			} else if (tkName.matches("AICP#")) {
				timecardGrossDto.setTk5Value(venueInterfaceTimecardDto.getCostCode());
			}
		} else if (StringUtils.isNotBlank(tkName) && venueInterfaceTimecardDto.getCostCode() != null) {
			timecardGrossDto.setTk5Value(venueInterfaceTimecardDto.getCostCode());
		}
		
		tkName = trakingKeysDto.getTk6Name();
		if (StringUtils.isNotBlank(tkName) && pattern.matcher(tkName).matches()) {
			if (tkName.matches("WORK-DIV")) {
				timecardGrossDto.setTk6Value(venueInterfaceTimecardDto.getWorkDivision());
			} else if (tkName.matches("WORK-DEPT")) {
				timecardGrossDto.setTk6Value(venueInterfaceTimecardDto.getWorkDepartment());
			} else if (tkName.matches("JOB-GL")) {
				timecardGrossDto.setTk6Value(venueInterfaceTimecardDto.getJobGl());
			} else if (tkName.matches("PROJ-GL")) {
				timecardGrossDto.setTk6Value(venueInterfaceTimecardDto.getProjectGl());
			} else if (tkName.matches("COSTCODE")) {
				timecardGrossDto.setTk6Value(venueInterfaceTimecardDto.getCostCode());
			} else if (tkName.matches("AICP#")) {
				timecardGrossDto.setTk6Value(venueInterfaceTimecardDto.getCostCode());
			}
		} else if (StringUtils.isNotBlank(tkName) && venueInterfaceTimecardDto.getCostCode() != null) {
			timecardGrossDto.setTk6Value(venueInterfaceTimecardDto.getCostCode());
		}
		
		tkName = trakingKeysDto.getTk7Name();
		if (StringUtils.isNotBlank(tkName) && pattern.matcher(tkName).matches()) {
			if (tkName.matches("WORK-DIV")) {
				timecardGrossDto.setTk7Value(venueInterfaceTimecardDto.getWorkDivision());
			} else if (tkName.matches("WORK-DEPT")) {
				timecardGrossDto.setTk7Value(venueInterfaceTimecardDto.getWorkDepartment());
			} else if (tkName.matches("JOB-GL")) {
				timecardGrossDto.setTk7Value(venueInterfaceTimecardDto.getJobGl());
			} else if (tkName.matches("PROJ-GL")) {
				timecardGrossDto.setTk7Value(venueInterfaceTimecardDto.getProjectGl());
			} else if (tkName.matches("COSTCODE")) {
				timecardGrossDto.setTk7Value(venueInterfaceTimecardDto.getCostCode());
			} else if (tkName.matches("AICP#")) {
				timecardGrossDto.setTk7Value(venueInterfaceTimecardDto.getCostCode());
			}
		} else if (StringUtils.isNotBlank(tkName) && venueInterfaceTimecardDto.getCostCode() != null) {
			timecardGrossDto.setTk7Value(venueInterfaceTimecardDto.getCostCode());
		}
		
		tkName = trakingKeysDto.getTk8Name();
		if (StringUtils.isNotBlank(tkName) && pattern.matcher(tkName).matches()) {
			if (tkName.matches("WORK-DIV")) {
				timecardGrossDto.setTk8Value(venueInterfaceTimecardDto.getWorkDivision());
			} else if (tkName.matches("WORK-DEPT")) {
				timecardGrossDto.setTk8Value(venueInterfaceTimecardDto.getWorkDepartment());
			} else if (tkName.matches("JOB-GL")) {
				timecardGrossDto.setTk8Value(venueInterfaceTimecardDto.getJobGl());
			} else if (tkName.matches("PROJ-GL")) {
				timecardGrossDto.setTk8Value(venueInterfaceTimecardDto.getProjectGl());
			} else if (tkName.matches("COSTCODE")) {
				timecardGrossDto.setTk8Value(venueInterfaceTimecardDto.getCostCode());
			} else if (tkName.matches("AICP#")) {
				timecardGrossDto.setTk8Value(venueInterfaceTimecardDto.getCostCode());
			}
		} else if (StringUtils.isNotBlank(tkName) && venueInterfaceTimecardDto.getCostCode() != null) {
			timecardGrossDto.setTk8Value(venueInterfaceTimecardDto.getCostCode());
		}
		
		tkName = trakingKeysDto.getTk9Name();
		if (StringUtils.isNotBlank(tkName) && pattern.matcher(tkName).matches()) {
			if (tkName.matches("WORK-DIV")) {
				timecardGrossDto.setTk9Value(venueInterfaceTimecardDto.getWorkDivision());
			} else if (tkName.matches("WORK-DEPT")) {
				timecardGrossDto.setTk9Value(venueInterfaceTimecardDto.getWorkDepartment());
			} else if (tkName.matches("JOB-GL")) {
				timecardGrossDto.setTk9Value(venueInterfaceTimecardDto.getJobGl());
			} else if (tkName.matches("PROJ-GL")) {
				timecardGrossDto.setTk9Value(venueInterfaceTimecardDto.getProjectGl());
			} else if (tkName.matches("COSTCODE")) {
				timecardGrossDto.setTk9Value(venueInterfaceTimecardDto.getCostCode());
			} else if (tkName.matches("AICP#")) {
				timecardGrossDto.setTk9Value(venueInterfaceTimecardDto.getCostCode());
			}
		} else if (StringUtils.isNotBlank(tkName) && venueInterfaceTimecardDto.getCostCode() != null) {
			timecardGrossDto.setTk9Value(venueInterfaceTimecardDto.getCostCode());
		}
		
		tkName = trakingKeysDto.getTk10Name();
		if (StringUtils.isNotBlank(tkName) && pattern.matcher(tkName).matches()) {
			if (tkName.matches("WORK-DIV")) {
				timecardGrossDto.setTk10Value(venueInterfaceTimecardDto.getWorkDivision());
			} else if (tkName.matches("WORK-DEPT")) {
				timecardGrossDto.setTk10Value(venueInterfaceTimecardDto.getWorkDepartment());
			} else if (tkName.matches("JOB-GL")) {
				timecardGrossDto.setTk10Value(venueInterfaceTimecardDto.getJobGl());
			} else if (tkName.matches("PROJ-GL")) {
				timecardGrossDto.setTk10Value(venueInterfaceTimecardDto.getProjectGl());
			} else if (tkName.matches("COSTCODE")) {
				timecardGrossDto.setTk10Value(venueInterfaceTimecardDto.getCostCode());
			} else if (tkName.matches("AICP#")) {
				timecardGrossDto.setTk10Value(venueInterfaceTimecardDto.getCostCode());
			}
		} else if (StringUtils.isNotBlank(tkName) && venueInterfaceTimecardDto.getCostCode() != null) {
			timecardGrossDto.setTk10Value(venueInterfaceTimecardDto.getCostCode());
		}
		
		return timecardGrossDto;
	}

	private static String returnEarliestDate(List<VenueInterfaceTimecardDto> timecards) {
		String earliestDate = null;
		for (VenueInterfaceTimecardDto timecard : timecards) {
			if (earliestDate == null) {
				earliestDate = timecard.getWorkStartDate();
				continue;
			}
			int comp = earliestDate.compareTo(timecard.getWorkStartDate());
			if (comp == 1) {
				earliestDate = timecard.getWorkStartDate();
			}
		}
		return earliestDate;
	}

	@Override
	public void saveOrUpdateTaxOverrideAmount (List<Map<String, String>> results, Long timecardHeaderId, String ssn) throws Exception{
		TaxOverride taxOverride  = new TaxOverride();
		for (Map<String, String> resultMap : results) {
			if (resultMap.get("ssn").equalsIgnoreCase(ssn)) {
				taxOverride.setTaxTypeId(Integer.parseInt(resultMap.get("taxTypeId")));
				taxOverride.setTimecardHeaderId(timecardHeaderId);
				taxOverride.setTaxOverrideAmount(new BigDecimal(resultMap.get("taxOverrideAmount")));
				taxOverride.setUpdateUser(Integer.parseInt(resultMap.get("updatedBy")));
				taxOverride.setIsDeleted(0);
				hourTimecardDao.saveOrUpdateTaxOverrideAmount(taxOverride);
			}
		}
	}

	@Override
	public void updateTimecardStatus (List<Long> timecardIds, VenueInterfaceStatusEnum status, String message, Integer updateUser) throws Exception{
		venueInterfaceTimecardDao.updateTimecardStatus(timecardIds, VenueInterfaceStatusEnum.ERRORED, message, updateUser);
	}
}
