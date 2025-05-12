package com.capspay.mapper;

import com.capspay.dto.common.MessageDto;
import com.capspay.dto.timecard.*;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.ReportingPolicy;

@Mapper(unmappedTargetPolicy = ReportingPolicy.IGNORE)
public interface HourTimecardMapper {

    @Mapping(source = "batchId", target = "batchId")
    @Mapping(source = "source", target = "source")
    //@Mapping(source = "packageTrackingId")
    //@Mapping(source = "externalReferenceId")
    @Mapping(source = "updateUser", target = "updateUser")
    @Mapping(source = "employeeType", target = "employeeTypeName")
    @Mapping(source = "firstName", target = "firstName")
    //@Mapping(source = "middleName")
    @Mapping(source = "lastName", target = "lastName")
    @Mapping(source = "eorEmployeeId", target = "eorEmployeeId")
    @Mapping(source = "ssn", target = "ssn")
    //@Mapping(source = "last4SSN")
    //@Mapping(source = "clientAlternativeId")
    @Mapping(source = "estimatedGross", target = "estimatedGross")
    @Mapping(source = "taxFrequency", target = "payFrequency")
    //@Mapping(source = "notes")
    //@Mapping(source = "warning")
    @Mapping(source = "timecardDetails", target = "hourTimecardGrossList")
    @Mapping(source = "errors", target = "messageList")
    HourTimecardDto mapToHourTimecardDto(ImportTimecardDto importTimecardDto);

    @Mapping(source = "workStartDate", target = "workStartDate")
    @Mapping(source = "workEndDate", target = "workEndDate")
    //@Mapping(source = "projectLocationCode")
    //@Mapping(source = "projectLocationZipCode")
    @Mapping(source = "contractId", target = "contractId")
    @Mapping(source = "unionLocalId", target = "unionLocalId")
    //@Mapping(source = "scheduleId")
    @Mapping(source = "occupationCode", target = "occupationCode")
    //@Mapping(source = "costCode")
    //@Mapping(source = "costCodeDescription")
    @Mapping(source = "rate", target = "payRate")
    @Mapping(source = "payTypeUnits", target = "payUnits")
    @Mapping(source = "payTypeCode", target = "payTypeCode")
    @Mapping(source = "payTypeDescription", target = "payTypeDescription")
        //@Mapping(source = "notes")
        //@Mapping(source = "errors")
        //@Mapping(source = "warnings")
    HourTimecardGrossDto maptoHourTimecardGrossDto(ImportTimecardDetailsDto importTimecardDetailsDto);


    @Mapping(source = "message", target = "message")
    @Mapping(constant = "1", target = "isError")
    MessageDto mapErrortoMessageDto(ImportTimecardMessageDto importTimecardMessageDto);


}
