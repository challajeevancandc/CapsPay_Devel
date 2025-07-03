package com.capspay.utils;

import com.capspay.dto.eor.EorEmployeeEmergencyContactDto;

import static org.apache.commons.lang3.StringUtils.isEmpty;

public class EmergencyContactValidatorUtil {

    public static boolean arePropertiesEmpty(EorEmployeeEmergencyContactDto eorEmployeeEmergencyContactDto) {
        return isEmpty(eorEmployeeEmergencyContactDto.getName())
                && isEmpty(eorEmployeeEmergencyContactDto.getRelationship())

                && areAddressPropertiesEmpty(eorEmployeeEmergencyContactDto)

                && isEmpty(eorEmployeeEmergencyContactDto.getHomephone())
                && isEmpty(eorEmployeeEmergencyContactDto.getMobilephone())
                && isEmpty(eorEmployeeEmergencyContactDto.getDayphone());
    }

    public static boolean areAddressPropertiesEmpty(EorEmployeeEmergencyContactDto eorEmployeeEmergencyContactDto) {
        return isEmpty(eorEmployeeEmergencyContactDto.getAddress1())
                && isEmpty(eorEmployeeEmergencyContactDto.getCity())
                && isEmpty(eorEmployeeEmergencyContactDto.getState())
                && isEmpty(eorEmployeeEmergencyContactDto.getZip());
    }
}
