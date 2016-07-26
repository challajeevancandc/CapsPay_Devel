package com.capspay.service.venueInterface.impl;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.apache.commons.beanutils.BeanUtils;
import org.apache.commons.beanutils.BeanUtilsBean;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.projects.BatchDao;
import com.capspay.dao.venueInterface.VenueInterfaceBatchDao;
import com.capspay.dao.venueInterface.VenueInterfaceEmployeeDao;
import com.capspay.dao.venueInterface.VenueInterfaceTimecardDao;
import com.capspay.dto.client.ClientEmployeeDto;
import com.capspay.dto.projects.BatchDto;
import com.capspay.dto.setup.OfficeDto;
import com.capspay.dto.system.LocationDto;
import com.capspay.dto.timecard.HourTimecardDto;
import com.capspay.dto.timecard.HourTimecardGrossDto;
import com.capspay.dto.timecard.PayTypeDto;
import com.capspay.dto.venueInterface.VenueInterfaceBatchDto;
import com.capspay.dto.venueInterface.VenueInterfaceEmployeeDto;
import com.capspay.dto.venueInterface.VenueInterfaceJobDto;
import com.capspay.dto.venueInterface.VenueInterfaceTimecardDto;
import com.capspay.model.projects.Batch;
import com.capspay.service.timecard.FringeService;
import com.capspay.service.timecard.HourTimecardService;
import com.capspay.service.timecard.HtgDeductionService;
import com.capspay.service.venueInterface.VenueInterfaceEmployeeUtilService;
import com.capspay.service.venueInterface.VenueInterfaceUtilService;
import com.capspay.utils.VenueInterfaceStatusEnum;

@Service(value = "VenueInterfaceUtilService")
@Transactional
public class VenueInterfaceUtilServiceImpl implements VenueInterfaceUtilService {

	@Autowired
	VenueInterfaceEmployeeDao venueInterfaceEmployeeDao;
	
	@Autowired
	VenueInterfaceBatchDao venueInterfaceBatchDao;
	
	@Autowired
	VenueInterfaceTimecardDao venueInterfaceTimecardDao;
	
	@Autowired
	BatchDao batchDao;
	
	@Autowired
	private VenueInterfaceEmployeeUtilService venueInterfaceEmployeeUtilService;
	
	@Autowired
	private HourTimecardService hourTimecardService;
	
	@Autowired
	private FringeService fringeService;
	
	@Autowired
	HtgDeductionService htgDeductionService;
	
	public void processVenueInterfaceJob(VenueInterfaceJobDto job) throws Exception {
		if (job.getVenueEmployeeList().size() > 0) {
			
			processVenueEmployees(job);
			
		}

		if (job.getVenueTimecardList().size() > 0) {
			
			processVenueTimecards(job);
			
		}
		
		VenueInterfaceBatchDto batch = job.getVenueBatch();
		batch.setStatus(VenueInterfaceStatusEnum.PROCESSED.name());
		venueInterfaceBatchDao.updateBatchStatus(batch);
	}
	
	public void processVenueEmployees(VenueInterfaceJobDto job) throws Exception {

		if (job.getVenueEmployeeList() == null || job.getVenueEmployeeList().isEmpty()) {
			return;
		}

		// Get a list of SSNs and a list of existing EmEmployees for clientId existingEmEmployees
		List<String> ssns = new ArrayList<String>();
		for (VenueInterfaceEmployeeDto employee : job.getVenueEmployeeList())
			ssns.add(employee.getSsn());
		if (ssns.size() > 0) {
		List<ClientEmployeeDto> emEmployees = venueInterfaceEmployeeDao.getClientEmployeeBySsn(job.getClientRow().getClientId(), ssns);

		// Create a SSN,EmEmployee map
		Map<String, ClientEmployeeDto> emEmployeeMap = new HashMap<String, ClientEmployeeDto>();
		for (ClientEmployeeDto employee : emEmployees)
			emEmployeeMap.put(employee.getSsn(), employee);

		// Get a list of VenueInterfaceEmployees that need to be created. newEmployeeList
		List<VenueInterfaceEmployeeDto> newEmployeeList = new ArrayList<VenueInterfaceEmployeeDto>();
		for (VenueInterfaceEmployeeDto employee : job.getVenueEmployeeList()) {
			if (emEmployeeMap.containsKey(employee.getSsn())) {
				continue;
			}
			// If the SSN cannot be found
			newEmployeeList.add(employee);
		}

		venueInterfaceEmployeeUtilService.processNewEmployees(newEmployeeList, job);
		}

	}
	
