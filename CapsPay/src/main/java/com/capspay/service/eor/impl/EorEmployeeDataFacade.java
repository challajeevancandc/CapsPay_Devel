package com.capspay.service.eor.impl;

import com.capspay.dao.eor.EorEmployeeDao;
import com.capspay.dto.eor.*;
import com.capspay.service.eor.EorEmployeeService;
import com.capspay.utils.GtnConstants;
import org.apache.commons.collections4.CollectionUtils;
import org.springframework.beans.BeanUtils;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.stream.Collectors;

import static java.util.Objects.nonNull;

@Service
public class EorEmployeeDataFacade {

    private final EorEmployeeService eorEmployeeService;
    private final EorEmployeeDao eorEmployeeDao;

    public EorEmployeeDataFacade(final EorEmployeeService eorEmployeeService, final EorEmployeeDao eorEmployeeDao) {
        this.eorEmployeeService = eorEmployeeService;
        this.eorEmployeeDao = eorEmployeeDao;
    }

    public List<EorEmployeeDetailedDataDto> getEorEmployeeDetailedData(Integer eorId, Integer eorEmployeeId, Integer clientId) throws Exception {
        List<EorEmployeeDataDto> eorEmployeeDataDtos = eorEmployeeService.getEorEmployeeDataDetails(eorId, eorEmployeeId, clientId);
        List<EorEmployeeDetailedDataDto> eorEmployeeDetailedDataDtos = CollectionUtils.emptyIfNull(eorEmployeeDataDtos)
                .stream()
                .map(this::convertToDetailedDataDto)
                .collect(Collectors.toList());
        eorEmployeeDetailedDataDtos
                .forEach(eorEmployeeDetailedDataDto -> {
                    populateEorCorporationDetails(eorEmployeeDetailedDataDto);
                    populateEorEmployeeW4StateDetails(eorEmployeeDetailedDataDto);
                    populateDirectDepositDetails(eorEmployeeDetailedDataDto);
                    populateEorEmployeeEmergencyContact(eorEmployeeDetailedDataDto);
                    populateI9Details(eorEmployeeDetailedDataDto);
                });
        return eorEmployeeDetailedDataDtos;
    }

    private void populateEorEmployeeW4StateDetails(EorEmployeeDetailedDataDto eorEmployeeDataDto) {
        if (nonNull(eorEmployeeDataDto.getEmployeeType()) && !GtnConstants.CORP_EMPLOYEE.equalsIgnoreCase(eorEmployeeDataDto.getEmployeeType())) {
            List<EorEmployeeW4StateDto> eorEmployeeW4StateDataDetails = eorEmployeeDao.getEorEmployeeW4StateDataDetails(eorEmployeeDataDto.getEorEmployeeId());
            eorEmployeeDataDto.setEorEmployeeW4StateList(eorEmployeeW4StateDataDetails);
        }
    }

    private void populateEorCorporationDetails(EorEmployeeDetailedDataDto eorEmployeeDataDto) {
        if (nonNull(eorEmployeeDataDto.getEmployeeType()) && GtnConstants.CORP_EMPLOYEE.equalsIgnoreCase(eorEmployeeDataDto.getEmployeeType())) {
            List<EorEmployeeCorporationStateDto> eorEmployeeCorporationStateListById = eorEmployeeDao.getEorEmployeeCorporationStateListById(eorEmployeeDataDto.getEorEmployeeCorporationId());
            eorEmployeeDataDto.setEorEmployeeCorporationStateList(eorEmployeeCorporationStateListById);
        }
    }

    private void populateEorEmployeeEmergencyContact(EorEmployeeDetailedDataDto eorEmployeeDataDto) {
        EorEmployeeEmergencyContactDto eorEmployeeEmergencyContactDto = eorEmployeeDao.getEmployeeEmergencyContactList(eorEmployeeDataDto.getEorEmployeeId());
        eorEmployeeDataDto.setEorEmployeeEmergencyContactDto(eorEmployeeEmergencyContactDto);
    }

    private void populateDirectDepositDetails(EorEmployeeDetailedDataDto eorEmployeeDataDto) {
        if (nonNull(eorEmployeeDataDto.getIsDirectDeposit()) && 1 == eorEmployeeDataDto.getIsDirectDeposit()) {
            List<EorEmployeeDirectDepositDto> eorEmployeeDirectDepositDtos = eorEmployeeDao.getEorEmployeeDirectDepositListByEorEmployeeId(eorEmployeeDataDto.getEorEmployeeId());
            eorEmployeeDataDto.setEorEmployeeDirectDepositList(eorEmployeeDirectDepositDtos);
        }
    }

    private void populateI9Details(EorEmployeeDetailedDataDto eorEmployeeDataDto) {
        EorEmployeeI9Dto eorEmployeeI9Dto = eorEmployeeDao.getI9DocumentsLIst(eorEmployeeDataDto.getEorEmployeeId());
        eorEmployeeDataDto.setEorEmployeeI9Dto(eorEmployeeI9Dto);
    }

    private EorEmployeeDetailedDataDto convertToDetailedDataDto(EorEmployeeDataDto dataDto) {
        EorEmployeeDetailedDataDto detailedDataDto = new EorEmployeeDetailedDataDto();
        BeanUtils.copyProperties(dataDto, detailedDataDto);
        return detailedDataDto;
    }
}
