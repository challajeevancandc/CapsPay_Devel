package com.capspay.mapper.setup;

import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.MappingTarget;
import org.mapstruct.NullValuePropertyMappingStrategy;

import com.capspay.dto.setup.FeeTypeGroupDto;
import com.capspay.model.setup.FeeTypeGroup;

/**
 * MapStruct mapper for FeeTypeGroup entity and DTO conversions
 *
 * @author CAPSPay
 */
@Mapper(componentModel = "spring", nullValuePropertyMappingStrategy = NullValuePropertyMappingStrategy.IGNORE)
public interface FeeTypeGroupMapper {

	/**
	 * Map FeeTypeGroup entity to FeeTypeGroupDto
	 *
	 * @param feeTypeGroup FeeTypeGroup entity
	 * @return FeeTypeGroupDto
	 */
	FeeTypeGroupDto toDto(FeeTypeGroup feeTypeGroup);

	/**
	 * Map FeeTypeGroupDto to FeeTypeGroup entity
	 *
	 * @param feeTypeGroupDto FeeTypeGroupDto
	 * @return FeeTypeGroup
	 */
	FeeTypeGroup toEntity(FeeTypeGroupDto feeTypeGroupDto);

	/**
	 * Update existing FeeTypeGroup entity from FeeTypeGroupDto
	 *
	 * @param feeTypeGroupDto FeeTypeGroupDto source
	 * @param feeTypeGroup FeeTypeGroup target to update
	 */
	@Mapping(target = "feeTypeGroupId", ignore = true)
	@Mapping(target = "createDatetime", ignore = true)
	@Mapping(target = "createUser", ignore = true)
	void updateEntityFromDto(FeeTypeGroupDto feeTypeGroupDto, @MappingTarget FeeTypeGroup feeTypeGroup);
}

