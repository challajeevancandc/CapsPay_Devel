package com.capspay.mapper;

import com.capspay.dto.common.MessageDto;
import com.capspay.dto.timecard.HourTimecardDto;
import com.capspay.dto.timecard.HourTimecardGrossDto;
import com.capspay.dto.timecard.ImportTimecardDetailsDto;
import com.capspay.dto.timecard.ImportTimecardDto;
import com.capspay.model.eor.TimecardMessage;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.ReportingPolicy;

@Mapper(unmappedTargetPolicy = ReportingPolicy.IGNORE)
public interface HourTimecardMapper {

    @Mapping(source = "batchId", target = "batchId")
    @Mapping(source = "source", target = "source")
    //@Mapping(source = "packageTrackingId", target = "", ignore = true)
    //@Mapping(source = "externalReferenceId", target = "", ignore = true)
    @Mapping(source = "updateUser", target = "updateUser")
    @Mapping(source = "employeeType", target = "employeeTypeName")
    @Mapping(source = "employeeTypeId", target = "employeeTypeId")
    //@Mapping(source = "fullName", target = "", ignore = true)
    @Mapping(source = "ssn", target = "ssn")
    @Mapping(source = "employeeId", target = "eorEmployeeId")
    @Mapping(source = "estimatedGross", target = "estimatedGross")
    //@Mapping(source = "paymentType", target = "", ignore = true)
    @Mapping(source = "unionLocalId", target = "unionLocalId")
    @Mapping(source = "timecardDetails", target = "hourTimecardGrossList")
    @Mapping(source = "messages", target = "messageList")
    HourTimecardDto mapToHourTimecardDto(ImportTimecardDto importTimecardDto);

    @Mapping(source = "startDate", target = "workStartDate")
    @Mapping(source = "endDate", target = "workEndDate")
    //@Mapping(source = "workDate", target = "", ignore = true)
    //@Mapping(source = "projectWorkLocation", target = "", ignore = true)
    @Mapping(source = "scheduleId", target = "contractUnionScheduleId")
    @Mapping(source = "scheduleOccupationId", target = "contractUnionScheduleOccupationId")
    //@Mapping(source = "costCode", target = "", ignore = true)
    @Mapping(source = "paytype.units", target = "payUnits")
    @Mapping(source = "paytype.payTypeCode", target = "payTypeCode")
    @Mapping(source = "paytype.payTypeDescription", target = "payTypeCodeDescription")
    @Mapping(source = "paytype.calcRate", target = "calculateRate")
    HourTimecardGrossDto maptoHourTimecardGrossDto(ImportTimecardDetailsDto importTimecardDetailsDto);


    @Mapping(source = "computeMessage", target = "message")
    @Mapping(expression = "java(isTimecardMessageSeverityError(timecardMessage))", target = "isError")
    MessageDto maptoMessageDto(TimecardMessage timecardMessage);

    default int isTimecardMessageSeverityError(TimecardMessage timecardMessage) {
        return timecardMessage.getSeverity() != null && timecardMessage.getSeverity().equals("E") ? 1 : 0;
    }


}
