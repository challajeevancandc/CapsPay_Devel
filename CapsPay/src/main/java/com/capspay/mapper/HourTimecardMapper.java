package com.capspay.mapper;

import com.capspay.dto.common.MessageDto;
import com.capspay.dto.timecard.*;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.ReportingPolicy;

@Mapper(componentModel = "spring")
public interface HourTimecardMapper {

    @Mapping(source = "batchId", target = "batchId")
    @Mapping(source = "source", target = "source")
    @Mapping(source = "updateUser", target = "updateUser")
    @Mapping(source = "employeeType", target = "employeeTypeName")
    @Mapping(source = "firstName", target = "firstName")
    @Mapping(source = "lastName", target = "lastName")
    @Mapping(source = "eorEmployeeId", target = "eorEmployeeId")
    @Mapping(source = "ssn", target = "ssn")
    @Mapping(source = "estimatedGross", target = "estimatedGross")
    @Mapping(source = "taxFrequency", target = "payFrequency")
    @Mapping(source = "timecardDetails", target = "hourTimecardGrossList")
    @Mapping(source = "errors", target = "messageList")
    @Mapping(constant = "0.00", target = "totalGross")
    HourTimecardDto mapToHourTimecardDto(ImportTimecardDto importTimecardDto);


    @Mapping(source = "workStartDate", target = "workStartDate")
    @Mapping(source = "workEndDate", target = "workEndDate")
    @Mapping(source = "projectLocationId", target = "projectLocationId")
    @Mapping(source = "contractUnionScheduleOccupationId", target = "contractUnionScheduleOccupationId")
    @Mapping(source = "occupationCode", target = "occupationCode")
    @Mapping(source = "occupationDescription", target = "occupationDescription")
    @Mapping(source = "costCode", target = "tk1Value")
    @Mapping(source = "payRate", target = "payRate")
    @Mapping(source = "payUnits", target = "payUnits")
    @Mapping(source = "payTypeId", target = "payTypeId")
    @Mapping(source = "payTypeCode", target = "payTypeCode")
    @Mapping(source = "payTypeCodeDescription", target = "payTypeCodeDescription")
    @Mapping(source = "payType", target = "payType")
    @Mapping(constant = "0", target = "deleted")
    HourTimecardGrossDto maptoHourTimecardGrossDto(ImportTimecardDetailsDto importTimecardDetailsDto);


    @Mapping(source = "message", target = "message")
    @Mapping(constant = "1", target = "isError")
    MessageDto mapErrortoMessageDto(ImportTimecardMessageDto importTimecardMessageDto);


}
