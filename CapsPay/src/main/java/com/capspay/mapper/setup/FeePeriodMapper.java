package com.capspay.mapper.setup;

import com.capspay.dto.setup.FeePeriodDto;
import com.capspay.model.setup.FeePeriod;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.MappingTarget;
import org.mapstruct.Named;
import org.mapstruct.NullValuePropertyMappingStrategy;

import java.sql.Date;
import java.time.LocalDate;

/**
 * MapStruct mapper for FeePeriod entity and DTO conversions
 * Handles conversion between LocalDate (DTO) and java.sql.Date (Entity)
 *
 * @author CAPSPay
 */
@Mapper(componentModel = "spring", nullValuePropertyMappingStrategy = NullValuePropertyMappingStrategy.IGNORE)
public interface FeePeriodMapper {

    /**
     * Map FeePeriod entity to FeePeriodDto
     * Converts java.sql.Date to LocalDate
     *
     * @param feePeriod FeePeriod entity
     * @return FeePeriodDto
     */
    @Mapping(source = "startDate", target = "startDate", qualifiedByName = "dateToLocalDate")
    @Mapping(source = "endDate", target = "endDate", qualifiedByName = "dateToLocalDate")
    FeePeriodDto toDto(FeePeriod feePeriod);

    /**
     * Map FeePeriodDto to FeePeriod entity
     * Converts LocalDate to java.sql.Date
     *
     * @param feePeriodDto FeePeriodDto
     * @return FeePeriod
     */
    @Mapping(source = "startDate", target = "startDate", qualifiedByName = "localDateToDate")
    @Mapping(source = "endDate", target = "endDate", qualifiedByName = "localDateToDate")
    @Mapping(source = "createUser", target = "updateUser")
    FeePeriod toEntity(FeePeriodDto feePeriodDto);

    /**
     * Update existing FeePeriod entity from FeePeriodDto
     * Converts LocalDate to java.sql.Date
     *
     * @param feePeriodDto FeePeriodDto source
     * @param feePeriod    FeePeriod target to update
     */
    @Mapping(target = "feePeriodId", ignore = true)
    @Mapping(target = "createDatetime", ignore = true)
    @Mapping(target = "createUser", ignore = true)
    @Mapping(source = "startDate", target = "startDate", qualifiedByName = "localDateToDate")
    @Mapping(source = "endDate", target = "endDate", qualifiedByName = "localDateToDate")
    void updateEntityFromDto(FeePeriodDto feePeriodDto, @MappingTarget FeePeriod feePeriod);

    /**
     * Convert LocalDate to java.sql.Date
     *
     * @param localDate LocalDate to convert
     * @return java.sql.Date or null
     */
    @Named("localDateToDate")
    default Date localDateToDate(LocalDate localDate) {
        return localDate != null ? Date.valueOf(localDate) : null;
    }

    /**
     * Convert java.sql.Date to LocalDate
     *
     * @param date java.sql.Date to convert
     * @return LocalDate or null
     */
    @Named("dateToLocalDate")
    default LocalDate dateToLocalDate(Date date) {
        return date != null ? date.toLocalDate() : null;
    }
}

