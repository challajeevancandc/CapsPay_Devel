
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
    @Mapping(source = "projectLocationState", target = "workState")
    @Mapping(source = "projectLocationCity", target = "city")
    @Mapping(source = "isForeignProjectLocation", target = "isForeignProjectLocation")
    @Mapping(source = "costCodes", target = "costCodes")  // map List<CostCodeDto> to List<CostCodeDto>
    /*@Mapping(target = "tk1Value", expression = "java(getCostCodeValue(importTimecardDetailsDto.getCostCodes(), 0))")
    @Mapping(target = "tk2Value", expression = "java(getCostCodeValue(importTimecardDetailsDto.getCostCodes(), 1))")
    @Mapping(target = "tk3Value", expression = "java(getCostCodeValue(importTimecardDetailsDto.getCostCodes(), 2))")
    @Mapping(target = "tk4Value", expression = "java(getCostCodeValue(importTimecardDetailsDto.getCostCodes(), 3))")
    @Mapping(target = "tk5Value", expression = "java(getCostCodeValue(importTimecardDetailsDto.getCostCodes(), 4))")
    @Mapping(target = "tk6Value", expression = "java(getCostCodeValue(importTimecardDetailsDto.getCostCodes(), 5))")
    @Mapping(target = "tk7Value", expression = "java(getCostCodeValue(importTimecardDetailsDto.getCostCodes(), 6))")
    @Mapping(target = "tk8Value", expression = "java(getCostCodeValue(importTimecardDetailsDto.getCostCodes(), 7))")
    @Mapping(target = "tk9Value", expression = "java(getCostCodeValue(importTimecardDetailsDto.getCostCodes(), 8))")
    @Mapping(target = "tk10Value", expression = "java(getCostCodeValue(importTimecardDetailsDto.getCostCodes(), 9))")*/

    HourTimecardGrossDto maptoHourTimecardGrossDto(ImportTimecardDetailsDto importTimecardDetailsDto);

    /*default String getCostCodeValue(java.util.List<CostCodeDto> costCodes, int index) {
        if (costCodes != null && costCodes.size() > index && costCodes.get(index) != null) {
            return costCodes.get(index).getValue();
        }
        return null;
    }*/

    @Mapping(target = "updateCount", ignore = true)
    @Mapping(target = "deleted", ignore = true)
    @Mapping(target = "updateUser", ignore = true)
    @Mapping(target = "payTypeId", ignore = true)
    void mapPayTypeDetails(@MappingTarget HourTimecardGrossDto hourTimecardGrossDto, PayTypeDto payTypeDto);

}
