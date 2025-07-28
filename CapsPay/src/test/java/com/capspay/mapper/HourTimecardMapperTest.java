package com.capspay.mapper;

import com.capspay.dto.timecard.HourTimecardDto;
import com.capspay.dto.timecard.ImportTimecardDto;
import org.junit.jupiter.api.Test;

import java.math.BigDecimal;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.from;

class HourTimecardMapperTest {

    @Test
    void mapToHourTimecardDto() {

        ImportTimecardDto importTimecardDto = new ImportTimecardDto();
        assertThat(HourTimecardMapper.INSTANCE.mapToHourTimecardDto(importTimecardDto))
                .returns(null, from(HourTimecardDto::getBatchId))
                .returns(null, from(HourTimecardDto::getSource))
                .returns(null, from(HourTimecardDto::getUpdateUser))
                .returns(null, from(HourTimecardDto::getEmployeeTypeName))
                .returns(null, from(HourTimecardDto::getFirstName))
                .returns(null, from(HourTimecardDto::getLastName))
                .returns(null, from(HourTimecardDto::getEorEmployeeId))
                .returns(null, from(HourTimecardDto::getSsn))
                .returns(null, from(HourTimecardDto::getEstimatedGross))
                .returns(null, from(HourTimecardDto::getPayFrequency))
                .returns(null, from(HourTimecardDto::getNotes))
                .returns(null, from(HourTimecardDto::getClientEmployeeAlternateID))
                .returns(new BigDecimal("0.00"), from(HourTimecardDto::getTotalGross))
                .returns(null, from(HourTimecardDto::getExternalReferenceId))
                .returns("EXCEL IMPORT", from(HourTimecardDto::getPayrollSource));
    }

    @Test
    void mapToHourTimecardDto_nullObject() {
        assertThat(HourTimecardMapper.INSTANCE).isNotNull();
        assertThat(HourTimecardMapper.INSTANCE.mapToHourTimecardDto(null)).isNull();
    }


}