package com.capspay.mapper.setup;

import com.capspay.dto.setup.FeePeriodDto;
import com.capspay.model.setup.FeePeriod;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.MappingTarget;
import org.mapstruct.NullValuePropertyMappingStrategy;

/**
 * MapStruct mapper for FeePeriod entity and DTO conversions
 *
 * @author CAPSPay
 */
@Mapper(componentModel = "spring", nullValuePropertyMappingStrategy = NullValuePropertyMappingStrategy.IGNORE)
public interface FeePeriodMapper {

    /**
     * Map FeePeriod entity to FeePeriodDto
     *
     * @param feePeriod FeePeriod entity
     * @return FeePeriodDto
     */
    FeePeriodDto toDto(FeePeriod feePeriod);

    /**
     * Map FeePeriodDto to FeePeriod entity
     *
     * @param feePeriodDto FeePeriodDto
     * @return FeePeriod
     */
    FeePeriod toEntity(FeePeriodDto feePeriodDto);

    /**
     * Update existing FeePeriod entity from FeePeriodDto
     *
     * @param feePeriodDto FeePeriodDto source
     * @param feePeriod    FeePeriod target to update
     */
    @Mapping(target = "feePeriodId", ignore = true)
    @Mapping(target = "createDatetime", ignore = true)
    @Mapping(target = "createUser", ignore = true)
    void updateEntityFromDto(FeePeriodDto feePeriodDto, @MappingTarget FeePeriod feePeriod);
}