	public void processVenueTimecards(VenueInterfaceJobDto job) throws Exception {
		
		List<Long> timecardIds = new ArrayList<Long>();
		if (job.getVenueTimecardList() == null || job.getVenueTimecardList().isEmpty())
			return;

		List<String> ssn = new ArrayList<String>();
		for (VenueInterfaceTimecardDto timecard : job.getVenueTimecardList()) {
			ssn.add(timecard.getSsn());
		}
		
		//Get a list of existing EmEmployees 		
		List<ClientEmployeeDto>  clientEmployees = venueInterfaceEmployeeDao.getClientEmployeeBySsn(job.getClientRow().getClientId(), ssn);
		
		// Client Employee Validation
		for (ClientEmployeeDto clientEmployee : clientEmployees) {
			for (VenueInterfaceTimecardDto timecards : job.getVenueTimecardList()) {
				if (timecards.getSsn().equals(clientEmployee.getSsn())) {
					timecards.setEmployeeId(clientEmployee.getEorEmployeeId());
					timecards.setIsCorpInd(clientEmployee.getIsCorpInd());
				}
			}
		}
		
		List<VenueInterfaceTimecardDto> invalidTimecards = new ArrayList<VenueInterfaceTimecardDto>();
		
		for (VenueInterfaceTimecardDto venueInterfaceTimecards : job.getVenueTimecardList()) {
			if (venueInterfaceTimecards.getEmployeeId() == null)
				invalidTimecards.add(venueInterfaceTimecards);
		}
		
		
		if (invalidTimecards.size() > 0) {
			job.getVenueTimecardList().removeAll(invalidTimecards);

			// Write the errored Timecards to vi_interface_timecard
			for (VenueInterfaceTimecardDto timecards : invalidTimecards) {
				timecardIds.add(timecards.getInterfaceTimecardId());
			}

			venueInterfaceTimecardDao.updateTimecardStatus(timecardIds, VenueInterfaceStatusEnum.ERRORED, "VENUE TIMECARDS W/ UNMATCHED SSN", job.getVenueBatch().getUpdateUser());

		}
		
		if(job.getVenueTimecardList().isEmpty())
			return;
		
		// Schedule Occupation Validation
		invalidTimecards.clear();
		for (VenueInterfaceTimecardDto timecards : job.getVenueTimecardList()) {
			if (timecards.getPerformanceType() == null)
				invalidTimecards.add(timecards);
		}
		
		if (invalidTimecards.size() > 0) {
			
			job.getVenueTimecardList().removeAll(invalidTimecards);

			for (VenueInterfaceTimecardDto tcRow : invalidTimecards) {

				timecardIds.add(tcRow.getInterfaceTimecardId());
			}
			venueInterfaceTimecardDao.updateTimecardStatus(timecardIds, VenueInterfaceStatusEnum.ERRORED, "VENUE TIMECARDS W/ INVALID PERFORMANCE_TYPE", job.getVenueBatch().getUpdateUser());

		}
		
		if(job.getVenueTimecardList().isEmpty())
			return;
		
		// Pay Type Validation
		List<String> payTypes = new ArrayList<String>();
		for (VenueInterfaceTimecardDto tcRow : job.getVenueTimecardList()) 
			payTypes.add(tcRow.getEarningsCode());

		List<PayTypeDto> payTypesList = venueInterfaceTimecardDao.getPayTypeListForPayTypes(payTypes);
		for (PayTypeDto payTypeDto : payTypesList) {

			for (VenueInterfaceTimecardDto timecards : job.getVenueTimecardList()) {
				if (timecards.getEarningsCode().equals(payTypeDto.getPayType())) {
					timecards.setPayType(payTypeDto);
				}

			}
		}
		
		invalidTimecards.clear();
		for(VenueInterfaceTimecardDto timecards : job.getVenueTimecardList()){
			if(timecards.getPayType()==null)
				invalidTimecards.add(timecards);
		}
		if (invalidTimecards.size() > 0) {
			job.getVenueTimecardList().removeAll(invalidTimecards);
			for (VenueInterfaceTimecardDto timecards : invalidTimecards) {
				timecardIds.add(timecards.getInterfaceTimecardId());
			}
			venueInterfaceTimecardDao.updateTimecardStatus(timecardIds, VenueInterfaceStatusEnum.ERRORED, "VENUE TIMECARDS W/ INVALID EARNINGS_CODE / PAY_TYPE", job.getVenueBatch().getUpdateUser());
		}
		if (job.getVenueTimecardList().isEmpty())
			return;
		// Construct a su_location.loc_code from State
		String batchState = job.getVenueTimecardList().get(0).getWorkState();
		LocationDto batchLocation = venueInterfaceTimecardDao.getLocationByState(batchState);
		// Default Office is LA
		OfficeDto office = venueInterfaceTimecardDao.getOffceByAbrev("LA");
		BatchDto batchDto = new BatchDto();
		Batch batch = new Batch();
		batchDto.setLocationId(batchLocation.getLocationId());
		batchDto.setOfficeId(office.getOfficeId());
		batchDto.setOfficeInvoiceId(office.getOfficeId());
		batchDto.setProjectId(job.getProjectRow().getProjectId());
		batchDto.setWorkStartDate(returnEarliestDate(job.getVenueTimecardList()));
		// Set some defaults
		batchDto.setBatchType("Crew");
		batchDto.setBatchDescription("Venue Interface import # " + job.getVenueBatch().getInterfaceBatchId());
		batchDto.setBatchStatus("Open");
		batchDto.setIsAllowWalkingMeals(0);
		batchDto.setIsWaiveMp(0);
		batchDto.setIsIgnorePremiumOT(0);
		batchDto.setInvoiceId(null);
		batchDto.setUpdateUser(job.getVenueBatch().getUpdateUser());
		BeanUtilsBean.getInstance().getConvertUtils().register(false, false, 0);
		BeanUtils.copyProperties(batch, batchDto);
		batch.setInvoiceId(null);
		batch = batchDao.saveOrUpdateBatch(batch);
		BeanUtils.copyProperties(batchDto, batch);
		
		//TrackingKeySetDto trakingKeys = venueInterfaceTimecardDao.getTrackingKeySetByProject(job.getProjectRow().getProjectId());
		
		List<HourTimecardGrossDto> timecardGrossList = new ArrayList<HourTimecardGrossDto>();
				
		Map<String, List<HourTimecardGrossDto>> map = new HashMap<String, List<HourTimecardGrossDto>>();
		List<HourTimecardGrossDto> hourTimecardGrossDto = null;
		HourTimecardGrossDto timecardGrossDto = null;
		String geoCode = null;
		for (VenueInterfaceTimecardDto venueInterfaceTimecardDto : job.getVenueTimecardList()) {
			geoCode = venueInterfaceTimecardDao.getGeocode(venueInterfaceTimecardDto.getWorkZip());
			timecardGrossDto = new HourTimecardGrossDto();
			PayTypeDto payType = null;
			String Ssn = venueInterfaceTimecardDto.getSsn();
			if (map.containsKey(Ssn)) {
				payType = venueInterfaceTimecardDto.getPayType();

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
				timecardGrossDto.setIsHideRate(1);
				timecardGrossDto.setIsMultiple(0);
				timecardGrossDto.setSickTimeHours(BigDecimal.ZERO);
				timecardGrossDto.setIsOverrideSickTimeHours(0);
				timecardGrossDto.setSortOrder(0);
				timecardGrossDto.setPayTypeId(payType.getPayTypeId());
				timecardGrossDto.setPayTypeDescription(payType.getDescription());
				timecardGrossDto.setIsUsage(payType.getIsUsage());
				timecardGrossDto.setIsVacation(payType.getIsVacation());
				timecardGrossDto.setIsHoliday(payType.getIsHoliday());
				timecardGrossDto.setIsTaxable(payType.getIsTaxable());
				timecardGrossDto.setIsMisc(payType.getIsMisc());
				timecardGrossDto.setIsFringeable(payType.getIsFringeable());
				timecardGrossDto.setIsCommissionable(payType.getIsCommissionable());
				timecardGrossDto.setIsFeesable(payType.getIsFeesable());
				timecardGrossDto.setIsExpense(payType.getIsExpense());
				timecardGrossDto.setLocationId(batchDto.getLocationId());
				timecardGrossDto.setStartOfWeek(venueInterfaceTimecardDto.getWeekStartDate());
				timecardGrossDto.setGeoCode(geoCode);

				BigDecimal payAmount = venueInterfaceTimecardDto.getScaleRate().multiply(venueInterfaceTimecardDto.getPaidRate().multiply(venueInterfaceTimecardDto.getWorkUnits()));
				timecardGrossDto.setPayAmount(payAmount);
				if (venueInterfaceTimecardDto.getIsCorpInd() == 1) {
					timecardGrossDto.setRevMask(payType.getRevMaskCorp());
					timecardGrossDto.setExpMask(payType.getExpMaskCorp());
				} else {
					timecardGrossDto.setRevMask(payType.getRevMask());
					timecardGrossDto.setExpMask(payType.getExpMask());
				}
				if (payType.getIsFringeable() == 1)
					timecardGrossDto.setPensionHours(venueInterfaceTimecardDto.getWorkUnits());
				else
					timecardGrossDto.setPensionHours(BigDecimal.ZERO);

				map.get(Ssn).add(timecardGrossDto);

				// timecardGrossList.add(timecardGrossDto);
			}
			
			else {
				hourTimecardGrossDto = new ArrayList<HourTimecardGrossDto>();
		        payType = venueInterfaceTimecardDto.getPayType();	
				
				
				timecardGrossDto.setActualWorkHours(BigDecimal.ZERO);
				timecardGrossDto.setScale(venueInterfaceTimecardDto.getScaleRate());
				timecardGrossDto.setPayRate(venueInterfaceTimecardDto.getPaidRate());
				timecardGrossDto.setContractId(venueInterfaceTimecardDto.getContractId());
				timecardGrossDto.setUnionId(venueInterfaceTimecardDto.getContractUnionId().toString());
				timecardGrossDto.setContractId(venueInterfaceTimecardDto.getContractId());
				timecardGrossDto.setUnionLocalId(venueInterfaceTimecardDto.getUnionLocalId());
				timecardGrossDto.setUnionId(venueInterfaceTimecardDto.getUnionId());
				timecardGrossDto.setContractUnionId(venueInterfaceTimecardDto.getContractUnionId());
				timecardGrossDto.setContractUnionScheduleOccupationId(venueInterfaceTimecardDto.getContractUnionScheduleOccupationId());
				timecardGrossDto.setContractUnionScheduleId(venueInterfaceTimecardDto.getContractUnionScheduleId());
				timecardGrossDto.setClientProductionJobNumberId(venueInterfaceTimecardDto.getClientProdJobNumberId());
				timecardGrossDto.setPayType(venueInterfaceTimecardDto.getEarningsCode());
				timecardGrossDto.setWorkState(venueInterfaceTimecardDto.getWorkState());
				timecardGrossDto.setWorkStartDate(venueInterfaceTimecardDto.getWorkStartDate());
				timecardGrossDto.setWorkEndDate(venueInterfaceTimecardDto.getWorkEndDate());
				timecardGrossDto.setDeleted(0);
				timecardGrossDto.setIsHideRate(1);
				timecardGrossDto.setIsMultiple(0);
				timecardGrossDto.setSickTimeHours(BigDecimal.ZERO);
				timecardGrossDto.setIsOverrideSickTimeHours(0);
				timecardGrossDto.setSortOrder(0);
				timecardGrossDto.setPayTypeId(payType.getPayTypeId());
				timecardGrossDto.setPayTypeDescription(payType.getDescription());
				timecardGrossDto.setIsUsage(payType.getIsUsage());
				timecardGrossDto.setIsVacation(payType.getIsVacation());
				timecardGrossDto.setIsHoliday(payType.getIsHoliday());
				timecardGrossDto.setIsTaxable(payType.getIsTaxable());
				timecardGrossDto.setIsMisc(payType.getIsMisc());
				timecardGrossDto.setIsFringeable(payType.getIsFringeable());
				timecardGrossDto.setIsCommissionable(payType.getIsCommissionable());
				timecardGrossDto.setIsFeesable(payType.getIsFeesable());
				timecardGrossDto.setIsExpense(payType.getIsExpense());
				timecardGrossDto.setLocationId(batchDto.getLocationId());
				timecardGrossDto.setStartOfWeek(venueInterfaceTimecardDto.getWeekStartDate());
				timecardGrossDto.setGeoCode(geoCode);
				
				BigDecimal payAmount = venueInterfaceTimecardDto.getScaleRate().multiply(venueInterfaceTimecardDto.getPaidRate().multiply(venueInterfaceTimecardDto.getWorkUnits()));
				timecardGrossDto.setPayAmount(payAmount);
				if (venueInterfaceTimecardDto.getIsCorpInd() == 1) {
					timecardGrossDto.setRevMask(payType.getRevMaskCorp());
					timecardGrossDto.setExpMask(payType.getExpMaskCorp());
				} else {
					timecardGrossDto.setRevMask(payType.getRevMask());
					timecardGrossDto.setExpMask(payType.getExpMask());
				}
				if (payType.getIsFringeable() == 1)
					timecardGrossDto.setPensionHours(venueInterfaceTimecardDto.getWorkUnits());
				else
					timecardGrossDto.setPensionHours(BigDecimal.ZERO);
				hourTimecardGrossDto.add(timecardGrossDto);
				map.put(Ssn, hourTimecardGrossDto);
			}
					
		}
		
		for (String existingssn : map.keySet()) {
			
			timecardGrossList = map.get(existingssn);
			HourTimecardDto hourTimecardDto = new HourTimecardDto();
			BeanUtilsBean.getInstance().getConvertUtils().register(false, false, 0);
			BeanUtils.copyProperties(hourTimecardDto, timecardGrossList.get(0));
			hourTimecardDto.setHourTimecardGrossList(timecardGrossList);
			hourTimecardDto.setProjectId(job.getProjectRow().getProjectId());
			hourTimecardDto.setClientId(job.getClientRow().getClientId());
			hourTimecardDto.setBatchId(batchDto.getBatchId());
			hourTimecardDto.setBatchType(batchDto.getBatchType());
			hourTimecardDto.setStartOfWeek(timecardGrossList.get(0).getStartOfWeek());

			hourTimecardDto = saveOrUpdateHourTimecard(hourTimecardDto);
			
			if (hourTimecardDto.getBatchType() == "ACCR-PAYOUT") {
				Boolean result = fringeService.calculateTimeCardFringes(hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getUpdateUser(), true, false);
				if (!result) {
					hourTimecardDto.setFringeStatus("fringeError");
				}
			} else {
				Boolean result = fringeService.calculateTimeCardFringes(hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getUpdateUser(), true, true);
				if (!result) {
					hourTimecardDto.setFringeStatus("fringeError");
				}
			}
			
			// Calculating Deductions
			this.htgDeductionService.calculateHtgDeductions(hourTimecardDto);
		}

	}
		
		

	@Transactional(propagation = Propagation.REQUIRES_NEW)
	private HourTimecardDto saveOrUpdateHourTimecard(HourTimecardDto hourTimecardDto) {

		try {
			hourTimecardDto = hourTimecardService.saveOrUpdateHourTimecard(hourTimecardDto);
		} catch (Exception e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
		}
		return hourTimecardDto;
	}

	private static String returnEarliestDate(List<VenueInterfaceTimecardDto> timecards){
		String earliestDate = null;
		for(VenueInterfaceTimecardDto timecard : timecards){
			if(earliestDate == null){
				earliestDate = timecard.getWorkStartDate();
				continue;
			}
			int comp = earliestDate.compareTo(timecard.getWorkStartDate());
			if(comp==1)
				earliestDate = timecard.getWorkStartDate();
		}
		return earliestDate;
	}
	}
