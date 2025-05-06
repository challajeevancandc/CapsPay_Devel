package com.capspay.mapper;

import com.capspay.dto.timecard.HourTimecardDto;
import com.capspay.dto.timecard.HourTimecardGrossDto;
import com.capspay.dto.timecard.ImportTimecardDetailsDto;
import com.capspay.dto.timecard.ImportTimecardDto;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.ReportingPolicy;

@Mapper(unmappedTargetPolicy = ReportingPolicy.IGNORE)
public interface HourTimecardMapper {

    @Mapping(source = "batchId", target = "batchId")
    @Mapping(source = "employeeTypeId", target = "employeeTypeId")
    @Mapping(source = "ssn", target = "ssn")
    @Mapping(source = "employeeId", target = "eorEmployeeId")
    @Mapping(source = "estimatedGross", target = "estimatedGross")
    @Mapping(source = "unionLocalId", target = "unionLocalId")
    @Mapping(source = "timecardDetails", target = "hourTimecardGrossList")
    HourTimecardDto mapToHourTimecardDto(ImportTimecardDto importTimecardDto);

    @Mapping(source = "startDate", target = "workStartDate")
    @Mapping(source = "endDate", target = "workEndDate")
    @Mapping(source = "scheduleId", target = "contractUnionScheduleId")
    @Mapping(source = "scheduleOccupationId", target = "contractUnionScheduleOccupationId")
    @Mapping(source = "paytype.payTypeCode", target = "payTypeCode")
    @Mapping(source = "paytype.payTypeDescription", target = "payTypeCodeDescription")
    @Mapping(source = "paytype.units", target = "payUnits")
    HourTimecardGrossDto maptoHourTimecardGrossDto(ImportTimecardDetailsDto importTimecardDetailsDto);


}
