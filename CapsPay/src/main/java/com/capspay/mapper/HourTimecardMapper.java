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
    //@Mapping(source = "packageTrackingId") TODO: check mapping
    //@Mapping(source = "externalReferenceId") TODO: check mapping
    @Mapping(source = "updateUser", target = "updateUser")
    @Mapping(source = "employeeType", target = "employeeTypeName")
    @Mapping(source = "firstName", target = "firstName")
    //@Mapping(source = "middleName") TODO: check mapping
    @Mapping(source = "lastName", target = "lastName")
    @Mapping(source = "eorEmployeeId", target = "eorEmployeeId")
    @Mapping(source = "ssn", target = "ssn")
    //@Mapping(source = "last4SSN") TODO: check mapping
    //@Mapping(source = "clientAlternativeId") TODO: check mapping
    @Mapping(source = "estimatedGross", target = "estimatedGross")
    @Mapping(source = "taxFrequency", target = "payFrequency")
    //@Mapping(source = "notes") TODO: check mapping
    //@Mapping(source = "warning") TODO: check mapping
    @Mapping(source = "timecardDetails", target = "hourTimecardGrossList")
    @Mapping(source = "errors", target = "messageList")
    HourTimecardDto mapToHourTimecardDto(ImportTimecardDto importTimecardDto);

    @Mapping(source = "workStartDate", target = "workStartDate")
    @Mapping(source = "workEndDate", target = "workEndDate")
    //@Mapping(source = "projectLocationCode") TODO: check mapping
    //@Mapping(source = "projectLocationZipCode") TODO: check mapping
    @Mapping(source = "contractId", target = "contractId")
    @Mapping(source = "unionLocalId", target = "unionLocalId")
    //@Mapping(source = "scheduleId") TODO: check mapping
    @Mapping(source = "occupationCode", target = "occupationCode")
    //@Mapping(source = "costCode") TODO: check mapping
    //@Mapping(source = "costCodeDescription") TODO: check mapping
    @Mapping(source = "rate", target = "payRate")
    @Mapping(source = "payTypeUnits", target = "payUnits")
    @Mapping(source = "payTypeCode", target = "payTypeCode")
    @Mapping(source = "payTypeDescription", target = "payTypeDescription")
    //@Mapping(source = "notes") TODO: check mapping
    //@Mapping(source = "errors") TODO: check mapping
    //@Mapping(source = "warnings") TODO: check mapping
    HourTimecardGrossDto maptoHourTimecardGrossDto(ImportTimecardDetailsDto importTimecardDetailsDto);


    @Mapping(source = "message", target = "message")
    @Mapping(constant = "1", target = "isError")
    MessageDto mapErrortoMessageDto(ImportTimecardMessageDto importTimecardMessageDto);


}
