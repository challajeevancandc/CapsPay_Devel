package com.capspay.service.timecard.impl;

import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.eor.EorEmployeeDao;
import com.capspay.dao.timecard.PayTypeDao;
import com.capspay.dto.timecard.HourTimecardDto;
import com.capspay.dto.timecard.HourTimecardGrossDto;
import com.capspay.dto.timecard.ImportTimecardDto;
import com.capspay.mapper.HourTimecardMapper;
import com.capspay.service.setup.ContractUnionScheduleOccupationService;
import com.capspay.service.timecard.HourTimecardService;
import com.capspay.service.timecard.TimecardImportService;
import com.capspay.utils.CommonUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

@Service
public class TimecardImportServiceImpl implements TimecardImportService {

    private final HourTimecardMapper hourTimecardMapper;
    private final HourTimecardService hourTimecardService;
    @Autowired
    private ContractUnionScheduleOccupationService contractUnionScheduleOccupationService;

    @Autowired
    private ProjectDao projectDao;

    @Autowired
    private EorEmployeeDao eorEmployeeDao;

    @Autowired
    private PayTypeDao payTypeDao;

    public TimecardImportServiceImpl(HourTimecardMapper hourTimecardMapper, HourTimecardService hourTimecardService ) {
        this.hourTimecardMapper = hourTimecardMapper;
        this.hourTimecardService = hourTimecardService;
    }

    @Override
    public HourTimecardDto saveHourTimecard(ImportTimecardDto importTimecardDto) throws Exception {
        try{
            HourTimecardDto hourTimecardDto = hourTimecardMapper.mapToHourTimecardDto(importTimecardDto);
            this.setDefaultValues(hourTimecardDto);
            return hourTimecardService.saveOrUpdateHourTimecard(hourTimecardDto);
        } catch (Exception ex){
            throw new Exception("Error saving hour timecard: " + ex.getMessage(), ex);
        }
    }


    public void setDefaultValues(HourTimecardDto hourTimecardDto) {
        try{
            // get contract union schedule occupation details
            List<Map<String,Object>> defaultValues = contractUnionScheduleOccupationService.getContractUnionScheduleByScheduleOccupationId(hourTimecardDto.getHourTimecardGrossList().get(0).getContractUnionScheduleOccupationId());
            if (defaultValues != null && !defaultValues.isEmpty()) {
                Map<String, Object> defaultValue = defaultValues.get(0);

                hourTimecardDto.setContractId(Integer.parseInt(defaultValue.get("contractId").toString()));
                hourTimecardDto.setContractUnionScheduleId(Integer.parseInt(defaultValue.get("contractUnionscheduleId").toString()));
                hourTimecardDto.setContractUnionId(Integer.parseInt(defaultValue.get("contractUnionId").toString()));
                hourTimecardDto.setUnionId(defaultValue.get("unionId").toString());
                hourTimecardDto.setUnionLocalId(Integer.parseInt(defaultValue.get("unionLocalId").toString()));


                for (HourTimecardGrossDto hourTimecardGrossDto : hourTimecardDto.getHourTimecardGrossList()) {
                    hourTimecardGrossDto.setContractId(Integer.parseInt(defaultValue.get("contractId").toString()));
                    hourTimecardGrossDto.setContractUnionScheduleId(Integer.parseInt(defaultValue.get("contractUnionscheduleId").toString()));
                    hourTimecardGrossDto.setContractUnionId(Integer.parseInt(defaultValue.get("contractUnionId").toString()));
                    hourTimecardGrossDto.setUnionId(defaultValue.get("unionId").toString());
                    hourTimecardGrossDto.setUnionLocalId(Integer.parseInt(defaultValue.get("unionLocalId").toString()));

                }
            }

            // get project client details
            Map<String,Object> details = projectDao.getProjectDetailsByBatchId(hourTimecardDto.getBatchId());
            if (details != null) {
                hourTimecardDto.setClientId((Integer) details.get("clientId"));
                hourTimecardDto.setProjectId((Integer) details.get("projectId"));
                hourTimecardDto.setEorId((Integer) details.get("eorId"));
                hourTimecardDto.setContractType((String) details.get("contractType"));
                hourTimecardDto.setBatchStatus((String) details.get("batchStatus"));
                hourTimecardDto.setWorkStartWeek((String) details.get("workStartDate"));
                hourTimecardDto.setDueDate((String) details.get("dueDate"));
                for (HourTimecardGrossDto hourTimecardGrossDto : hourTimecardDto.getHourTimecardGrossList()) {
                    hourTimecardGrossDto.setContractType((String) details.get("contractType"));
                }
            }

            // get employee details
            List<Map<String,Object>> employeeDetails = eorEmployeeDao.getEmployeeDetailsByEorEmployeeId(hourTimecardDto.getEorEmployeeId(),hourTimecardDto.getClientId());
            if(employeeDetails != null && !employeeDetails.isEmpty()) {
                hourTimecardDto.setSsn(employeeDetails.get(0).get("ssn").toString());
                hourTimecardDto.setClientEmployeeId(Integer.parseInt(employeeDetails.get(0).get("clientEmployeeId").toString()));
                hourTimecardDto.setLastName(employeeDetails.get(0).get("lastName").toString());
                hourTimecardDto.setFirstName(employeeDetails.get(0).get("firstName").toString());
            }

            // get scale from paytype
            for (HourTimecardGrossDto hourTimecardGrossDto : hourTimecardDto.getHourTimecardGrossList()) {
                BigDecimal sclae = payTypeDao.getScaleByPayType(hourTimecardGrossDto.getPayType());
                hourTimecardGrossDto.setScale(sclae);
                hourTimecardGrossDto.setMultiplier(CommonUtil.nullCheck(sclae).multiply(new BigDecimal(100)));
            }


        } catch (Exception ex){
            throw new RuntimeException("Error setting default values: " + ex.getMessage(), ex);
        }


    }
}
