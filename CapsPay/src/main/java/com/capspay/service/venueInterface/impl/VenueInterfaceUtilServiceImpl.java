package com.capspay.service.venueInterface.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.apache.commons.beanutils.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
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
	
	public  void processVenueInterfaceJob(VenueInterfaceJobDto job) throws Exception {
		if (job.getVenueEmployeeList().size() > 0) {
			processVenueEmployees(job);
		}
		
		if (job.getVenueTimecardList().size() > 0) {
			try {
				 processVenueTimecards(job);
			} catch (Exception e) {
				e.printStackTrace();
			}
		}
		VenueInterfaceBatchDto batch = job.getVenueBatch();
		batch.setStatus(VenueInterfaceStatusEnum.PROCESSED.name());
		venueInterfaceBatchDao.updateBatchStatus(batch);
	}
	
	public void processVenueEmployees(VenueInterfaceJobDto job) throws Exception {

		// Sanity check
		if (job.getVenueEmployeeList() == null || job.getVenueEmployeeList().isEmpty())
			return;

		// Get a list of SSNs and a list of existing EmEmployees for clientId existingEmEmployees
		List<String> ssns = new ArrayList<String>();
		for (VenueInterfaceEmployeeDto employee : job.getVenueEmployeeList())
			ssns.add(employee.getSsn());
		// Get a list of existing EmEmployees in this group of SSNs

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

		// Update existing employees - at the moment there is nothing to update
		// ViInterfaceEmployeeUtil.updateExistingEmployees(emEmployeeMap, job);
	}
	
	public void processVenueTimecards(VenueInterfaceJobDto job) throws Exception {
		
		List<Long> timecardIds = new ArrayList<Long>();
		if(job.getVenueTimecardList()==null || job.getVenueTimecardList().isEmpty())
			return;
		
		List<String> ssns = new ArrayList<String>();
		for(VenueInterfaceTimecardDto timecard : job.getVenueTimecardList()){
			ssns.add(timecard.getSsn());
		}
		
		//Get a list of existing EmEmployees 		
		List<ClientEmployeeDto>  clientEmployees = venueInterfaceEmployeeDao.getClientEmployeeBySsn(job.getClientRow().getClientId(), ssns);
		
		/*** Client Employee Validation
		 * Check timecards for corresponding client employees.  If the Client Employee does not exist report
		 * the error and remove the timecard from the batch.
		 */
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
		
		/*** Schedule Occupation Validation
		 * Check timecards for corresponding ScheduleOccupation for the client.
		 * If a Occupation does not exist report the error and remove the timecard from the batch.
		 */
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
		
		/*** Pay Type Validation
		 * Check timecards for corresponding PayType.
		 * If a PayType does not exist report the error and remove the timecard from the batch.
		 */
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
		if(job.getVenueTimecardList().isEmpty())
			return;
		//Construct a su_location.loc_code from State
		String batchState = job.getVenueTimecardList().get(0).getWorkState();
		LocationDto batchLocation = venueInterfaceTimecardDao.getLocationByState(batchState);
		//Default Office is LA
		OfficeDto office = venueInterfaceTimecardDao.getOffceByAbrev("LA");
		BatchDto batchDto = new BatchDto();
		Batch batch = new Batch();
		batchDto.setLocationId(batchLocation.getLocationId());
		batchDto.setOfficeId(office.getOfficeId());
		batchDto.setOfficeInvoiceId(office.getOfficeId());
		batchDto.setProjectId(job.getProjectRow().getProjectId());
		batchDto.setWorkStartDate(returnEarliestDate(job.getVenueTimecardList()).toString());
		//Set some defaults
		batchDto.setBatchType("Crew");
		batchDto.setBatchDescription("Venue Interface import # "+job.getVenueBatch().getInterfaceBatchId());
		batchDto.setBatchStatus("Open");
		batchDto.setIsAllowWalkingMeals(0);
		batchDto.setIsWaiveMp(0);
		batchDto.setIsIgnorePremiumOT(0);
		batchDto.setUpdateUser(job.getVenueBatch().getUpdateUser());
		BeanUtils.copyProperties(batch, batchDto);
		batch = batchDao.saveOrUpdateBatch(batch);
		job.getVenueBatch().setBatchId(batch.getBatchId());	
		
		for(VenueInterfaceTimecardDto venueInterfaceTimecardDto : job.getVenueTimecardList()) {
			HourTimecardDto hourTimecardDto = new HourTimecardDto();
			BeanUtils.copyProperties(hourTimecardDto, venueInterfaceTimecardDto);
			hourTimecardDto = hourTimecardService.saveOrUpdateHourTimecard(hourTimecardDto);
			
			// Calculating Deductions
			this.htgDeductionService.calculateHtgDeductions(hourTimecardDto);
			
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
		}
		
	}
	
	private static Date returnEarliestDate(List<VenueInterfaceTimecardDto> timecards){
		Date earliestDate = null;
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
