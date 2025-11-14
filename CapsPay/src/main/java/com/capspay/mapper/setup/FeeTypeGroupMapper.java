package com.capspay.mapper.setup;

import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.MappingTarget;
import org.mapstruct.NullValuePropertyMappingStrategy;

import com.capspay.dto.setup.FeeTypeGroupDto;
import com.capspay.model.setup.FeeType;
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

	/**
	 * Map FeeType entity to FeeTypeGroupDto for unassociated fee types
	 * Maps fee type information and sets deleted to 0
	 *
	 * @param feeType FeeType entity
	 * @return FeeTypeGroupDto with fee type information
	 */
	@Mapping(target = "feeTypeGroupId", ignore = true)
	@Mapping(target = "deleted", constant = "0")
	@Mapping(target = "updateCount", constant = "0")
	@Mapping(target = "createDatetime", ignore = true)
	@Mapping(target = "createUser", ignore = true)
	@Mapping(target = "updateDatetime", ignore = true)
	@Mapping(target = "updateUser", ignore = true)
	FeeTypeGroupDto feeTypeToDtoForUnassociated(FeeType feeType);
}

