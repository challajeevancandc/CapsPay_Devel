
package com.capspay.mapper;

import com.capspay.dto.timecard.*;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.MappingTarget;
import org.mapstruct.ReportingPolicy;
import org.mapstruct.factory.Mappers;

@Mapper(componentModel = "spring",
        unmappedTargetPolicy = ReportingPolicy.IGNORE)
public interface HourTimecardMapper {

    HourTimecardMapper INSTANCE = Mappers.getMapper(HourTimecardMapper.class);

    // === Mapping for ImportTimecardDto to HourTimecardDto ===
    @Mapping(source = "batchId", target = "batchId")
    @Mapping(source = "source", target = "source")
    @Mapping(source = "updateUser", target = "updateUser")
    @Mapping(source = "employeeType", target = "employeeTypeName")
    @Mapping(source = "firstName", target = "firstName")
    @Mapping(source = "lastName", target = "lastName")
    @Mapping(source = "middleName", target = "middleName")
    @Mapping(source = "eorEmployeeId", target = "eorEmployeeId")
    @Mapping(source = "ssn", target = "ssn")
    @Mapping(source = "estimatedGross", target = "estimatedGross")
    @Mapping(source = "taxFrequency", target = "payFrequency")
    @Mapping(source = "timecardDayItems", target = "hourTimecardGrossList")
    @Mapping(source = "errors", target = "headerErrors")
    @Mapping(source = "warnings", target = "headerWarnings")
    @Mapping(source = "notes", target = "notes")
    @Mapping(source = "clientAlternativeId", target = "clientEmployeeAlternateID")
    @Mapping(constant = "0.00", target = "totalGross")
    @Mapping(source = "externalReferenceId", target = "timeCardTrackingId")
    @Mapping(constant = "EXCEL IMPORT", target = "payrollSource")
    @Mapping(source = "timecardDeduction", target = "importTimecardDeduction")
    HourTimecardDto mapToHourTimecardDto(ImportTimecardDto importTimecardDto);

    // === Mapping for ImportTimecardDetailsDto to HourTimecardGrossDto ===
    @Mapping(source = "workStartDate", target = "workStartDate")
    @Mapping(source = "workEndDate", target = "workEndDate")
    @Mapping(source = "projectLocationId", target = "projectLocationId")
    @Mapping(source = "projectLocationCode", target = "locationCode")
    @Mapping(source = "projectLocationZipCode", target = "locationZipCode")
    @Mapping(source = "contractUnionScheduleOccupationId", target = "contractUnionScheduleOccupationId")
    @Mapping(source = "occupationCode", target = "occupationCode")
    @Mapping(source = "occupationDescription", target = "occupationDescription")
    @Mapping(source = "rate", target = "payRate")
    @Mapping(source = "payTypeUnits", target = "payUnits")
    @Mapping(source = "payTypeId", target = "payTypeId")
    @Mapping(source = "payTypeCode", target = "payTypeCode")
    @Mapping(source = "payTypeCodeDescription", target = "payTypeCodeDescription")
    @Mapping(source = "payType", target = "payType")
    @Mapping(constant = "0", target = "deleted")
    @Mapping(source = "errors", target = "grossErrors")
    @Mapping(source = "warnings", target = "grossWarnings")
    @Mapping(source = "notes", target = "notes")
    @Mapping(constant = "1", target = "day")
    @Mapping(constant = "0", target = "isActualWork")
    @Mapping(constant = "0", target = "isBillable")
    @Mapping(constant = "0", target = "isOverridePayAmount")
    @Mapping(constant = "", target = "voucherNumber")
    @Mapping(constant = "", target = "workZone")
    @Mapping(constant = "", target = "workStatus")
    @Mapping(constant = "", target = "expenseLocation")

    @Mapping(target = "workState", expression = "java(mapVariables(importTimecardDetailsDto, \"state\"))")
    @Mapping(target = "city", expression = "java(mapVariables(importTimecardDetailsDto, \"city\"))")
    @Mapping(target = "zipCode", expression = "java(mapVariables(importTimecardDetailsDto, \"zipcode\"))")
    @Mapping(source = "isForeignLocation", target = "isForeignLocation")

    @Mapping(source = "tk1", target = "tk1Value")
    @Mapping(source = "tk2", target = "tk2Value")
    @Mapping(source = "tk3", target = "tk3Value")
    @Mapping(source = "tk4", target = "tk4Value")
    @Mapping(source = "tk5", target = "tk5Value")
    @Mapping(source = "tk6", target = "tk6Value")
    @Mapping(source = "tk7", target = "tk7Value")
    @Mapping(source = "tk8", target = "tk8Value")
    @Mapping(source = "tk9", target = "tk9Value")
    @Mapping(source = "tk10", target = "tk10Value")

    @Mapping(source = "cpjn", target = "cpjn")

    HourTimecardGrossDto maptoHourTimecardGrossDto(ImportTimecardDetailsDto importTimecardDetailsDto);

    @Mapping(target = "updateCount", ignore = true)
    @Mapping(target = "deleted", ignore = true)
    @Mapping(target = "updateUser", ignore = true)
    @Mapping(target = "payTypeId", ignore = true)
    void mapPayTypeDetails(@MappingTarget HourTimecardGrossDto hourTimecardGrossDto, PayTypeDto payTypeDto);

    default String mapVariables(ImportTimecardDetailsDto dto, String property) {
        if (dto.getProjectLocationCode() != null && dto.getProjectLocationZipCode() != null) {
            return null;  // skip mapping workState
        }
        switch (property.toLowerCase()) {
            case "state": return dto.getLocationState();
            case "city": return dto.getLocationCity();
            case "zipcode": return dto.getLocationZipCode();
            default: return null;
        }
    }
}
